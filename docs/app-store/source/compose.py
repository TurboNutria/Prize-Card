"""Builds App Store marketing images from framed screenshots.

Each slide is an HTML page sized to the exact App Store pixel size and
rendered with headless Chrome. Usage: python3 compose.py <set> [slide ids...]
"""
import json, subprocess, sys, pathlib, html

ROOT = pathlib.Path(__file__).resolve().parent.parent
import os
LOC = os.environ.get("APPLOC", "")
FRAMED = ROOT / "framed" / LOC
OUT = ROOT / "out" / LOC
PAGES = ROOT / "compose" / "pages" / LOC
ICON = "/Users/aurasilos/Developer/Deckmaster/Deckmaster/Deckmaster/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon.png"
CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"

# Colours from the app icon: four fanned cards on a red band, an ink stripe, warm paper.
THEMES = {
    "red":    {"top": "#e5352b", "bottom": "#c01d17", "text": "#ffffff", "sub": "rgba(255,255,255,.86)", "chip": "rgba(255,255,255,.16)"},
    "blue":   {"top": "#3a86e6", "bottom": "#1f5fb8", "text": "#ffffff", "sub": "rgba(255,255,255,.86)", "chip": "rgba(255,255,255,.16)"},
    "green":  {"top": "#48ad53", "bottom": "#2c8237", "text": "#ffffff", "sub": "rgba(255,255,255,.88)", "chip": "rgba(255,255,255,.16)"},
    "yellow": {"top": "#f4c430", "bottom": "#de9f12", "text": "#1b1b1f", "sub": "rgba(27,27,31,.78)", "chip": "rgba(27,27,31,.10)"},
    "ink":    {"top": "#2a2a31", "bottom": "#16161a", "text": "#ffffff", "sub": "rgba(255,255,255,.78)", "chip": "rgba(255,255,255,.12)"},
}
CARD_COLOURS = ["#3a9a45", "#2a72cf", "#d92a22", "#e2a815"]

BASE_CSS = """
@font-face{font-family:SFV;src:url("file:///Library/Fonts/SF-Pro.ttf");font-weight:1 1000;font-stretch:30%% 150%%}
*{box-sizing:border-box;margin:0;padding:0}
html,body{width:%(w)dpx;height:%(h)dpx;overflow:hidden}
body{font-family:SFV,-apple-system,sans-serif;-webkit-font-smoothing:antialiased;position:relative;background:#f4f3f0}
.band{position:absolute;left:0;right:0;top:0;height:%(band)dpx;background:linear-gradient(180deg,%(top)s,%(bottom)s)}
.band::after{content:"";position:absolute;inset:0;background:radial-gradient(120%% 70%% at 85%% 0%%,rgba(255,255,255,.18),transparent 60%%)}
.stripe{position:absolute;left:0;right:0;top:%(band)dpx;height:%(stripe)dpx;background:#1b1b1f}
.paper{position:absolute;left:0;right:0;top:%(paperTop)dpx;bottom:0;background:#f4f3f0}
.eyebrow{display:inline-flex;align-items:center;gap:%(chipGap)dpx;padding:%(chipPadY)dpx %(chipPadX)dpx;border-radius:999px;background:%(chip)s;color:%(text)s;
  font-weight:700;font-size:%(eyebrow)dpx;letter-spacing:.14em;text-transform:uppercase;font-variation-settings:"wdth" 120}
.eyebrow i{display:block;width:%(dot)dpx;height:%(dotH)dpx;border-radius:%(dotR)dpx;background:var(--dot);border:%(dotB)dpx solid #fff;transform:rotate(-8deg)}
h1{color:%(text)s;font-weight:850;font-size:%(h1)dpx;line-height:1.02;letter-spacing:-.01em;font-variation-settings:"wdth" 132}
p.sub{color:%(sub)s;font-weight:500;font-size:%(sub_size)dpx;line-height:1.28;font-variation-settings:"wdth" 100}
.card{position:absolute;border-radius:var(--r);border:var(--b) solid #fff;box-shadow:0 30px 60px rgba(0,0,0,.18)}
.card::before{content:"";position:absolute;left:12%%;right:12%%;top:12%%;height:38%%;border-radius:calc(var(--r)*.6);background:rgba(255,255,255,.38)}
.card::after{content:"";position:absolute;left:12%%;width:62%%;top:60%%;height:6%%;border-radius:99px;background:rgba(255,255,255,.4);box-shadow:0 calc(var(--h)*.1) 0 rgba(255,255,255,.4)}
.device{position:absolute;filter:drop-shadow(0 50px 70px rgba(0,0,0,.35)) drop-shadow(0 10px 20px rgba(0,0,0,.2))}
"""


