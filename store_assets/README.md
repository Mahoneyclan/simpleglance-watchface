# Store Assets

Images for the Garmin Connect IQ store listing.

## Files

| File | Size | Purpose |
| --- | --- | --- |
| `cover_500x500.png` | 500 × 500 px | Store cover tile |
| `hero_1440x720.png` | 1440 × 720 px | Wide banner image (optional but recommended) |
| `preview_face_500x500.png` | 500 × 500 px | Screenshot of the face alone |
| `preview_face_with_watch_500x500.png` | 500 × 500 px | Face composited onto a photo of the watch |

The app icon is not here: it is `resources/drawables/launcher_icon.png`, built into the app.

Up to **4 screenshots** (500 × 500 px each) can be uploaded in the Connect IQ store developer portal.

These images were regenerated on 31 October 2026 from 2.0.0 simulator captures (Bebas Neue digits).

## How to regenerate

1. `python3 tools/capture_sim_screenshot.py --to-inputs` builds the face, captures it from the simulator and places the capture in `image-generators/`.
2. `python3 image-generators/generate_store_assets.py` composites it and adds the title text. See `image-generators/README.md`.

`mockup.html` is an early prototype that does not match the current face; don't use it for store images.

## Upload checklist

- [ ] Cover and at least 1 screenshot (500 × 500 px), showing the Bebas Neue digits (2.0.0)
- [ ] `hero_1440x720.png`, recommended for featured placement
- [ ] App description text (under 4,000 characters)
- [ ] Privacy policy: paste or link the current `PRIVACY.md`
