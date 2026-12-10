"""Animated promo videos from the evidence pairs.

Unlike build_ad_video.py (static holds + wipe), these are fully rendered
frame-by-frame: Ken Burns pushes, a travelling split divider, kinetic
captions, a drawn lock/shield, counting numbers and a typewriter OCR
effect. The photographs are still the real before/after bytes the app
produced; only the presentation moves.

Styles (one scenario per file):
  day_seller  fiction: a seller's morning, snapshot -> store-ready
  privacy     noir: the lock, the three no's, the privacy page
  ondevice    tech tally: 18 models, 0 servers (counters + ticker)
  duel        split-screen divider sweeping across two pairs
  text_tale   fiction: the label nobody could read (OCR typewriter)
  people      portrait story with a breathing light pulse

Usage:
    python docs/evidence/promo_anim.py --root <pairs dir> --out <dir>
"""

from __future__ import annotations

import argparse
import math
import subprocess
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont, ImageFilter

W, H, FPS = 1080, 1920, 30
FONT_BOLD = r"C:\Windows\Fonts\arialbd.ttf"
FONT_REG = r"C:\Windows\Fonts\arial.ttf"
DARK = (13, 14, 18)


def font(size: int, bold: bool = True) -> ImageFont.FreeTypeFont:
    for cand in ((FONT_BOLD,) if bold else (FONT_REG, FONT_BOLD)):
        if Path(cand).exists():
            return ImageFont.truetype(cand, size)
    return ImageFont.load_default()


def cover_crop(img: Image.Image, tw: int, th: int, cx: float = 0.5, cy: float = 0.5) -> Image.Image:
    """Crop img to the tw:th aspect around (cx, cy), then resize to (tw, th)."""
    iw, ih = img.size
    scale = max(tw / iw, th / ih)
    sw, sh = int(iw * scale), int(ih * scale)
    resized = img.resize((sw, sh), Image.BILINEAR)
    x = int(max(0, min(sw - tw, cx * sw - tw / 2)))
    y = int(max(0, min(sh - th, cy * sh - th / 2)))
    return resized.crop((x, y, x + tw, y + th))


def kenburns(img: Image.Image, t: float, dur: float, z0: float = 1.0, z1: float = 1.18,
             cx: float = 0.5, cy: float = 0.5) -> Image.Image:
    """Zooming crop whose window grows from z0..z1 of the frame over dur."""
    k = 0 if dur <= 0 else max(0.0, min(1.0, t / dur))
    ease = k * k * (3 - 2 * k)
    z = z0 + (z1 - z0) * ease
    cw, ch = int(W / z), int(H / z)
    iw, ih = img.size
    scale = max(cw / iw, ch / ih)
    sw, sh = int(iw * scale), int(ih * scale)
    resized = img.resize((sw, sh), Image.BILINEAR)
    x = int(max(0, min(sw - cw, cx * sw - cw / 2)))
    y = int(max(0, min(sh - ch, cy * sh - ch / 2)))
    crop = resized.crop((x, y, x + cw, y + ch))
    return crop.resize((W, H), Image.BILINEAR)


def fade_to(base: Image.Image, img: Image.Image, k: float) -> Image.Image:
    return Image.blend(base, img.convert("RGB"), max(0.0, min(1.0, k)))