def card(x, y, w, rot, colour, z=0):
    h = w * 1.4
    return (f'<div class="card" style="left:{x}px;top:{y}px;width:{w}px;height:{h}px;--h:{h}px;--r:{w*.09}px;--b:{w*.045}px;'
            f'background:linear-gradient(160deg,{colour},{colour}cc);transform:rotate({rot}deg);z-index:{z}"></div>')


def text_block(s, left, top, width, align="left"):
    dot = CARD_COLOURS[s.get("dot", 2)]
    sub = f'<p class="sub" style="margin-top:var(--gap2)">{html.escape(s["sub"])}</p>' if s.get("sub") else ""
    return (f'<div style="position:absolute;left:{left}px;top:{top}px;width:{width}px;text-align:{align};z-index:5">'
            f'<span class="eyebrow" style="--dot:{dot}"><i></i>{html.escape(s["eyebrow"])}</span>'
            f'<h1 style="margin-top:var(--gap1)">{s["title"]}</h1>{sub}</div>')


def render(name, w, h, body, css_vars):
    PAGES.mkdir(parents=True, exist_ok=True)
    OUT.mkdir(parents=True, exist_ok=True)
    OUT.mkdir(parents=True, exist_ok=True)
    css = BASE_CSS % css_vars
    page = PAGES / f"{name}.html"
    page.write_text(f"<!doctype html><html><head><meta charset='utf-8'><style>{css}</style></head><body>{body}</body></html>")
    png = OUT / f"{name}.png"
    subprocess.run([CHROME, "--headless=new", "--disable-gpu", "--hide-scrollbars", "--allow-file-access-from-files",
                    "--force-device-scale-factor=1", f"--window-size={w},{h}", "--virtual-time-budget=4000",
                    f"--screenshot={png}", page.as_uri()], check=True, capture_output=True)
    # Strip alpha: App Store Connect rejects screenshots with transparency.
    subprocess.run(["sips", "-s", "format", "jpeg", "-s", "formatOptions", "95", str(png), "--out", str(png.with_suffix(".jpg"))], check=True, capture_output=True)
    subprocess.run(["sips", "-s", "format", "png", str(png.with_suffix(".jpg")), "--out", str(png)], check=True, capture_output=True)
    png.with_suffix(".jpg").unlink()
    print(png)


def portrait(name, s, w, h, framed_w, framed_h, scale):
    """Phone or tablet portrait slide: caption on the colour band, device below."""
    t = THEMES[s["theme"]]
    u = w / 1320  # layout unit, relative to the 6.9" iPhone
    tall = h / w > 1.6
    band = int(h * (0.47 if tall else 0.44))
    stripe = int(70 * u)
    dev_w = int(w * scale)
    dev_h = int(dev_w * framed_h / framed_w)
    dev_top = int(h * (0.255 if tall else 0.315))
    dev_left = (w - dev_w) // 2
    vars_ = dict(w=w, h=h, band=band, stripe=stripe, paperTop=band + stripe, top=t["top"], bottom=t["bottom"], text=t["text"], sub=t["sub"], chip=t["chip"],
                 eyebrow=int(34 * u), chipGap=int(18 * u), chipPadY=int(16 * u), chipPadX=int(30 * u), dot=int(26 * u), dotH=int(36 * u), dotR=int(5 * u), dotB=int(3 * u),
                 h1=int((112 if tall else 104) * u), sub_size=int((46 if tall else 42) * u))
    cards = ""
    if s.get("cards", True):
        cw = int(250 * u)
        y = band + stripe + int(150 * u)
        cards = (card(int(-60 * u), y, cw, -16, CARD_COLOURS[0]) + card(int(90 * u), y + int(220 * u), cw, -6, CARD_COLOURS[1]) +
                 card(w - cw - int(90 * u), y + int(200 * u), cw, 8, CARD_COLOURS[2]) + card(w - cw + int(60 * u), y - int(10 * u), cw, 17, CARD_COLOURS[3]))
    body = (f'<div class="band"></div><div class="stripe"></div><div class="paper"></div>{cards}'
            f'<img class="device" src="{FRAMED / s["shot"]}" style="left:{dev_left}px;top:{dev_top}px;width:{dev_w}px;z-index:3">'
            + text_block(s, int(96 * u), int((150 if tall else 130) * u), w - int(192 * u)))
    body = body.replace("var(--gap1)", f"{int(34*u)}px").replace("var(--gap2)", f"{int(30*u)}px")
    render(name, w, h, body, vars_)


