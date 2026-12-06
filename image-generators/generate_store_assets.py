"""
generate_store_assets.py
Generates Connect IQ store assets in one pass.

Outputs written to store_assets/:
  cover_500x500.png
  hero_1440x720.png
  preview_face_500x500.png
  preview_face_with_watch_500x500.png

Requirements:
  pip install pillow numpy

Run from repo root:
  python image-generators/generate_store_assets.py
"""

from PIL import Image, ImageDraw, ImageFont
import numpy as np
from pathlib import Path

# ── Paths ─────────────────────────────────────────────────────────────────────
HERE  = Path(__file__).parent
ROOT  = HERE.parent
STORE = ROOT / "store_assets"

# ── App text shown on cover / hero ────────────────────────────────────────────
APP_TITLE    = "SimpleGlance"
APP_SUBTITLE = "fenix Watch Face"
APP_META     = "Customisable colours & data fields"
APP_FEAT     = "Time  ·  Date  ·  Heart rate  ·  Notifications  ·  Battery"

# ── Colour palette ────────────────────────────────────────────────────────────
# Security: an open-licence (OFL) font bundled with its licence; macOS system
# fonts such as SF are not licensed for published marketing images.
FONT    = str(ROOT / "tools" / "fonts" / "BebasNeue-Regular.ttf")
BG_DARK = np.array([12, 17, 32], dtype=float)
BG_RGB  = (12, 17, 32)
WHITE   = (255, 255, 255)
SUBWHT  = (190, 200, 215)
GREY    = (130, 145, 165)
DIMGREY = (90, 105, 120)


# ── Shared helpers ────────────────────────────────────────────────────────────

def grad_color(x: int, g_start: int, g_end: int) -> np.ndarray:
    t = max(0.0, min(1.0, (x - g_start) / (g_end - g_start)))
    return (BG_DARK * (1 - t) + 255 * t).astype(np.uint8)


def gradient_canvas(w: int, h: int, g_start: int, g_end: int) -> Image.Image:
    arr = np.zeros((h, w, 3), dtype=np.uint8)
    for x in range(w):
        arr[:, x] = grad_color(x, g_start, g_end)
    return Image.fromarray(arr, "RGB")


def remove_watch_bg(img: Image.Image, wx: int, g_start: int, g_end: int) -> Image.Image:
    """Replace the white simulator chrome with the matching gradient colour."""
    ww, wh = img.size
    tmp  = img.copy()
    FILL = (1, 254, 1)
    seeds = (
        [(x, 0)      for x in range(0, ww, 6)] +
        [(x, wh - 1) for x in range(0, ww, 6)] +
        [(0, y)      for y in range(0, wh, 6)] +
        [(ww - 1, y) for y in range(0, wh, 6)]
    )
    for seed in seeds:
        if all(c > 200 for c in tmp.getpixel(seed)):
            ImageDraw.floodfill(tmp, seed, FILL, thresh=40)
    tmp_arr   = np.array(tmp)
    watch_arr = np.array(img)
    mask = (tmp_arr[:, :, 0] == 1) & (tmp_arr[:, :, 1] == 254) & (tmp_arr[:, :, 2] == 1)
    for px in range(ww):
        watch_arr[mask[:, px], px] = grad_color(wx + px, g_start, g_end)
    return Image.fromarray(watch_arr, "RGB")


# ── Cover 500×500 ─────────────────────────────────────────────────────────────

