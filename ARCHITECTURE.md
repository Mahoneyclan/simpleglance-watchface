# Architecture — SimpleGlance Watch Face

A Garmin Connect IQ watch face written in Monkey C. It has no network access, no background service and no stored data of its own.

## Components

```text
manifest.xml ──entry──▶ WatchFaceApp            app lifecycle
                          │ creates once, forwards settings changes
                          ▼
                        WatchFaceView           layout + drawing
                          │        │        │         │
                          ▼        ▼        ▼         ▼
                  SettingsRules  FaceData  FaceFormat  FaceIcons
                  (settings      (reads    (pure       (heart and
                   ids, defaults, the       calcs and   bell
                   validation)    watch)    formatting) drawing)
```

| File | Responsibility |
| --- | --- |
| `source/WatchFaceApp.mc` | App lifecycle. Creates the single view; on a settings change, tells the view to reload and requests a redraw. |
| `source/WatchFaceView.mc` | Layout constants (designed for 260 px, scaled per screen), cached settings, and all drawing: battery arc, date, time, side panels, bottom row. |
| `source/SettingsRules.mc` | Setting identifiers (`FIELD_*`, `ARCLABEL_*`), defaults (must match `properties.xml`) and validation. Pure, no device calls. |
| `source/FaceData.mc` | Reads watch data (activity totals, elevation history, heart rate) and returns display text, or `--` when missing. |
| `source/FaceFormat.mc` | Pure calculations and formatting: hour, date text, field text, contrast (`isDark`), battery angle/colour/label, layout scaling. |
| `source/FaceIcons.mc` | Hand-drawn heart and bell icons for the side panels. |
| `source/test/*.mc` | `(:test)` unit tests for `SettingsRules` and `FaceFormat`; compiled only with `--unit-test`. |
| `resources/settings/properties.xml` | Setting keys and default values (stored on the watch — keys and numeric values are permanent). |
| `resources/settings/settings.xml` | The settings screen shown in Garmin Connect. List values must match the constants in `SettingsRules.mc`. |
| `resources/fonts/` | `time_font.fnt` + `time_font_0.png`: the digit-only Bebas Neue bitmap font for the time (white glyphs, tinted at draw time). |
| `resources/strings/strings.xml` | App name and settings labels (English only). |
| `tools/`, `image-generators/` | Developer-only Python scripts (font atlases, simulator capture, store images). Not part of the watch build. |

Dependencies point one way: the view uses the four helper modules; `FaceData` uses `FaceFormat`; `FaceFormat` and `FaceData` use the constants in `SettingsRules`. Only `FaceData` and the view call device APIs, so everything in `SettingsRules` and `FaceFormat` is unit tested.

## Update cycle

1. **Launch:** `WatchFaceApp.getInitialView()` creates `WatchFaceView`.
2. **`onLayout`:** records the screen size, scales the layout positions to it, and loads the time font once.
3. **`onShow` / `onSettingsChanged`:** `loadSettings()` validates each setting through `SettingsRules` (falling back to the default if it's missing or invalid), caches it, and picks the contrast colours with `FaceFormat.isDark`. Settings are never read during drawing, which keeps each redraw cheap on battery.
4. **`onUpdate`** (once a minute, and whenever a redraw is requested): clears the screen and draws, in order, the battery arc, date, time (which draws both side panels on top of the digits) and bottom row.

There is no `onPartialUpdate` (no seconds), and no separate low-power layout: the full face is drawn at all times (battery-saver mode was removed in 1.4.1).

## Data sources

| Shown | Read from | Fallback |
| --- | --- | --- |
| Heart rate | `Activity.getActivityInfo().currentHeartRate` during a workout, else `ActivityMonitor.getHeartRateHistory(1, true)` | `--` |
| Notifications | `System.getDeviceSettings().notificationCount` | `0` |
| Battery | `System.getSystemStats().battery`, `.batteryInDays` | 0 %; days estimated from a 14-day full charge |
| Steps, calories, distance, floors, active minutes | `ActivityMonitor.getInfo()` | `--` |
| Elevation | `SensorHistory.getElevationHistory()` (needs the `SensorHistory` permission) | `--` |

## Layout

Positions were designed on the 260 × 260 px fenix 6 / 6 Pro: date at y = 43, time and panels at y = 135, bottom row at y = 228, panels 30 px in from each edge. `onLayout` scales these with `FaceFormat.scaled` (position × screen width ÷ 260, rounded), so on 260 px they are exactly the design values, and on 240 px (6S / 6S Pro, 7S / 7S Pro) and 280 px (6X Pro, 7X family, 8 Solar 51 mm) they move proportionally. The fenix 7 / 7 Pro and 8 Solar 47 mm are 260 px, like the 6 / 6 Pro. The screen centre and battery arc radius come from the real screen size.

Sizes are not scaled: the time digits are a fixed-size bitmap font, and system fonts are sized by each watch. The colon, side-panel box and arc pen therefore keep their designed sizes on every model.

## Settings identifiers

Property keys (`BgColor`, `HourColor`, `MinColor`, `LeftField`, `RightField`, `Use24h`, `ArcLabel`, `ShowHeartRate`, `ShowNotifications`) and their numeric values are stored on users' watches. Add new settings with defaults; never rename a key or reuse a retired value (field value 6, formerly HeartRate, is retired).