def landscape(name, s, w, h, framed_w, framed_h, scale):
    """Mac or banner slide: caption on the left, device on the right."""
    t = THEMES[s["theme"]]
    u = w / 2880
    band = int(h * 0.62)
    stripe = int(56 * u)
    dev_w = int(w * scale)
    dev_h = int(dev_w * framed_h / framed_w)
    dev_left = w - dev_w - int(s.get("right", 110) * u)
    dev_top = int((h - dev_h) / 2 + s.get("dy", 60) * u)
    vars_ = dict(w=w, h=h, band=band, stripe=stripe, paperTop=band + stripe, top=t["top"], bottom=t["bottom"], text=t["text"], sub=t["sub"], chip=t["chip"],
                 eyebrow=int(36 * u), chipGap=int(18 * u), chipPadY=int(16 * u), chipPadX=int(30 * u), dot=int(26 * u), dotH=int(36 * u), dotR=int(5 * u), dotB=int(3 * u),
                 h1=int(118 * u), sub_size=int(46 * u))
    cw = int(230 * u)
    cards = card(int(120 * u), band + stripe + int(110 * u), cw, -14, CARD_COLOURS[0]) + card(int(330 * u), band + stripe + int(170 * u), cw, -4, CARD_COLOURS[1]) + \
        card(int(540 * u), band + stripe + int(150 * u), cw, 7, CARD_COLOURS[2]) + card(int(750 * u), band + stripe + int(90 * u), cw, 16, CARD_COLOURS[3])
    body = (f'<div class="band"></div><div class="stripe"></div><div class="paper"></div>{cards}'
            f'<img class="device" src="{FRAMED / s["shot"]}" style="left:{dev_left}px;top:{dev_top}px;width:{dev_w}px;z-index:3">'
            + text_block(s, int(140 * u), int(250 * u), int(1020 * u)))
    body = body.replace("var(--gap1)", f"{int(36*u)}px").replace("var(--gap2)", f"{int(32*u)}px")
    render(name, w, h, body, vars_)


def mac(name, s, w, h, framed_w, framed_h, scale):
    """Mac slide: caption across the top, the laptop large below, its base cropped."""
    t = THEMES[s["theme"]]
    u = w / 2880
    band = int(h * 0.56)
    stripe = int(48 * u)
    dev_w = int(w * scale)
    dev_left = (w - dev_w) // 2
    dev_top = int(470 * u)
    vars_ = dict(w=w, h=h, band=band, stripe=stripe, paperTop=band + stripe, top=t["top"], bottom=t["bottom"], text=t["text"], sub=t["sub"], chip=t["chip"],
                 eyebrow=int(32 * u), chipGap=int(16 * u), chipPadY=int(14 * u), chipPadX=int(26 * u), dot=int(24 * u), dotH=int(32 * u), dotR=int(5 * u), dotB=int(3 * u),
                 h1=int(104 * u), sub_size=int(40 * u))
    cw = int(260 * u)
    y = band + stripe + int(120 * u)
    cards = (card(int(-40 * u), y, cw, -16, CARD_COLOURS[0]) + card(int(150 * u), y + int(150 * u), cw, -6, CARD_COLOURS[1]) +
             card(w - cw - int(150 * u), y + int(140 * u), cw, 8, CARD_COLOURS[2]) + card(w - cw + int(40 * u), y, cw, 17, CARD_COLOURS[3]))
    s = dict(s, title=s["title"].replace("<br>", " "))
    body = (f'<div class="band"></div><div class="stripe"></div><div class="paper"></div>{cards}'
            f'<img class="device" src="{FRAMED / s["shot"]}" style="left:{dev_left}px;top:{dev_top}px;width:{dev_w}px;z-index:3">'
            + text_block(s, int(170 * u), int(110 * u), w - int(340 * u)))
    body = body.replace("var(--gap1)", f"{int(26*u)}px").replace("var(--gap2)", f"{int(22*u)}px")
    render(name, w, h, body, vars_)


