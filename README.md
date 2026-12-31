# leuchtraketen Homebrew tap

```sh
brew tap leuchtraketen/tap
```

Choose one variant per app. A one-time purchase covers one major version:
`@3` stays on 3.x, while an unsuffixed cask follows new majors.
Trials and licensing are handled in the app.

```sh
brew install --cask leuchtraketen/tap/lr-activity-tracker
brew install --cask leuchtraketen/tap/lr-e-akte-viewer
brew install --cask leuchtraketen/tap/lr-e-akte-viewer@1
brew install --cask leuchtraketen/tap/lr-fluchtplan-studio
brew install --cask leuchtraketen/tap/lr-fluchtplan-studio@2
brew install --cask leuchtraketen/tap/lr-grundschutz-manager
brew install --cask leuchtraketen/tap/lr-redactor
brew install --cask leuchtraketen/tap/lr-redactor@2
brew install --cask leuchtraketen/tap/lr-sound-cable
brew install --cask leuchtraketen/tap/lr-sound-cable@3
brew install --cask leuchtraketen/tap/lr-sound-mixer
brew install --cask leuchtraketen/tap/lr-sound-mixer@2
brew install --cask leuchtraketen/tap/lr-taskbar
brew install --cask leuchtraketen/tap/lr-taskbar@3
brew install --cask leuchtraketen/tap/lr-wedge
brew install --cask leuchtraketen/tap/lr-wedge@1
```

The `lr-opencode` formula is maintained separately.

## Maintenance

Preview releases with `python3 scripts/update_casks.py --check` (optionally
`--product taskbar`). Omit `--check` to apply. Push changes on `update/**`.
The Casks workflow tests Python and macOS installations before publishing to main.
