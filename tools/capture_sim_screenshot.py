#!/usr/bin/env python3
"""
capture_sim_screenshot.py — capture the watch face from the Connect IQ simulator
as the input image for image-generators/generate_store_assets.py.

Usage:
    python3 tools/capture_sim_screenshot.py                    # fenix6pro → bin/screenshots/fenix6pro.png
    python3 tools/capture_sim_screenshot.py fenix7             # another product id from manifest.xml
    python3 tools/capture_sim_screenshot.py --to-inputs        # also copy into the four generator inputs
    python3 tools/capture_sim_screenshot.py --no-build         # reuse the last bin/screenshots/<device>.prg

Builds the face, loads it in the simulator (starting the simulator if needed),
captures only the simulator window with macOS `screencapture`, and crops off the
window's title bar, border and status bar. The face uses whatever settings the
simulator currently holds: change them first in File → Edit Settings… if wanted.

Needs: Pillow (requirements.txt), Xcode command-line tools (for `swift`), and
Screen Recording permission for the app running this script (System Settings →
Privacy & Security). Without that permission the capture shows no window content.
Set CIQ_SDK to your Connect IQ SDK folder if it isn't at the default path below.
"""

import argparse, os, shutil, socket, subprocess, sys, time
from PIL import Image

TOOLS_DIR   = os.path.dirname(os.path.abspath(__file__))
PROJECT_DIR = os.path.dirname(TOOLS_DIR)
# bin/ is git-ignored, so raw captures and builds never end up in a commit.
OUT_DIR     = os.path.join(PROJECT_DIR, "bin", "screenshots")
GEN_DIR     = os.path.join(PROJECT_DIR, "image-generators")
SDK         = os.environ.get(
    "CIQ_SDK",
    os.path.expanduser("~/Library/Application Support/Garmin/ConnectIQ/Sdks/connectiq-sdk-mac-8.1.1-2025-03-27-66dae750f"),
)

# Generator inputs that take the plain simulator capture (see image-generators/README.md).
INPUT_SLOTS = ["Cover/Cover.png", "Hero/Hero.png", "Preview/Preview1.png", "Preview/Preview3.png"]

# Window chrome to crop, in points, measured on the SDK 8.1.1 simulator on macOS:
# 28 px title bar + 1 px separator on top, a 30 px status bar (backlight, memory)
# at the bottom, and a 1 px grey border plus white margin at the sides. A fenix 6 Pro
# window (403 × 614) crops to 398 × 555, the size the generator was laid out for.
CROP_LEFT, CROP_TOP, CROP_RIGHT, CROP_BOTTOM = 2, 29, 3, 30

# The simulator listens on this port once it's ready to accept apps from monkeydo.
SIM_PORT = 1234

# Seconds to let the face load and draw its first frame before capturing.
LOAD_WAIT = 8

# Prints "<window id> <owner>" for the on-screen Connect IQ simulator window.
# Swift is used because CoreGraphics' window list isn't reachable from the standard Python library.
FIND_WINDOW_SWIFT = """
import CoreGraphics
let list = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]] ?? []
for w in list where (w[kCGWindowLayer as String] as? Int) == 0 {
    let owner = w[kCGWindowOwnerName as String] as? String ?? ""
    if owner.contains("Connect IQ Device Simulator") { print(w[kCGWindowNumber as String] as? Int ?? 0); break }
}
"""


def other_build_running() -> bool:
    """True if another build or simulator run is active (the owner's one-at-a-time rule).
    The [x] brackets stop the pattern matching this check's own command line."""
    pattern = "[b]in/monkeydo |[m]onkeybrains\\.jar|[x]codebuild "
    return subprocess.run(["pgrep", "-f", pattern], capture_output=True).returncode == 0


def simulator_ready() -> bool:
    """True when the simulator accepts connections on SIM_PORT."""
    with socket.socket() as s:
        s.settimeout(1)
        return s.connect_ex(("127.0.0.1", SIM_PORT)) == 0


def start_simulator() -> None:
    """Start the simulator if it isn't running, and wait up to 60 s for it."""
    if simulator_ready():
        return
    subprocess.Popen([os.path.join(SDK, "bin", "connectiq")],
                     stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    for _ in range(60):
        time.sleep(1)
        if simulator_ready():
            return
    sys.exit("The simulator did not start within 60 seconds.")


def build(device: str, prg: str) -> None:
    """Build the face for `device` into `prg`, stopping on a build failure."""
    cmd = [os.path.join(SDK, "bin", "monkeyc"), "-f", os.path.join(PROJECT_DIR, "monkey.jungle"),
           "-d", device, "-y", os.path.join(PROJECT_DIR, "developer_key"), "-o", prg, "-w"]
    result = subprocess.run(cmd, capture_output=True, text=True, timeout=900)
    if result.returncode != 0:
        sys.exit(f"Build failed for {device}:\n{result.stdout}{result.stderr}")


def find_window() -> int:
    """Return the simulator's window id, or stop with a message if it isn't on screen."""
    result = subprocess.run(["swift", "-e", FIND_WINDOW_SWIFT], capture_output=True, text=True, timeout=120)
    text = result.stdout.strip()
    if not text.isdigit() or text == "0":
        sys.exit("Couldn't find the simulator window. Is it open, and not minimised?")
    return int(text)


def capture(device: str, prg: str) -> str:
    """Load `prg` in the simulator, capture its window and save the cropped face.
    @return path of the cropped PNG"""
    raw = os.path.join(OUT_DIR, f"{device}-window.png")
    out = os.path.join(OUT_DIR, f"{device}.png")
    start_simulator()
    loader = subprocess.Popen([os.path.join(SDK, "bin", "monkeydo"), prg, device],
                              stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    try:
        time.sleep(LOAD_WAIT)
        # -o leaves out the window shadow; -x skips the shutter sound.
        subprocess.run(["screencapture", "-x", "-o", "-l", str(find_window()), raw], check=True, timeout=60)
    finally:
        if loader.poll() is None:
            loader.terminate()
    img = Image.open(raw).convert("RGB")
    w, h = img.size
    img.crop((CROP_LEFT, CROP_TOP, w - CROP_RIGHT, h - CROP_BOTTOM)).save(out)
    return out


def main() -> None:
    parser = argparse.ArgumentParser(description="Capture the watch face from the Connect IQ simulator.")
    parser.add_argument("device", nargs="?", default="fenix6pro",
                        help="product id from manifest.xml (default fenix6pro, the frame used by the store images)")
    parser.add_argument("--to-inputs", action="store_true",
                        help="copy the capture into the four image-generators input slots")
    parser.add_argument("--no-build", action="store_true", help="reuse the last build for this device")
    args = parser.parse_args()

    if other_build_running():
        sys.exit("Another build or simulator run is active. Try again when it has finished.")
    os.makedirs(OUT_DIR, exist_ok=True)
    prg = os.path.join(OUT_DIR, f"{args.device}.prg")
    if not args.no_build:
        build(args.device, prg)
    elif not os.path.exists(prg):
        sys.exit(f"No earlier build at {prg}; run without --no-build.")

    out = capture(args.device, prg)
    size = Image.open(out).size
    print(f"Saved {out} ({size[0]} × {size[1]})")
    if args.to_inputs:
        for slot in INPUT_SLOTS:
            shutil.copyfile(out, os.path.join(GEN_DIR, slot))
            print(f"Copied to image-generators/{slot}")


if __name__ == "__main__":
    main()