def duo(name, s, w, h, framed_w, framed_h, scale):
    """iPhone Duo slide: caption on the colour band, one or more folded devices below.

    Each entry in s["devices"] places a framed shot: width as a share of the
    canvas, centre x as a share, top as a share of the height, and a tilt."""
    t = THEMES[s["theme"]]
    u = w / 1320
    band = int(h * 0.47)
    stripe = int(70 * u)
    vars_ = dict(w=w, h=h, band=band, stripe=stripe, paperTop=band + stripe, top=t["top"], bottom=t["bottom"], text=t["text"], sub=t["sub"], chip=t["chip"],
                 eyebrow=int(34 * u), chipGap=int(18 * u), chipPadY=int(16 * u), chipPadX=int(30 * u), dot=int(26 * u), dotH=int(36 * u), dotR=int(5 * u), dotB=int(3 * u),
                 h1=int(112 * u), sub_size=int(46 * u))
    cw = int(250 * u)
    y = h - int(760 * u)
    cards = (card(int(-70 * u), y, cw, -16, CARD_COLOURS[0]) + card(int(110 * u), y + int(250 * u), cw, -6, CARD_COLOURS[1]) +
             card(w - cw - int(110 * u), y + int(230 * u), cw, 8, CARD_COLOURS[2]) + card(w - cw + int(70 * u), y - int(10 * u), cw, 17, CARD_COLOURS[3]))
    devices = ""
    for z, d in enumerate(s["devices"]):
        dw = int(w * d["width"])
        left = int(w * d.get("x", 0.5) - dw / 2)
        devices += (f'<img class="device" src="{FRAMED / d["shot"]}" style="left:{left}px;top:{int(h * d["top"])}px;width:{dw}px;'
                    f'transform:rotate({d.get("rot", 0)}deg);z-index:{3 + z}">')
    body = (f'<div class="band"></div><div class="stripe"></div><div class="paper"></div>{cards}{devices}'
            + text_block(s, int(96 * u), int(150 * u), w - int(192 * u)))
    body = body.replace("var(--gap1)", f"{int(34*u)}px").replace("var(--gap2)", f"{int(30*u)}px")
    render(name, w, h, body, vars_)


def size_of(path):
    out = subprocess.run(["sips", "-g", "pixelWidth", "-g", "pixelHeight", str(path)], capture_output=True, text=True).stdout.split()
    return int(out[out.index("pixelWidth:") + 1]), int(out[out.index("pixelHeight:") + 1])


if __name__ == "__main__":
    config = json.loads((ROOT / "compose" / (f"slides-{LOC}.json" if LOC else "slides.json")).read_text())
    which, only = sys.argv[1], set(sys.argv[2:])
    spec = config[which]
    for s in spec["slides"]:
        if only and s["id"] not in only:
            continue
        fw, fh = size_of(FRAMED / s["shot"]) if "shot" in s else (0, 0)
        fn = {"portrait": portrait, "landscape": landscape, "mac": mac, "duo": duo}[s.get("layout", spec["layout"])]
        fn(f'{which}-{s["id"]}', s, spec["w"], spec["h"], fw, fh, s.get("scale", spec["scale"]))
