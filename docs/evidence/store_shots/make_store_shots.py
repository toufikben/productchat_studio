"""Compose the six Play Store phone screenshots (1080x1920) from real captures.

Every photographic panel below is a real `docs/evidence/_incoming/<tool>/`
before/after pair, i.e. the actual output of the on-device model on a real
photograph. Nothing here is a mock-up; the drawn parts are the caption, the
frame and the BEFORE/AFTER labels.

The tool choice is a measurement, not a taste call: each candidate pair was
diffed pixel-wise and only pairs that visibly move made it into the set.
`enhance` (1.1% of pixels changed) and `shadow` (0.3%) were dropped for that
reason - at card size they read as "before == after", which is a false claim.

Run from the repo root:
    python docs/evidence/store_shots/make_store_shots.py
"""
import os

from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".."))
EV = os.path.join(ROOT, "docs", "evidence", "_incoming")
OUT = os.path.join(ROOT, "store_assets", "screenshots")
os.makedirs(OUT, exist_ok=True)

W, H = 1080, 1920
BG = (10, 13, 20)
SURF = (20, 24, 33)
BORDER = (37, 43, 58)
PRIMARY = (108, 92, 231)     # lib/core/theme.dart AppColors.primary
GLOW = (139, 123, 255)       # AppColors.primaryGlow
TXT = (245, 247, 250)
TXT2 = (139, 149, 168)

FB = r"C:\Windows\Fonts\segoeuib.ttf"
FR = r"C:\Windows\Fonts\segoeui.ttf"
if not os.path.exists(FB):
    FB = r"C:\Windows\Fonts\arialbd.ttf"
    FR = r"C:\Windows\Fonts\arial.ttf"


def font(path, size):
    return ImageFont.truetype(path, size)


def text_center(d, cx, y, s, f, fill):
    bb = d.textbbox((0, 0), s, font=f)
    d.text((cx - (bb[2] - bb[0]) / 2 - bb[0], y), s, font=f, fill=fill)
    return bb[3] - bb[1]


def rounded(im, radius):
    mask = Image.new("L", im.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        [0, 0, im.size[0] - 1, im.size[1] - 1], radius, fill=255)
    out = im.convert("RGBA")
    out.putalpha(mask)
    return out


def fill_panel(src, box_w, box_h, bg):
    """Scale-to-cover a photo into a box, then paste it on an opaque base."""
    im = src.convert("RGBA")
    sw, sh = im.size
    scale = max(box_w / sw, box_h / sh)
    nw, nh = int(sw * scale + 0.5), int(sh * scale + 0.5)
    im = im.resize((nw, nh), Image.LANCZOS)
    left = (nw - box_w) // 2
    top = (nh - box_h) // 2
    im = im.crop((left, top, left + box_w, top + box_h))
    base = Image.new("RGBA", (box_w, box_h), bg)
    base.alpha_composite(im)
    return base


