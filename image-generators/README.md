# Image Generators

Python scripts that produce all Connect IQ store images in one pass.

## What it generates

All output goes into `../store_assets/`:

| Output file | Size |
|-------------|------|
| `cover_500x500.png` | 500 × 500 |
| `hero_1440x720.png` | 1440 × 720 |
| `preview_face_500x500.png` | 500 × 500 |
| `preview_face_with_watch_500x500.png` | 500 × 500 |

## Prerequisites

Python 3 and the pinned packages in the repo's `requirements.txt`:

```bash
python3 -m pip install -r requirements.txt
```

## Input images (place these before running)

```
image-generators/
├── Cover/
│   └── Cover.png          # Simulator screenshot of watch face — portrait crop
├── Hero/
│   └── Hero.png           # Same or wider crop for the banner
└── Preview/
    ├── Preview1.png       # Screenshot composited onto a watch photo → preview_face_with_watch
    └── Preview3.png       # Plain simulator screenshot (no watch frame) → preview_face
```

### How to get the simulator screenshot

From the repo root:

```bash
python3 tools/capture_sim_screenshot.py --to-inputs
```

This builds the face for fenix 6 Pro, loads it in the simulator, captures the simulator window, crops it to the watch (398 × 555) and copies it into Cover, Hero, Preview1 and Preview3. Change the face's colours or fields first in the simulator (File → Edit Settings…) if you want a different look. It needs Screen Recording permission for the app you run it from (System Settings → Privacy & Security).

To do it by hand instead: run the face in the simulator, use File → Export Screenshot, and save the image to the folders above.

## Run

```bash
# From the repo root:
python image-generators/generate_store_assets.py
```

Output files appear in `store_assets/`.

## Customise

Edit the constants at the top of `generate_store_assets.py` to change:
- `APP_TITLE` — text shown on the cover and hero images
- `BG_DARK` / `BG_RGB` — background gradient colour
- Font sizes and positions
