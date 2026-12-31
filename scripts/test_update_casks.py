import shutil
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import update_casks as uc  # noqa: E402

REPO_CASKS = Path(__file__).resolve().parent.parent / "Casks"
SHA_A = "a" * 64
SHA_B = "b" * 64

TASKBAR = {"host": "taskbar", "token": "lr-taskbar", "versioned": True,
           "file": "lr-taskbar.rb", "major_file": "lr-taskbar@{major}.rb", "kinds": []}
GRUNDSCHUTZ = {"host": "grundschutz", "token": "lr-grundschutz-manager", "versioned": False,
               "file": "lr-grundschutz-manager.rb", "major_file": "x", "kinds": ["mac-arm64", "mac-x64"]}
REDACTOR = {"host": "redactor", "token": "lr-redactor", "versioned": True,
            "file": "lr-redactor.rb", "major_file": "lr-redactor@{major}.rb", "kinds": ["mac-arm64"]}


def taskbar_feed(version, sha=SHA_A, name=None):
    name = name or f"lr-Taskbar-{version}.dmg"
    return {"version": version, "url": "https://taskbar.leuchtraketen.dev/download",
            "file": f"https://taskbar.leuchtraketen.dev/files/taskbar/{name}", "sha256": sha}


class UpdateTests(unittest.TestCase):
    def setUp(self):
        self.dir = Path(tempfile.mkdtemp())
        for path in REPO_CASKS.glob("*.rb"):
            shutil.copy(path, self.dir)
        self.heads = []

    def tearDown(self):
        shutil.rmtree(self.dir)

    def run_update(self, product, feed, head_result=True):
        def head(url):
            self.heads.append(url)
            return head_result
        writes, changes = uc.update_product("p", product, self.dir, fetch=lambda url: feed, head=head)
        for path, text in writes.items():
            path.write_text(text)
        return changes

    def read(self, name):
        return (self.dir / name).read_text()

    def test_no_change_for_current_version(self):
        text = self.read("lr-taskbar.rb")
        version = uc.current_version(text)
        sha = uc.SHA_RE.search(text).group(2)
        self.assertEqual(self.run_update(TASKBAR, taskbar_feed(version, sha)), [])
        self.assertEqual(self.heads, [])

    def test_404_does_nothing(self):
        self.assertEqual(self.run_update(TASKBAR, None), [])

    def test_lower_version_ignored(self):
        self.assertEqual(self.run_update(TASKBAR, taskbar_feed("1.0.0")), [])

    def test_minor_update_changes_both_casks_only_in_two_lines(self):
        before = self.read("lr-taskbar@3.rb")
        changes = self.run_update(TASKBAR, taskbar_feed("3.99.0"))
        self.assertEqual(len(changes), 2)
        for name in ("lr-taskbar.rb", "lr-taskbar@3.rb"):
            text = self.read(name)
            self.assertIn('version "3.99.0"', text)
            self.assertIn(f'sha256 "{SHA_A}"', text)
        diff = [(a, b) for a, b in zip(before.splitlines(), self.read("lr-taskbar@3.rb").splitlines()) if a != b]
        self.assertEqual(len(diff), 2)

    def test_major_jump_creates_new_major_cask(self):
        old3 = self.read("lr-taskbar@3.rb")
        self.run_update(TASKBAR, taskbar_feed("4.0.0"))
        new4 = self.read("lr-taskbar@4.rb")
        self.assertIn('cask "lr-taskbar@4" do', new4)
        self.assertIn('version "4.0.0"', new4)
        self.assertIn('start_with?("4.")', new4)
        self.assertIn('conflicts_with cask: ["lr-taskbar", "lr-taskbar@3"]', new4)
        main = self.read("lr-taskbar.rb")
        self.assertIn('version "4.0.0"', main)
        self.assertIn('conflicts_with cask: ["lr-taskbar@3", "lr-taskbar@4"]', main)
        new3 = self.read("lr-taskbar@3.rb")
        self.assertEqual(uc.current_version(new3), uc.current_version(old3))
        self.assertIn('conflicts_with cask: ["lr-taskbar", "lr-taskbar@4"]', new3)

    def test_url_mismatch_is_error_and_writes_nothing(self):
        before = self.read("lr-taskbar.rb")
        with self.assertRaises(uc.UpdateError):
            self.run_update(TASKBAR, taskbar_feed("3.99.0", name="other-3.99.0.dmg"))
        self.assertEqual(self.read("lr-taskbar.rb"), before)

    def test_head_failure_is_error_and_writes_nothing(self):
        before = self.read("lr-taskbar.rb")
        with self.assertRaises(uc.UpdateError):
            self.run_update(TASKBAR, taskbar_feed("3.99.0"), head_result=False)
        self.assertEqual(self.read("lr-taskbar.rb"), before)

    def test_grundschutz_updates_both_blocks(self):
        base = "https://grundschutz.leuchtraketen.dev/files/grundschutz/lr-Grundschutz-Manager-3.11.0"
        feed = {"version": "3.11.0", "url": "x", "files": [
            {"kind": "mac-arm64", "file": f"{base}-arm64.dmg", "sha256": SHA_A},
            {"kind": "mac-x64", "file": f"{base}-x64.dmg", "sha256": SHA_B}]}
        self.run_update(GRUNDSCHUTZ, feed)
        text = self.read("lr-grundschutz-manager.rb")
        arm = text.index("on_arm do")
        intel = text.index("on_intel do")
        self.assertLess(arm, text.index(SHA_A))
        self.assertLess(text.index(SHA_A), intel)
        self.assertLess(intel, text.index(SHA_B))
        self.assertEqual(len(self.heads), 2)

    def test_redactor_uses_arm64_file(self):
        base = "https://redactor.leuchtraketen.dev/files/redactor/lr-Redactor-2.9.0"
        feed = {"version": "2.9.0", "url": "x", "files": [
            {"kind": "mac-arm64", "file": f"{base}-arm64.dmg", "sha256": SHA_A}]}
        self.assertEqual(len(self.run_update(REDACTOR, feed)), 2)
        self.assertIn(SHA_A, self.read("lr-redactor@2.rb"))

    def test_missing_kind_is_error(self):
        with self.assertRaises(uc.UpdateError):
            self.run_update(GRUNDSCHUTZ, {"version": "3.11.0", "files": []})


if __name__ == "__main__":
    unittest.main()
