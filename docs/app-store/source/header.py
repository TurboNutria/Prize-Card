"""Renders the App Store header and universal creative assets from header.html.

Usage: python3 header.py [output dir]            final PNGs for en, es and ca
       python3 header.py [output dir] --guides   the same with Apple's safe area drawn on top
"""
import pathlib, subprocess, sys

HERE = pathlib.Path(__file__).resolve().parent
CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
SIZES = {"header": (3840, 1646), "universal": (5244, 2950)}

args = [a for a in sys.argv[1:] if not a.startswith("--")]
guides = "--guides" in sys.argv
root = pathlib.Path(args[0]).resolve() if args else HERE.parent

for loc in ("en", "es", "ca"):
    folder = root if loc == "en" else root / loc
    folder.mkdir(parents=True, exist_ok=True)
    for kind, (w, h) in SIZES.items():
        out = folder / f"{kind}-{w}x{h}{'-guides' if guides else ''}.png"
        url = f"{(HERE / 'header.html').as_uri()}?kind={kind}&loc={loc}{'&guides=1' if guides else ''}"
        # A window taller than the page avoids headless Chrome's reserved strip; ffmpeg crops it and drops alpha.
        raw = out.with_suffix(".raw.png")
        subprocess.run([CHROME, "--headless=new", "--hide-scrollbars", "--force-device-scale-factor=1",
                        "--virtual-time-budget=4000", f"--window-size={w},{h + 200}", f"--screenshot={raw}", url],
                       check=True, capture_output=True)
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", raw, "-vf", f"crop={w}:{h}:0:0,format=rgb24", out], check=True)
        raw.unlink()
        print(out)