def draw_centred(draw: ImageDraw.ImageDraw, y: int, text: str, fnt, fill) -> None:
    box = draw.textbbox((0, 0), text, font=fnt)
    w = box[2] - box[0]
    draw.text(((W - w) // 2, y), text, font=fnt, fill=fill)


def with_text(frame: Image.Image, y: int, text: str, size: int, alpha: float = 1.0,
              dy: float = 0.0, color=(245, 245, 250)) -> Image.Image:
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    fnt = font(size)
    box = d.textbbox((0, 0), text, font=fnt)
    w = box[2] - box[0]
    a = int(255 * max(0.0, min(1.0, alpha)))
    d.text(((W - w) // 2, int(y + dy)), text, font=fnt, fill=(*color, a),
           stroke_width=2, stroke_fill=(0, 0, 0, a))
    return Image.alpha_composite(frame.convert("RGBA"), layer).convert("RGB")


def wipe_frame(before: Image.Image, after: Image.Image, t: float, t0: float, dur: float) -> Image.Image:
    """Left = before, right = after, divider sweeping t0..t0+dur (smoothstep)."""
    k = max(0.0, min(1.0, (t - t0) / dur)) if dur > 0 else 1.0
    ease = k * k * (3 - 2 * k)
    x = int(W * ease)
    out = after.copy()
    if x > 0:
        out.paste(before.crop((0, 0, x, H)), (0, 0))
    d = ImageDraw.Draw(out)
    d.line([(x, 0), (x, H)], fill=(255, 255, 255), width=6)
    r = 34
    d.ellipse([x - r, H // 2 - r, x + r, H // 2 + r], fill=(30, 32, 40), outline=(255, 255, 255), width=5)
    d.polygon([(x - 14, H // 2 - 12), (x - 14, H // 2 + 12), (x - 26, H // 2)], fill=(255, 255, 255))
    d.polygon([(x + 14, H // 2 - 12), (x + 14, H // 2 + 12), (x + 26, H // 2)], fill=(255, 255, 255))
    return out


class Renderer:
    def __init__(self, out: Path):
        self.out = out
        self.proc = subprocess.Popen(
            ["ffmpeg", "-y", "-v", "error", "-f", "rawvideo", "-pix_fmt", "rgb24",
             "-s", f"{W}x{H}", "-r", str(FPS), "-i", "-",
             "-c:v", "libx264", "-pix_fmt", "yuv420p", "-preset", "medium",
             "-crf", "20", str(out)],
            stdin=subprocess.PIPE,
        )

    def frame(self, img: Image.Image) -> None:
        self.proc.stdin.write(img.convert("RGB").tobytes())

    def seq(self, fn, seconds: float) -> None:
        n = int(seconds * FPS)
        for i in range(n):
            self.frame(fn(i / FPS))

    def close(self) -> None:
        self.proc.stdin.close()
        self.proc.wait()
        if self.proc.returncode != 0:
            raise RuntimeError(f"ffmpeg failed for {self.out}")


def load_pair(root: Path, tag: str) -> tuple[Image.Image, Image.Image]:
    folder = root / tag
    before = Image.open(folder / "before.png").convert("RGB")
    cands = sorted(list(folder.glob("after*.png")) + list(folder.glob("after*.jpg")))
    after = Image.open(cands[0]).convert("RGBA")
    return before, after


def flatten(img: Image.Image, bg=(238, 238, 240)) -> Image.Image:
    if img.mode != "RGBA":
        return img.convert("RGB")
    canvas = Image.new("RGB", img.size, bg)
    canvas.paste(img, (0, 0), img)
    return canvas


# ---------------------------------------------------------------- scenes

def scene_day_seller(r: Renderer, root: Path) -> None:
    b1, a1 = load_pair(root, "remove_bg")
    b2, a2 = load_pair(root, "backdrop")
    b3, a3 = load_pair(root, "publish")
    acts = [(b1, flatten(a1)), (b2, a2.convert("RGB")), (b3, a3.convert("RGB"))]
    caps = ["One snapshot.", "Cut out.", "On a backdrop.", "Store-ready."]
    total = 11.0
    per = total / len(acts)

    def fn(t: float) -> Image.Image:
        idx = min(len(acts) - 1, int(t / per))
        lt = t - idx * per
        before, after = acts[idx]
        frame = kenburns(before, lt, per, 1.0, 1.12) if lt < 1.1 else \
            wipe_frame(kenburns(before, lt, per, 1.0, 1.12),
                       kenburns(after, lt, per, 1.0, 1.12), lt, 1.1, 0.7)
        hold = max(0.0, min(1.0, (lt - 1.9) / 0.5))
        frame = with_text(frame, H - 330, caps[idx], 92, hold, dy=(1 - hold) * 40)
        return frame

    r.seq(fn, total)


def scene_privacy(r: Renderer, root: Path) -> None:
    shots = [root.parent / "00_onboarding" / n for n in
             ("en_1_what.png", "en_3_offline.png", "en_5_privacy.png")]
    shots = [p for p in shots if p.exists()]
    lines = ["No account.", "No upload.", "No server."]
    total = 10.0

    def bg_frame(t: float) -> Image.Image:
        img = Image.new("RGB", (W, H), DARK)
        d = ImageDraw.Draw(img)
        # breathing rings around the lock, centres mid-frame
        cx, cy = W // 2, H // 2 - 260
        for k in range(3):
            phase = ((t * 0.5 + k / 3.0) % 1.0)
            rad = int(120 + phase * 260)
            alpha_ring = int(90 * (1 - phase))
            d.ellipse([cx - rad, cy - rad, cx + rad, cy + rad],
                      outline=(70, 90, 130), width=4)
        # lock body + shackle (drawn, animated slight bob)
        bob = int(math.sin(t * 2.2) * 8)
        x0, y0 = cx - 105, cy - 30 + bob
        d.rounded_rectangle([x0, y0, x0 + 210, y0 + 170], radius=26,
                            fill=(240, 244, 250))
        d.arc([cx - 70, cy - 150 + bob, cx + 80, cy + 10 + bob], start=180, end=0,
              fill=(240, 244, 250), width=26)
        d.ellipse([cx - 17, y0 + 55, cx + 17, y0 + 89], fill=(20, 24, 34))
        d.rectangle([cx - 8, y0 + 80, cx + 8, y0 + 118], fill=(20, 24, 34))
        return img

    def fn(t: float) -> Image.Image:
        frame = bg_frame(t)
        for i, line in enumerate(lines):
            y = H // 2 + 60 + i * 130
            a = max(0.0, min(1.0, (t - 0.7 - i * 0.9) / 0.6))
            if a > 0:
                frame = with_text(frame, y, line, 96, a, dy=(1 - a) * 30)
        tail = max(0.0, min(1.0, (t - 5.2) / 0.8))
        if shots and tail > 0:
            shot = cover_crop(Image.open(shots[-1]).convert("RGB"), int(W * 0.82), int(H * 0.42))
            card = Image.new("RGB", (W, H), (0, 0, 0))
            card.paste(shot, (int(W * 0.09), H - int(H * 0.42) - 190))
            frame = fade_to(frame, card, tail)
            frame = with_text(frame, H - 150, "Your photos never left this phone.", 54, tail)
        return frame

    r.seq(fn, total)


def scene_ondevice(r: Renderer, root: Path) -> None:
    tags = ["remove_bg", "deblur", "erase_text", "upscale_crisp", "person_cutout", "low_light"]
    imgs = []
    for tag in tags:
        try:
            b, a = load_pair(root, tag)
            imgs.append(flatten(a))
        except Exception:
            pass
    models = ["MODNet", "NAFNet", "Depth-Anything", "PP-OCRv5", "MI-GAN",
              "EDSR", "Real-ESRGAN", "YuNet", "CPGA-Net", "M-LSD",
              "NIMA", "UniSal", "Magic Touch", "Selfie Multiclass"]
    total = 10.0

    def fn(t: float) -> Image.Image:
        idx = int(t / (total / max(1, len(imgs)))) % max(1, len(imgs))
        frame = kenburns(imgs[idx], 0, 1, 1.06, 1.06) if imgs else Image.new("RGB", (W, H), DARK)
        layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        d = ImageDraw.Draw(layer)
        d.rectangle([0, 0, W, 240], fill=(10, 10, 14, 190))
        d.rectangle([0, H - 240, W, H], fill=(10, 10, 14, 190))
        frame = Image.alpha_composite(frame.convert("RGBA"), layer).convert("RGB")
        n18 = min(18, int(t / total * 19))
        frame = with_text(frame, 70, f"{n18} AI models", 110, 1.0)
        frame = with_text(frame, H - 210, "0 servers. 0 uploads.", 64, 1.0)
        # ticker along the bottom band
        ticker = "  ·  ".join(models) + "  ·  "
        fnt = font(40, bold=False)
        tw = d.textbbox((0, 0), ticker, font=fnt)[2]
        x = W - int((t * 180) % max(1, tw))
        lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        dd = ImageDraw.Draw(lay)
        for rep in range(3):
            dd.text((x + rep * tw, H - 120), ticker, font=fnt, fill=(190, 198, 214, 255))
        return Image.alpha_composite(frame.convert("RGBA"), lay).convert("RGB")

    r.seq(fn, total)


def scene_duel(r: Renderer, root: Path) -> None:
    b1, a1 = load_pair(root, "remove_bg")
    b2, a2 = load_pair(root, "erase_text")
    total = 8.0

    def fn(t: float) -> Image.Image:
        half = t / total
        if half < 0.5:  # bottle duel, divider sweeps right then back
            k = half * 2
            sweep = k if k < 0.5 else 1 - (k - 0.5) * 2
            frame = wipe_frame(cover_crop(b1, W, H), cover_crop(flatten(a1), W, H),
                               sweep * 1.15, 0.15, 0.7)
        else:
            k = (half - 0.5) * 2
            sweep = k if k < 0.5 else 1 - (k - 0.5) * 2
            frame = wipe_frame(cover_crop(b2, W, H), cover_crop(a2.convert("RGB"), W, H),
                               sweep * 1.15, 0.15, 0.7)
        frame = with_text(frame, 90, "Same pixels. One tap apart.", 58, 1.0)
        return frame

    r.seq(fn, total)


def scene_text_tale(r: Renderer, root: Path) -> None:
    before, after_read = load_pair(root, "read_label")
    _, after_erase = load_pair(root, "erase_text")
    text_lines = "AROMA\nCOFFEE 250g\nBEST BEFORE 12/2027\nLOT 4471-B"
    total = 10.0
    flat = [line for line in text_lines.split("\n")]

    def fn(t: float) -> Image.Image:
        if t < 4.4:
            frame = kenburns(before, t, 4.4, 1.0, 1.25, cy=0.38)
            frame = with_text(frame, 120, "The label nobody could read…", 64, 1.0)
            # typewriter OCR lines over the lower third
            typed = ""
            budget = int(max(0.0, t - 0.8) * 14)
            for line in flat:
                if budget <= 0:
                    break
                typed += line[:budget] + "\n"
                budget -= len(line) + 1
            if typed:
                frame = with_text(frame, H - 560, typed.rstrip(), 56, 1.0, color=(255, 214, 120))
            return frame
        if t < 7.2:
            return wipe_frame(cover_crop(before, W, H), cover_crop(after_erase.convert("RGB"), W, H), t, 4.4, 0.8)
        frame = cover_crop(after_erase.convert("RGB"), W, H)
        return with_text(frame, H - 300, "…and it stays searchable.", 66, 1.0)

    r.seq(fn, total)


def scene_people(r: Renderer, root: Path) -> None:
    b1, a1 = load_pair(root, "person_cutout")
    b2, a2 = load_pair(root, "face_light")
    total = 9.0

    def fn(t: float) -> Image.Image:
        if t < 4.2:
            frame = wipe_frame(kenburns(b1, t, 4.2, 1.0, 1.14),
                               kenburns(flatten(a1, bg=(238, 238, 240)), t, 4.2, 1.0, 1.14), t, 1.2, 0.8)
            return with_text(frame, 100, "Only the person stays.", 70, 1.0)
        lt = t - 4.2
        frame = kenburns(b2, lt, total - 4.2, 1.12, 1.0)
        # breathing glow where the face is (upper-centre of the portrait)
        glow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        gd = ImageDraw.Draw(glow)
        pulse = 0.5 + 0.5 * math.sin(lt * 2.6)
        cx, cy = W // 2, int(H * 0.34)
        for rr, aa in ((330, 26), (250, 40), (170, 60)):
            gd.ellipse([cx - rr, cy - rr, cx + rr, cy + rr],
                       fill=(255, 236, 190, int(aa * pulse)))
        glow = glow.filter(ImageFilter.GaussianBlur(60))
        out = Image.alpha_composite(frame.convert("RGBA"), glow).convert("RGB")
        out = fade_to(out, kenburns(a2.convert("RGB"), lt, total - 4.2, 1.12, 1.0),
                      max(0.0, min(1.0, lt / 1.2)) * 0.85)
        return with_text(out, H - 260, "…then the light comes back.", 62, 1.0)

    r.seq(fn, total)


SCENES = {
    "day_seller": scene_day_seller,
    "privacy": scene_privacy,
    "ondevice": scene_ondevice,
    "duel": scene_duel,
    "text_tale": scene_text_tale,
    "people": scene_people,
}


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--root", required=True)
    ap.add_argument("--out", required=True)
    ap.add_argument("--only", default="")
    args = ap.parse_args()

    if not Path(FONT_BOLD).exists():
        print("arialbd.ttf not found", file=sys.stderr)
        return 2
    root = Path(args.root)
    out_dir = Path(args.out)
    out_dir.mkdir(parents=True, exist_ok=True)
    wanted = [s for s in SCENES if not args.only or s in args.only.split(",")]
    for name in wanted:
        out = out_dir / f"anim_{name}.mp4"
        print(f"rendering {out} ...", flush=True)
        r = Renderer(out)
        try:
            SCENES[name](r, root)
        finally:
            r.close()
        print(f"  done {out.name} {out.stat().st_size} B", flush=True)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
