#!/usr/bin/env python3
"""Update the casks in this tap from https://<host>.leuchtraketen.dev/latest.json.

Usage: python3 scripts/update_casks.py [--check] [--product KEY]

Exit 0 on success (also when nothing changed), 1 on any error.
Only the `version`, `sha256` (and for new majors `conflicts_with`) lines are touched.
"""

import argparse
import json
import re
import sys
import urllib.error
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CASKS = ROOT / "Casks"
CONFIG = Path(__file__).resolve().parent / "products.json"
TIMEOUT = 20
KIND_BLOCK = {"mac-arm64": "on_arm", "mac-x64": "on_intel"}

VERSION_RE = re.compile(r'^(\s*version ")([^"]+)(")', re.M)
SHA_RE = re.compile(r'(\bsha256 ")([0-9a-f]{64})(")')
URL_RE = re.compile(r'\burl "([^"]+)"')
CONFLICTS_RE = re.compile(r"^(\s*)conflicts_with cask: .*$", re.M)
LIVECHECK_RE = re.compile(r'^(\s*)json\["version"\]$', re.M)


class UpdateError(Exception):
    pass


def fetch_json(url):
    """Return the parsed feed, or None on 404."""
    request = urllib.request.Request(url, headers={"Cache-Control": "no-cache", "User-Agent": "lr-homebrew-tap"})
    try:
        with urllib.request.urlopen(request, timeout=TIMEOUT) as response:
            return json.load(response)
    except urllib.error.HTTPError as error:
        if error.code == 404:
            return None
        raise UpdateError(f"{url}: HTTP {error.code}") from error
    except (urllib.error.URLError, TimeoutError, json.JSONDecodeError) as error:
        raise UpdateError(f"{url}: {error}") from error


def head_ok(url):
    request = urllib.request.Request(url, method="HEAD", headers={"User-Agent": "lr-homebrew-tap"})
    try:
        with urllib.request.urlopen(request, timeout=TIMEOUT) as response:
            return response.status == 200
    except (urllib.error.URLError, TimeoutError):
        return False


def parse_version(text):
    if not re.fullmatch(r"\d+(\.\d+)*", text or ""):
        raise UpdateError(f"invalid version {text!r}")
    return tuple(int(part) for part in text.split("."))


def feed_files(feed, kinds):
    """Return {block_or_None: (file_url, sha256)} from the feed."""
    if not kinds:
        result = {None: (feed.get("file"), feed.get("sha256"))}
    else:
        by_kind = {entry.get("kind"): entry for entry in feed.get("files") or []}
        result = {}
        for kind in kinds:
            entry = by_kind.get(kind)
            if entry is None:
                raise UpdateError(f"feed has no file of kind {kind}")
            block = KIND_BLOCK[kind] if len(kinds) > 1 else None
            result[block] = (entry.get("file"), entry.get("sha256"))
    for file_url, sha in result.values():
        if not file_url or not re.fullmatch(r"[0-9a-f]{64}", sha or ""):
            raise UpdateError("feed lacks file or valid sha256")
    return result


def block_span(text, block):
    """Span of the on_arm/on_intel block, or the whole text."""
    if block is None:
        return 0, len(text)
    match = re.search(rf"^\s*{block} do\n.*?^\s*end\n", text, re.M | re.S)
    if not match:
        raise UpdateError(f"cask has no {block} block")
    return match.span()


def apply_update(text, version, files):
    """Set version and sha256 lines; check every file URL against the cask's url pattern."""
    text, count = VERSION_RE.subn(rf"\g<1>{version}\g<3>", text, count=1)
    if count != 1:
        raise UpdateError("cask has no version line")
    for block, (file_url, sha) in files.items():
        start, end = block_span(text, block)
        part = text[start:end]
        urls = URL_RE.findall(part)
        if not urls or urls[0].replace("#{version}", version) != file_url:
            raise UpdateError(f"{file_url} does not match the cask url pattern")
        part, count = SHA_RE.subn(rf"\g<1>{sha}\g<3>", part, count=1)
        if count != 1:
            raise UpdateError("cask has no sha256 line")
        text = text[:start] + part + text[end:]
    return text