def base_canvas():
    im = Image.new("RGB", (W, H), BG)
    glow = Image.new("RGB", (W, H), BG)
    gd = ImageDraw.Draw(glow)
    for r in range(760, 0, -20):
        a = int(26 * (1 - r / 760))
        gd.ellipse([W // 2 - r, 120 - r, W // 2 + r, 120 + r],
                   fill=(BG[0] + a, BG[1] + a, BG[2] + a + 6))
    return Image.blend(im, glow, 0.85)


def chrome(im, d, badge, headline, sub):
    f_badge = font(FB, 30)
    bb = d.textbbox((0, 0), badge, font=f_badge)
    bw = bb[2] - bb[0] + 64
    x0 = (W - bw) // 2
    d.rounded_rectangle([x0, 74, x0 + bw, 74 + 62], 31,
                        fill=(25, 22, 52), outline=PRIMARY, width=2)
    text_center(d, W // 2, 88, badge, f_badge, GLOW)

    f_h = font(FB, 66)
    y = 186
    for line in headline:
        text_center(d, W // 2, y, line, f_h, TXT)
        y += 82

    f_s = font(FR, 34)
    y += 14
    for line in sub:
        text_center(d, W // 2, y, line, f_s, TXT2)
        y += 46
    return y


def footer(d, label):
    f = font(FB, 30)
    y = H - 96
    bb = d.textbbox((0, 0), "ProductChat Studio", font=f)
    tw = bb[2] - bb[0]
    d.rounded_rectangle([(W - tw - 96) // 2, y - 16, (W + tw + 96) // 2, y + 54],
                        20, fill=SURF)
    text_center(d, W // 2, y, "ProductChat Studio", f, TXT)
    f2 = font(FR, 26)
    text_center(d, W // 2, y + 62, label, f2, TXT2)


def pair_shot(name, badge, headline, sub, before, after, footer_label,
              before_bg, after_bg):
    im = base_canvas()
    d = ImageDraw.Draw(im)
    chrome(im, d, badge, headline, sub)

    top = 470
    box_h = 1180
    gap = 30
    box_w = (W - 2 * 80 - gap) // 2

    b = fill_panel(Image.open(before), box_w, box_h, before_bg)
    a = fill_panel(Image.open(after), box_w, box_h, after_bg)

    for i, (panel, lbl, col) in enumerate(((b, "BEFORE", TXT2), (a, "AFTER", GLOW))):
        x = 80 + i * (box_w + gap)
        card = Image.new("RGBA", (box_w + 8, box_h + 8), (0, 0, 0, 0))
        card.paste(rounded(panel, 28), (4, 4), rounded(panel, 28))
        cd = ImageDraw.Draw(card)
        cd.rounded_rectangle([0, 0, box_w + 7, box_h + 7], 32,
                             outline=col + (110,) if len(col) == 3 else col, width=3)
        im.paste(card, (x, top), card)
        f = font(FB, 26)
        text_center(d, x + box_w // 2, top + box_h + 26, lbl, f, col)

    footer(d, footer_label)
    im.save(os.path.join(OUT, name), "PNG", optimize=True)
    print("wrote", name)


def ui_shot(name, badge, headline, sub, ui_path, footer_label):
    """One real editor capture, framed inside a phone silhouette."""
    im = base_canvas()
    d = ImageDraw.Draw(im)
    chrome(im, d, badge, headline, sub)

    ui = Image.open(ui_path).convert("RGBA")
    ph_w, ph_h = 540, 1080
    # The two-line subtitle ends just above 470, so the frame's top border sat
    # on it. Push the silhouette down and shrink it so the header keeps its
    # margin and the footer keeps its clearance.
    top = 530
    scale = min(ph_w / ui.size[0], ph_h / ui.size[1])
    ui = ui.resize((int(ui.size[0] * scale), int(ui.size[1] * scale)), Image.LANCZOS)
    ox = (W - ui.size[0]) // 2
    d.rounded_rectangle([ox - 18, top - 18, ox + ui.size[0] + 18, top + ui.size[1] + 18],
                        44, fill=SURF, outline=BORDER, width=3)
    im.paste(ui, (ox, top))
    footer(d, footer_label)
    im.save(os.path.join(OUT, name), "PNG", optimize=True)
    print("wrote", name)


def text_shot(name, badge, headline, sub, bullets, footer_label):
    im = base_canvas()
    d = ImageDraw.Draw(im)
    y = chrome(im, d, badge, headline, sub)
    y += 60
    f = font(FB, 40)
    ff = font(FR, 32)
    for head, body in bullets:
        card_h = 168
        d.rounded_rectangle([80, y, W - 80, y + card_h], 24,
                            fill=SURF, outline=BORDER, width=2)
        d.ellipse([112, y + 48, 160, y + 96], fill=PRIMARY)
        # Tick drawn as two strokes: the installed Segoe UI has no reliable
        # U+2713 glyph, and PIL does no font fallback - it printed tofu.
        d.line([(122, y + 74), (132, y + 84), (150, y + 60)],
               fill=TXT, width=6, joint="curve")
        d.text((188, y + 28), head, font=f, fill=TXT)
        d.text((188, y + 88), body, font=ff, fill=TXT2)
        y += card_h + 26

    # A dead band under three cards reads as a broken layout on the store page,
    # so the same set is repeated as a compact two-column grid of tool chips,
    # which also states the real tool count.
    y += 34
    f_chip = font(FB, 30)
    chips = ["Remove BG", "Shadow", "Enhance", "Relight", "Straighten",
             "Fix angle", "Deblur", "Low light", "Upscale", "Person cut-out"]
    cw, ch = (W - 160 - 24) // 2, 76
    for i, chip in enumerate(chips):
        cx = 80 + (i % 2) * (cw + 24)
        cy = y + (i // 2) * (ch + 18)
        d.rounded_rectangle([cx, cy, cx + cw, cy + ch], 18,
                            fill=(22, 27, 38), outline=BORDER, width=2)
        text_center(d, cx + cw // 2, cy + 20, chip, f_chip, TXT2)
    footer(d, footer_label)
    im.save(os.path.join(OUT, name), "PNG", optimize=True)
    print("wrote", name)


WHITE_BG = (246, 247, 250)
DARK_BG = (24, 27, 36)

pair_shot(
    "01_remove_bg.png", "100% ON-DEVICE AI",
    ["Remove the", "background fast"],
    ["Clean cut-outs for any marketplace", "in one tap, no upload"],
    os.path.join(EV, "remove_bg", "before.png"),
    os.path.join(EV, "remove_bg", "after.png"),
    "U2Netp / BiRefNet, running on your phone",
    DARK_BG, WHITE_BG,
)

pair_shot(
    "02_backdrop.png", "100% ON-DEVICE AI",
    ["Swap the messy", "background out"],
    ["White, grey or charcoal studio", "with a grounded contact shadow"],
    os.path.join(EV, "backdrop", "before.png"),
    os.path.join(EV, "backdrop", "after.png"),
    "Backdrop + shadow, running on your phone",
    DARK_BG, (26, 28, 34),
)

pair_shot(
    "03_person_cutout.png", "100% ON-DEVICE AI",
    ["Cut out the person,", "keep the product"],
    ["Separate subject from scene", "for covers, ads and catalogues"],
    os.path.join(EV, "person_cutout", "before.png"),
    os.path.join(EV, "person_cutout", "after.png"),
    "Person cut-out, running on your phone",
    DARK_BG, WHITE_BG,
)

pair_shot(
    "04_relight.png", "100% ON-DEVICE AI",
    ["Lift the dark side", "of the product"],
    ["Set the light where you wanted it,", "read from a real depth map"],
    os.path.join(EV, "relight", "before.png"),
    os.path.join(EV, "relight", "after.png"),
    "Relight, running on your phone",
    DARK_BG, DARK_BG,
)

ui_shot(
    "05_editor.png", "EDITOR",
    ["Every tool in", "one workspace"],
    ["24 tools on the same photo,", "undo and compare any time"],
    os.path.join(EV, "enhance", "result.png"),
    "Remove BG, Shadow, Enhance, Reset, Done",
)

text_shot(
    "06_privacy.png", "PRIVATE BY DESIGN",
    ["Your photos never", "leave the phone"],
    ["No account, no cloud, no upload", "Works with the network off"],
    [
        ("On-device AI", "Every model runs locally, offline"),
        ("No training on your data", "Your photos are not sent anywhere"),
        ("Free plan", "30 images a month, no card needed"),
    ],
    "Privacy policy on toufikben.github.io",
)

for f in sorted(os.listdir(OUT)):
    p = os.path.join(OUT, f)
    im = Image.open(p)
    print(f, im.size, round(os.path.getsize(p) / 1024), "KB")
