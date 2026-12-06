# SimpleGlance — Garmin fenix Watch Face

![Preview](store_assets/preview_face_500x500.png)

## About the app

SimpleGlance is a clean, minimal digital watch face for Garmin fenix 6, fenix 7 and fenix 8 Solar watches.

- Large two-tone time, date, battery arc, heart rate and notification count.
- Two data fields of your choice: steps, calories, distance, floors, active minutes or elevation.
- Colours and fields are set in the Garmin Connect app; no code editing needed.
- Available in the Garmin Connect IQ Store.

## Get help

Questions, problems or ideas? Email **[mahoneyclanapps+simpleglance_watchface@gmail.com](mailto:mahoneyclanapps+simpleglance_watchface@gmail.com)**.

If you're reporting a problem, please include:

- what you were doing and what happened
- your watch model and its software version (on the watch: Settings → System → About)
- the app version (shown in the Connect IQ Store or the Garmin Connect app)
- a screenshot, if it helps

**Please note:** I'm a novice developer and make this app as a hobby, in my spare time. I'm happy to help and I read every message, but replies and fixes may take a while, and some problems may be beyond what I can fix.

The code is shared under the GPL-3.0 licence (see [Licence](#licence)), but I'm not taking code contributions; please send questions and ideas to the email above.

## Privacy

See the [privacy policy](PRIVACY.md).

---

# Technical details

## Features

- **Large two-tone time** — hours and minutes in independently configurable colours, Bebas Neue font (open licence)
- **Date** — `DAY D MON` format, day not zero-padded (e.g. `WED 20 MAY`, `SUN 1 JUN`)
- **Colon separator** — two filled dot colon between hours and minutes
- **12 / 24-hour mode** — toggle in Garmin Connect settings
- **Battery arc** — curved arc from 10 o'clock to 2 o'clock above the date; green (>50 %), orange (25–50 %), red (<25 %); the fill stays anchored at 10 o'clock and empties from the 2 o'clock end
- **Arc battery label** — optional ultra-small label at 12 o'clock showing battery % or days remaining (user choice). If the watch doesn't report days remaining, the face estimates it assuming a full charge lasts 14 days
- **HR panel** — 3-sided rounded box with heart icon + heart rate (bpm): live during a workout, otherwise the latest one-minute reading, overlaid on the left side of the hour digits; can be hidden in settings
- **Notification box** — 3-sided rounded box with bell icon + count, overlaid on the right side of the minute digits; can be hidden in settings
- **Bottom data row** — two user-selected fields from: Steps, Calories, Distance, Floors, Active Minutes, Elevation, or None
- **9 background colours** — Black, White, Red, Blue, Green, Orange, Purple, Pink, Grey
- **9 hour / minute colours** — same palette, independently chosen
- **Auto contrast** — all UI text and icons automatically switch white/black based on background brightness

---

## Settings (Garmin Connect app)

All customisation is done in **Garmin Connect → Watch Faces → SimpleGlance → Settings** — no rebuild needed.

| Setting | Options | Default |
| --- | --- | --- |
| Background Color | Black, White, Red, Blue, Green, Orange, Purple, Pink, Grey | Black |
| Hours Color | Same palette | White |
| Minutes Color | Same palette | Orange |
| Bottom Left Field | Steps, Calories, Distance, Floors, Active Minutes, Elevation, None | Steps |
| Bottom Right Field | Same options | Floors |
| 24-Hour Time | On / Off | Off (12 h) |
| Arc Battery Label | None, Battery %, Days Remaining | Battery % |
| Show Heart Rate | On / Off | On |
| Show Notifications | On / Off | On |

---

## Supported Devices

| Device | Screen | Status |
| --- | --- | --- |
| Garmin fenix 6 Pro | 260 × 260 px | ✓ Tested |
| Garmin fenix 6 | 260 × 260 px | ✓ Tested |
| Garmin fenix 6S | 240 × 240 px | Listed |
| Garmin fenix 6S Pro | 240 × 240 px | Listed |
| Garmin fenix 6X Pro | 280 × 280 px | Listed |
| Garmin fenix 7 / 7 Pro / 7 Pro (no Wi-Fi) | 260 × 260 px | Listed |
| Garmin fenix 7S / 7S Pro | 240 × 240 px | Listed |
| Garmin fenix 7X / 7X Pro / 7X Pro (no Wi-Fi) | 280 × 280 px | Listed |
| Garmin fenix 8 Solar 47 mm | 260 × 260 px | Listed |
| Garmin fenix 8 Solar 51 mm | 280 × 280 px | Listed |

The AMOLED fenix 8 (43 / 47 / 51 mm) is not supported yet: it needs a larger digit font and a burn-in-safe always-on mode.

---

## Screenshots

| With watch | Face only |
| --- | --- |
| ![With watch](store_assets/preview_face_with_watch_500x500.png) | ![Face](store_assets/preview_face_500x500.png) |

---

## Prerequisites

- [Garmin Connect IQ SDK](https://developer.garmin.com/connect-iq/sdk/) 8.1.1+
- Java 11+ (Amazon Corretto 11 recommended on Apple Silicon)
- A Garmin developer key (see below)
- Python 3 (helper scripts only, not needed to build the face) — `python3 -m pip install -r requirements.txt`:
  - Pillow: `tools/switch_font.py`, `tools/capture_sim_screenshot.py` and `image-generators/generate_store_assets.py`
  - numpy: `image-generators/generate_store_assets.py`

---

## Developer Key

Generate once and place the output file at the project root:

```bash
openssl genrsa -out ~/.garmin_dev.key 4096
openssl pkcs8 -topk8 -inform PEM -outform DER -nocrypt \
  -in ~/.garmin_dev.key -out developer_key
```

---

## Build

```bash
SDK="/Users/$USER/Library/Application Support/Garmin/ConnectIQ/Sdks/connectiq-sdk-mac-8.1.1-2025-03-27-66dae750f"

java -Xms1g -Dfile.encoding=UTF-8 -Dapple.awt.UIElement=true \
  -jar "$SDK/bin/monkeybrains.jar" \
  -o bin/simpleglancewatchface.prg \
  -f monkey.jungle \
  -y developer_key \
  -d fenix6pro_sim \
  -w
```

## Run Unit Tests

```bash
"$SDK/bin/monkeyc" -f monkey.jungle -d fenix6 -y developer_key -o bin/test.prg -w --unit-test
"$SDK/bin/monkeydo" bin/test.prg fenix6 -t   # the simulator must be running
```

## Run in Simulator

```bash
"$SDK/bin/monkeydo" bin/simpleglancewatchface.prg fenix6pro
```

To change settings in the simulator: **File → Edit Settings…**

---

## Install on Device (sideload for testing)

Sideloading uses a `.prg` built for your exact watch model ([Garmin developer FAQ](https://forums.garmin.com/developer/connect-iq/w/wiki/4/new-developer-faq)).

**1. Build a release `.prg` for your model** (replace `fenix6pro` with any product id listed in `manifest.xml`, e.g. `fenix7` or `fenix8solar47mm`):

```bash
"$SDK/bin/monkeyc" -f monkey.jungle -y developer_key -d fenix6pro -r \
  -o bin/simpleglancewatchface.prg
```

**2. Copy to the watch via USB:**

```bash
cp bin/simpleglancewatchface.prg /Volumes/GARMIN/GARMIN/APPS/
```

Eject the watch; it installs the face when it restarts. Settings from Garmin Connect aren't available for sideloaded faces.

## Build the Store Package

The `.iq` file is what you upload to the Connect IQ store; it holds builds for every listed device. Rebuild it whenever the version in `manifest.xml` changes:

```bash
"$SDK/bin/monkeyc" -f monkey.jungle -y developer_key -e -r -w \
  -o bin/simpleglancewatchface.iq
```

---

## Changing the Time Font

Font atlases are generated by `tools/switch_font.py`. Available presets: `bebas` (default, shipped), `oswald`, and local-only presets `din`, `arial`, `hv_thin`, `sfpro` that read macOS system fonts. Those system fonts are not licensed for redistribution, so never commit or ship an atlas built from them.

```bash
python3 tools/switch_font.py bebas      # regenerate with Bebas Neue (the shipped font)
python3 tools/switch_font.py list       # show all presets and availability
```

`switch_font.py` finds the SDK at the default install path under your home folder; set the `CIQ_SDK` environment variable if yours lives elsewhere.

Key parameters in `switch_font.py`:

| Parameter | Default | Effect |
| --- | --- | --- |
| `CAP_H` | 145 | Digit height in pixels — increase for larger digits |
| `PAD` | 0 | Padding around each glyph cell — raise to 1–2 to add inter-digit gap |
| `width` (per preset) | 0.57 (Bebas) | Horizontal squeeze factor — lower = narrower digits |

---

## Regenerating Store Assets

Place simulator screenshots in the `image-generators/` sub-folders, then run:

```bash
python3 image-generators/generate_store_assets.py
```

Outputs are written to `store_assets/`.

---

## Project Structure

```text
├── manifest.xml                       # App metadata, target devices, min API level
├── README.md / ARCHITECTURE.md / SECURITY.md / PRIVACY.md
├── mockup.html                        # Early HTML prototype (does not match current face)
├── bin/                               # Build output (*.iq, *.prg) — not tracked in git
├── requirements.txt                   # Pinned Python packages for the helper scripts
├── monkey.jungle                      # Build config
├── developer_key                      # DER signing key (not committed)
├── source/
│   ├── WatchFaceApp.mc                # App entry point, settings change hook
│   ├── WatchFaceView.mc               # Layout and drawing
│   ├── SettingsRules.mc               # Setting ids, defaults + validation
│   ├── FaceData.mc                    # Reads watch data (activity, HR, elevation)
│   ├── FaceFormat.mc                  # Pure calculations and text formatting
│   ├── FaceIcons.mc                   # Heart and bell panel icons
│   └── test/                          # Unit tests (test builds only)
├── resources/
│   ├── drawables/
│   │   ├── drawables.xml
│   │   ├── launcher_icon.png          # 40×40 launcher icon
│   │   └── launcher_icon.svg          # Source artwork for the icon
│   ├── fonts/
│   │   ├── fonts.xml                  # Font resource declaration
│   │   └── time_font.fnt / .png       # Bebas Neue white-glyph atlas (tinted at runtime)
│   ├── settings/
│   │   ├── properties.xml             # Stored property defaults
│   │   └── settings.xml               # Garmin Connect settings UI definition
│   └── strings/
│       └── strings.xml                # App name + all setting label strings
├── store_assets/                      # Connect IQ store images (+ README.md)
├── image-generators/                  # (+ README.md with full instructions)
│   ├── generate_store_assets.py       # Generates cover, hero, and preview PNGs
│   ├── Cover/Cover.png                # Source screenshot for cover image
│   ├── Hero/Hero.png                  # Source screenshot for hero image
│   └── Preview/Preview1–3.png        # Source screenshots for previews
└── tools/
    ├── capture_sim_screenshot.py      # Simulator capture for the store images
    ├── switch_font.py                 # Font atlas generator
    └── fonts/                         # Bebas Neue + Oswald TTFs, each with its OFL licence text
```

---

## Known issues

- Distance is always shown in km and elevation in m; the watch's unit setting is ignored.
- 12-hour mode shows no AM/PM indicator.

---

## Changelog

### 2.1.0

- New settings **Show Heart Rate** and **Show Notifications**. Turn either off to hide that box, so the time digits underneath show in full. Both start on, so the face looks the same until you change them.

### 2.0.0

A major version because it is the first release beyond the fenix 6 family.

- Added the fenix 7 family (7, 7S, 7X, Pro and no-Wi-Fi models) and fenix 8 Solar (47 mm, 51 mm). They use the same screen sizes as the fenix 6, so the face looks the same.

### 1.4.4

- Time digits now use Bebas Neue (open licence) instead of DIN Condensed Bold, a commercial font that wasn't licensed for redistribution. Same size and position.
- Added OFL licence texts for Bebas Neue and Oswald; removed the unlicensed Garmin icon font and its unused atlases.
- A missing or invalid setting now falls back to its default instead of crashing the face
- A heart-rate sample with no value now shows "--" instead of crashing the face
- Unit tests for settings validation and all display calculations (16 tests)
- Layout positions now scale with screen size, so the 6S / 6S Pro (240 px) and 6X Pro (280 px) no longer use 260 px positions
- Battery readings outside 0–100 % are clamped
- The heart icon has a thin background-coloured outline, so it no longer blends into hour digits of the same colour
- Internal clean-up (no visible change on the fenix 6 / 6 Pro): code split into data, formatting, settings and icon files; strict type checking passes
- Built `.iq` packages are no longer stored in git; added `requirements.txt` for the helper scripts

### 1.4.3

- Battery arc fill stays anchored at 10 o'clock and empties from the 2 o'clock end
- Battery arc widened from 8 px to 9 px
- Face no longer crashes if the watch reports no battery level

### 1.4.2

- Fix battery arc showing 100% on dark themes: `_dimColor` contrast logic was inverted — empty arc segment was dark gray on black background (invisible); corrected to light gray on dark / dark gray on light
- Default **Arc Battery Label** changed from None to Battery % so the numeric value is always visible out-of-the-box

### 1.4.1

- Remove battery-saver sleep mode — watch face now renders the full layout (battery arc, date, time, HR panel, notifications, bottom bar) at all times

### 1.4.0

- Fix battery arc fill: arc now drains left-to-right (10 o'clock side dims first) — reversed in 1.4.3
- Update battery arc colour thresholds: green >50 %, orange 25–50 %, red <25 %
- Add **Arc Battery Label** setting: display battery % or days remaining at 12 o'clock in ultra-small font, or none

### 1.3.2

- Fix heart rate display: match crystal-face pattern — live HR via `Activity.getActivityInfo()` during workouts, `ActivityMonitor.getHeartRateHistory(1, true)` at rest

### 1.3.1

- Fix heart rate not displaying on device (switched to `ActivityMonitor.getHeartRateHistory` with full history window)

### 1.3.0

- Removed weather — dropped background service, HTTP fetching, and Open-Meteo integration
- Added HR panel: heart icon + live heart rate on the left side of the time digits (via SensorHistory; changed to ActivityMonitor in 1.3.1)
- Added Elevation as a selectable bottom bar field
- Removed Weather Refresh Rate setting
- Replaced `Background`/`Communications`/`Positioning` permissions with `SensorHistory`

### 1.2.3

- Temperature now fetched from Open-Meteo via background service every 30 minutes
- Fixes temperature not showing due to Garmin weather sync omitting observation temp
- Graceful fallback when weather is disconnected: dim cloud placeholder and "--" shown
- Minimal always-on draw during battery-saving mode (date + time only)
- Notification count box: 3-sided rounded corners, bell icon stacked above count

### 1.1.0

- Added battery arc (10–2 o'clock, colour-coded green/orange/red)
- Added weather condition icon on left panel (sun, cloud, rain, snow, thunder, fog, wind and more)
- Added current temperature in °C below weather icon
- Added notification count box (3-sided rounded box overlaid on minute digits)
- Removed battery percentage icon and Bluetooth icon from face
- Added fenix 6X Pro to supported device list

### 1.0.0

- Initial release

---

## Licence

© 2026 Mahoneyclan. This is free software, released under the [GNU General Public License v3.0](LICENSE)
(GPL-3.0). You may share and change it under that licence; it comes with no warranty.

The Bebas Neue and Oswald fonts in `tools/fonts/` are under the SIL Open Font License 1.1
(licence texts alongside them), not the GPL.

The store images (`store_assets/`, `image-generators/`) include a picture of a Garmin fēnix
watch. Garmin owns its product design and trademarks; those pictures are not covered by the GPL.