def set_conflicts(text, others):
    value = f'"{others[0]}"' if len(others) == 1 else "[" + ", ".join(f'"{o}"' for o in others) + "]"
    text, count = CONFLICTS_RE.subn(rf"\g<1>conflicts_with cask: {value}", text, count=1)
    if count != 1:
        raise UpdateError("cask has no conflicts_with line")
    return text


def make_major_cask(text, token, major):
    """Derive <token>@<major> from the unversioned cask text."""
    text, count = re.subn(rf'^cask "{re.escape(token)}" do', f'cask "{token}@{major}" do', text, count=1, flags=re.M)
    if count != 1:
        raise UpdateError("unversioned cask header not found")
    text, count = LIVECHECK_RE.subn(rf'\g<1>json["version"] if json["version"]&.start_with?("{major}.")', text, count=1)
    if count != 1:
        raise UpdateError("unversioned livecheck block not found")
    return text


def current_version(text):
    match = VERSION_RE.search(text)
    if not match:
        raise UpdateError("cask has no version line")
    return match.group(2)


def update_product(key, product, casks_dir, fetch=fetch_json, head=head_ok):
    """Return {path: new_text} and a list of change lines for one product."""
    feed = fetch(f"https://{product['host']}.leuchtraketen.dev/latest.json")
    if feed is None:
        return {}, []
    version = feed.get("version")
    new = parse_version(version)

    token = product["token"]
    main_path = casks_dir / product["file"]
    main_text = main_path.read_text()
    old_version = current_version(main_text)
    old = parse_version(old_version)
    if new < old:
        return {}, []
    if new == old and product.get("kinds") and "files" not in feed:
        return {}, []  # feed without "files" yet: nothing to compare against
    files = feed_files(feed, product.get("kinds") or [])

    major = new[0]
    targets = [main_path]
    if product.get("versioned"):
        targets.append(casks_dir / product["major_file"].format(major=major))

    writes, changes = {}, []
    checked = False
    for path in targets:
        if path.exists():
            text = path.read_text()
        else:
            text = make_major_cask(main_text, token, major)
        updated = apply_update(text, version, files)
        if updated == text:
            continue
        if not checked:
            for file_url, _ in files.values():
                if not head(file_url):
                    raise UpdateError(f"{file_url} is not reachable (HEAD != 200)")
            checked = True
        writes[path] = updated
        verb = "update" if path.exists() else "create"
        changes.append(f"{verb} {path.name}: {current_version(text) if path.exists() else '-'} -> {version}")

    new_major_cask = targets[-1] if len(targets) > 1 and not targets[-1].exists() else None
    if new_major_cask is not None:
        family = sorted({token} | {p.stem for p in casks_dir.glob(f"{token}@*.rb")} | {new_major_cask.stem})
        for path in family_paths(casks_dir, family):
            text = writes.get(path, path.read_text() if path.exists() else None)
            fixed = set_conflicts(text, [t for t in family if t != path.stem])
            if fixed != text:
                if path not in writes:
                    changes.append(f"update {path.name}: conflicts_with")
                writes[path] = fixed
    return writes, changes


def family_paths(casks_dir, family):
    return [casks_dir / f"{token}.rb" for token in family]


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--check", action="store_true", help="only show what would change")
    parser.add_argument("--product", help="only this product key from products.json")
    args = parser.parse_args(argv)

    products = json.loads(CONFIG.read_text())
    if args.product:
        if args.product not in products:
            print(f"error: unknown product {args.product}", file=sys.stderr)
            return 1
        products = {args.product: products[args.product]}

    failed = False
    for key, product in products.items():
        try:
            writes, changes = update_product(key, product, CASKS)
        except (UpdateError, OSError) as error:
            print(f"error: {key}: {error}", file=sys.stderr)
            failed = True
            continue
        for line in changes:
            print(f"{key}: {line}")
        if not args.check:
            for path, text in writes.items():
                path.write_text(text)
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
