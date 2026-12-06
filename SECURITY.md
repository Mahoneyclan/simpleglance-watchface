# Security — SimpleGlance Watch Face

## What data the app holds

| Data | Where | Protection |
| --- | --- | --- |
| Display settings (colours, fields, 12/24 h, arc label) | Garmin's watch-face settings store on the watch, and Garmin Connect | Managed by Garmin; not sensitive |
| Heart rate, activity totals, battery, notification count, elevation | Read from the watch on each redraw; held only in memory while drawing | Never stored or transmitted |

The app has **no network access**, no background service, no on-watch storage of its own and no logging. The only permission requested is `SensorHistory` (elevation). See [PRIVACY.md](PRIVACY.md) for the user-facing policy.

## Signing key

- `developer_key` (the Connect IQ signing key) lives at the repo root and is listed in `.gitignore`.
- Checked 2026-10-29: `git log --all -- developer_key` returns no commits, and `git log --all -p` contains no key, token or password patterns.
- If this key is ever lost or exposed, store updates can no longer be signed as the same app (or could be signed by someone else). Keep a private backup outside the repo.

## Input handling

- Settings values come from Garmin Connect's own list pickers, so they are normally always valid.
- Even so, each value is treated as untrusted: `WatchFaceView.loadSettings()` passes it through `SettingsRules` (`source/SettingsRules.mc`), which checks type and range and falls back to the `properties.xml` default. Unit tests in `source/test/SettingsRulesTest.mc`.
- Data read from the watch is null-checked before use, with `--` shown when it's missing.

## Third-party assets and dependencies

| Item | Used for | Licence status |
| --- | --- | --- |
| Bebas Neue (`tools/fonts/BebasNeue-Regular.ttf`, rendered into `resources/fonts/time_font_0.png`) | Time digits in the shipped face | SIL Open Font License 1.1 — `tools/fonts/BebasNeue-OFL.txt` |
| Oswald Bold (`tools/fonts/`) | Alternative time-font preset | SIL Open Font License 1.1 — `tools/fonts/Oswald-OFL.txt` |
| DIN Condensed Bold (macOS system font) | No longer used. Until the 1.4.3 code it was shipped as the time font; removed from the repo 2026-10-29 | Commercial (© Heidelberger Druckmaschinen / Linotype), not licensed for redistribution. Not in this repo: the public history starts 2026-12-06 |
| Garmin icon font (`garmin-connect-icons.ttf`, from github.com/acb09/garmin-iconfonts) | Nothing (its atlases were never referenced) | That repo has no licence and describes the font as Garmin's icons, so it is not licensed for redistribution. Removed with its atlases 2026-10-29; not in the public history (starts 2026-12-06) |
| Bebas Neue (store images) | Title text on store images (`image-generators/generate_store_assets.py`; was Apple's SF system font until 2026-10-30) | OFL 1.1, as above |
| Python: Pillow 11.1.0, numpy 2.2.2 | Developer scripts only, not shipped | Pinned in `requirements.txt` |
| Connect IQ SDK 8.1.1 | Build | Garmin SDK licence |

## Font tool safeguards

`tools/switch_font.py` marks each preset `shippable` or not. Only the open-licence fonts bundled with their licence text (Bebas Neue, Oswald) can write into `resources/fonts/`. Presets that use macOS system fonts (DIN, Arial, Helvetica, SF Pro) write to the git-ignored `bin/font-preview/` and don't rebuild the face. The old icon-font mode was removed. The SDK path comes from `CIQ_SDK` when set.

## Known remaining risks

| Severity | Risk | Status |
| --- | --- | --- |
| Low | Store builds up to 1.4.3 contained the DIN font | Replaced with Bebas Neue in 1.4.4; the store now serves 2.0.0. The DIN and Garmin icon fonts are not in this repo or its public history (a fresh history was published 2026-12-06) |

This file is updated whenever one of these is fixed or a new data source, permission or asset is added.