def generate_cover() -> None:
    src = HERE / "Cover" / "Cover.png"
    if not src.exists():
        print(f"Skipped cover — source not found: {src}")
        return
    W, H, GS, GE = 500, 500, 180, 380

    raw   = Image.open(src).convert("RGB")
    wh    = 360
    ww    = int(raw.width * wh / raw.height)
    wx    = W - ww - 5
    wy    = (H - wh) // 2
    watch = remove_watch_bg(raw.resize((ww, wh), Image.LANCZOS), wx, GS, GE)

    canvas = gradient_canvas(W, H, GS, GE)
    canvas.paste(watch, (wx, wy))

    draw    = ImageDraw.Draw(canvas)
    f_title = ImageFont.truetype(FONT, 28)
    f_sub   = ImageFont.truetype(FONT, 20)
    f_meta  = ImageFont.truetype(FONT, 14)
    f_feat  = ImageFont.truetype(FONT, 12)

    X, y = 20, 100
    draw.text((X, y), APP_TITLE, font=f_title, fill=WHITE)
    y += f_title.getbbox(APP_TITLE)[3] + 8
    draw.text((X, y), APP_SUBTITLE, font=f_sub, fill=SUBWHT)
    y += f_sub.getbbox(APP_SUBTITLE)[3] + 28
    draw.text((X, y), APP_META, font=f_meta, fill=GREY)
    y += f_meta.getbbox(APP_META)[3] + 6
    draw.text((X, y), APP_FEAT, font=f_feat, fill=DIMGREY)

    out = STORE / "cover_500x500.png"
    canvas.save(out)
    print(f"Saved {out}")


# ── Hero 1440×720 ─────────────────────────────────────────────────────────────

def generate_hero() -> None:
    src = HERE / "Hero" / "Hero.png"
    if not src.exists():
        print(f"Skipped hero — source not found: {src}")
        return
    W, H, GS, GE = 1440, 720, 500, 950

    raw   = Image.open(src).convert("RGB")
    wh    = 700
    ww    = int(raw.width * wh / raw.height)
    wx    = W - ww - 10
    wy    = (H - wh) // 2
    watch = remove_watch_bg(raw.resize((ww, wh), Image.LANCZOS), wx, GS, GE)

    canvas = gradient_canvas(W, H, GS, GE)
    canvas.paste(watch, (wx, wy))

    draw    = ImageDraw.Draw(canvas)
    f_title = ImageFont.truetype(FONT, 92)
    f_sub   = ImageFont.truetype(FONT, 52)
    f_meta  = ImageFont.truetype(FONT, 26)
    f_feat  = ImageFont.truetype(FONT, 22)

    X  = 55
    y1 = 148
    draw.text((X, y1), APP_TITLE, font=f_title, fill=WHITE)
    y2 = y1 + f_title.getbbox(APP_TITLE)[3] + 16
    draw.text((X, y2), APP_SUBTITLE, font=f_sub, fill=SUBWHT)
    y3 = y2 + f_sub.getbbox(APP_SUBTITLE)[3] + 38
    draw.text((X, y3), APP_META, font=f_meta, fill=GREY)
    y4 = y3 + f_meta.getbbox(APP_META)[3] + 10
    draw.text((X, y4), APP_FEAT, font=f_feat, fill=DIMGREY)

    out = STORE / "hero_1440x720.png"
    canvas.save(out)
    print(f"Saved {out}")


# ── Previews 500×500 ──────────────────────────────────────────────────────────

def make_preview(src: Path, dst: Path, inner: int = 440) -> None:
    """Resize src to fit within a 440px square, centred on a 500×500 dark canvas."""
    img    = Image.open(src).convert("RGB")
    ow, oh = img.size
    scale  = min(inner / ow, inner / oh)
    sw, sh = int(ow * scale), int(oh * scale)
    img    = img.resize((sw, sh), Image.LANCZOS)
    canvas = Image.new("RGB", (500, 500), BG_RGB)
    canvas.paste(img, ((500 - sw) // 2, (500 - sh) // 2))
    canvas.save(dst)
    print(f"Saved {dst}  ({sw}×{sh} → 500×500)")


def generate_previews() -> None:
    src      = HERE / "Preview"
    previews = [
        ("Preview1.png",  "preview_face_with_watch_500x500.png"),
        ("Preview3.png",  "preview_face_500x500.png"),
    ]
    for name, out in previews:
        p = src / name
        if p.exists():
            make_preview(p, STORE / out)
        else:
            print(f"Skipped {out} — source not found: {p}")


# ── Entry point ───────────────────────────────────────────────────────────────

def main() -> None:
    STORE.mkdir(parents=True, exist_ok=True)
    generate_cover()
    generate_hero()
    generate_previews()


if __name__ == "__main__":
    main()
