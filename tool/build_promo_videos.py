"""Build story-style promo videos for ProductChat Studio, one style per topic.

The evidence pairs in `docs/evidence/_incoming` (one folder per tool, with
`before.png`, `after*` and `meta.json` naming tool + model) are the only
imagery these videos use: every frame a viewer sees is the app's real input
or real output, never a mockup. Styles:

1. `split-compare`    before over after, divider in the middle - the
                      inspection cut. Three tools, unhurried.
2. `speedrun`          fast before/after cuts across eight tools - the
                      "it does all of that?" cut for short-form feeds.
3. `grid-montage`      a 3x3 wall of results building cell by cell - the
                      catalogue cut ("24 tools, one app").
4. `privacy-story`     the onboarding screenshots in order, ending on the
                      privacy promise - the differentiator cut.
5. `listing-journey`   ONE photo through the seller's whole job: shoot,
                      cut out, backdrop, marketplace-ready file.
6. `wipe-reel`         delegated to build_ad_video.py (the numbered pairs).

Usage:
    python tool/build_promo_videos.py [--out DIR] [--only split-compare,...]

Requires ffmpeg on PATH and Pillow. Writes MP4s into --out (default:
Desktop/nabd-release/promo107c) and prints a probe line per video.
"""

from __future__ import annotations

import argparse
import json
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
REPO = HERE.parent
EVIDENCE = REPO / "docs" / "evidence"
INCOMING = EVIDENCE / "_incoming"
ONBOARDING = EVIDENCE / "00_onboarding"

W, H = 1080, 1920
FPS = 30
FONT = r"C:\Windows\Fonts\arialbd.ttf"
FONT_FALLBACK = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"


def font() -> str:
    for c in (FONT, FONT_FALLBACK):
        if Path(c).exists():
            return c
    return ""


def run(cmd: list[str]) -> bool:
    res = subprocess.run(cmd, capture_output=True, text=True)
    if res.returncode != 0:
        print("ffmpeg failed:", " ".join(cmd[:6]), "\n", res.stderr[-1200:])
        return False
    return True


def pair(tag: str) -> tuple[Path, Path, dict]:
    folder = INCOMING / tag
    meta = json.loads((folder / "meta.json").read_text(encoding="utf-8"))
    after = folder / "after.png"
    if not after.exists():
        after = next(p for p in sorted(folder.glob("after*")) if p.suffix.lower() in (".png", ".jpg"))
    return folder / "before.png", after, meta


def contain_filter(label: str, extra: str = "") -> str:
    return (f"scale={W}:{H}:force_original_aspect_ratio=decrease,"
            f"pad={W}:{H}:(ow-iw)/2:(oh-ih)/2:color=0x101014,setsar=1{extra}")


def drawtext(text: str, y: int, size: int = 54, color: str = "white",
             alpha_expr: str = "") -> str:
    f = font()
    if not f:
        return ""
    esc = text.replace("'", "").replace(":", "\\:")
    a = f":alpha='{alpha_expr}'" if alpha_expr else ""
    return (f",drawtext=fontfile='{f}':text='{esc}':x=(w-text_w)/2:y={y}:"
            f"fontsize={size}:fontcolor={color}{a}")


def clip_from_image(img: Path, seconds: float, filt: str, out: Path) -> bool:
    return run(["ffmpeg", "-y", "-loglevel", "error", "-loop", "1", "-i", str(img),
                "-vf", filt, "-t", f"{seconds:.2f}", "-r", str(FPS),
                "-c:v", "libx264", "-pix_fmt", "yuv420p", str(out)])


def concat(clips: list[Path], out: Path) -> bool:
    listing = out.with_suffix(".txt")
    listing.write_text("".join(f"file '{c.as_posix()}'\n" for c in clips), encoding="utf-8")
    ok = run(["ffmpeg", "-y", "-loglevel", "error", "-f", "concat", "-safe", "0",
              "-i", str(listing), "-c", "copy", str(out)])
    listing.unlink(missing_ok=True)
    return ok


def fade(filt: str, seconds: float) -> str:
    return filt + f",fade=t=in:st=0:d=0.35,fade=t=out:st={max(0.0, seconds - 0.35):.2f}:d=0.35"


def style_split_compare(work: Path, out: Path) -> bool:
    tags = ["remove_bg", "erase_text", "backdrop"]
    clips = []
    for tag in tags:
        before, after, meta = pair(tag)
        tmp = work / f"split_{tag}.mp4"
        filt = (f"[0:v]scale=1080:880:force_original_aspect_ratio=increase,"
                f"crop=1080:880,setsar=1[top];"
                f"[1:v]scale=1080:880:force_original_aspect_ratio=increase,"
                f"crop=1080:880,setsar=1[bot];"
                f"[top][bot]vstack=inputs=2,drawbox=x=0:y=876:w=iw:h=8:color=white:t=fill,"
                f"fade=t=in:st=0:d=0.3,fade=t=out:st=3.4:d=0.3,format=yuv420p[v]")
        filt += drawtext(meta["tool"], 1820, 56)
        if not run(["ffmpeg", "-y", "-loglevel", "error", "-loop", "1", "-i", str(before),
                    "-loop", "1", "-i", str(after), "-filter_complex", filt,
                    "-map", "[v]", "-t", "3.75", "-r", str(FPS),
                    "-c:v", "libx264", "-pix_fmt", "yuv420p", str(tmp)]):
            return False
        clips.append(tmp)
    return concat(clips, out)


def style_speedrun(work: Path, out: Path) -> bool:
    tags = ["remove_bg", "portrait_blur", "erase_text", "upscale_true",
            "tap_to_select", "low_light", "straighten", "extend"]
    clips = []
    for tag in tags:
        before, after, meta = pair(tag)
        cap = f"{meta['tool']} — {meta['model']}"
        cb = work / f"sr_{tag}_b.mp4"
        ca = work / f"sr_{tag}_a.mp4"
        if not clip_from_image(before, 0.45, contain_filter("b"), cb):
            return False
        if not clip_from_image(after, 0.7, contain_filter("a") + drawtext(cap, 1760, 44), ca):
            return False
        cc = work / f"sr_{tag}.mp4"
        if not concat([cb, ca], cc):
            return False
        clips.append(cc)
    return concat(clips, out)


def style_grid(work: Path, out: Path) -> bool:
    from PIL import Image, ImageDraw, ImageFont

    tags = ["remove_bg", "enhance", "portrait_blur", "shadow", "relight",
            "erase_text", "person_cutout", "upscale_crisp", "backdrop"]
    cell = 340
    gap = 12
    title_h = 300
    canvas_w = cell * 3 + gap * 4
    canvas_h = title_h + cell * 3 + gap * 4
    frames = []
    try:
        title_font = ImageFont.truetype(font(), 84)
        sub_font = ImageFont.truetype(font(), 44)
    except Exception:
        title_font = sub_font = ImageFont.load_default()

    def cell_img(tag: str) -> Image.Image:
        _, after, _ = pair(tag)
        im = Image.open(after).convert("RGB")
        im.thumbnail((cell, cell), Image.LANCZOS)
        tile = Image.new("RGB", (cell, cell), (16, 16, 20))
        tile.paste(im, ((cell - im.width) // 2, (cell - im.height) // 2))
        return tile

    tiles = [cell_img(t) for t in tags]
    for n in range(1, len(tiles) + 1):
        canvas = Image.new("RGB", (canvas_w, canvas_h), (16, 16, 20))
        d = ImageDraw.Draw(canvas)
        d.text((canvas_w // 2, 90), "24 tools. One phone.", fill="white",
               font=title_font, anchor="mm")
        d.text((canvas_w // 2, 190), "No uploads. No account.", fill=(170, 180, 200),
               font=sub_font, anchor="mm")
        for i, tile in enumerate(tiles[:n]):
            r, c = divmod(i, 3)
            canvas.paste(tile, (gap + c * (cell + gap), title_h + gap + r * (cell + gap)))
        p = work / f"grid_{n:02d}.png"
        canvas.save(p)
        frames.append(p)

    # Each reveal holds 0.55s; the completed wall holds 2s.
    clips = []
    for i, fr in enumerate(frames):
        secs = 2.0 if i == len(frames) - 1 else 0.55
        c = work / f"grid_{i:02d}.mp4"
        filt = f"scale={W}:{H}:force_original_aspect_ratio=decrease,pad={W}:{H}:(ow-iw)/2:(oh-ih)/2:color=0x101014,setsar=1"
        if not clip_from_image(fr, secs, filt, c):
            return False
        clips.append(c)
    return concat(clips, out)


def style_privacy(work: Path, out: Path) -> bool:
    shots = [ONBOARDING / n for n in
             ("en_1_what.png", "en_2_how.png", "en_3_offline.png", "en_5_privacy.png")]
    clips = []
    for i, shot in enumerate(shots):
        if not shot.exists():
            print(f"missing onboarding shot {shot}")
            return False
        c = work / f"priv_{i}.mp4"
        if not clip_from_image(shot, 2.2, fade(contain_filter("p"), 2.2), c):
            return False
        clips.append(c)
    # End card from the app icon + the promise, drawn by Pillow (text layout
    # ffmpeg drawtext cannot do across two lines as reliably).
    from PIL import Image, ImageDraw, ImageFont
    card = Image.new("RGB", (W, H), (16, 16, 20))
    icon = Image.open(REPO / "assets" / "icons" / "app_icon.png").convert("RGBA")
    icon.thumbnail((420, 420), Image.LANCZOS)
    card.paste(icon, ((W - icon.width) // 2, 420), icon)
    d = ImageDraw.Draw(card)
    try:
        big = ImageFont.truetype(font(), 76)
        small = ImageFont.truetype(font(), 48)
    except Exception:
        big = small = ImageFont.load_default()
    d.text((W // 2, 1020), "Your photos never leave\nthis phone.", fill="white", font=big, anchor="mm", align="center")
    d.text((W // 2, 1240), "No account. No upload. On-device AI.", fill=(170, 180, 200), font=small, anchor="mm")
    card_path = work / "priv_end.png"
    card.save(card_path)
    end = work / "priv_end.mp4"
    if not clip_from_image(card_path, 2.6, fade(contain_filter("e"), 2.6), end):
        return False
    clips.append(end)
    return concat(clips, out)


def style_journey(work: Path, out: Path) -> bool:
    steps = [
        ("01_remove_bg", "behind", "1 · Shoot anything"),
        ("01_remove_bg", "after", "2 · Cut the product out"),
        ("backdrop", "after", "3 · Place it on charcoal"),
        ("publish", "after", "4 · Ready for the marketplace"),
    ]
    clips = []
    for i, (tag, which, caption) in enumerate(steps):
        before, after, _ = pair(tag)
        src = before if which == "before" else after
        c = work / f"journey_{i}.mp4"
        filt = fade(contain_filter("j"), 1.7) + drawtext(caption, 1740, 52)
        if not clip_from_image(src, 1.7, filt, c):
            return False
        clips.append(c)
    return concat(clips, out)


STYLES = {
    "split-compare": style_split_compare,
    "speedrun": style_speedrun,
    "grid-montage": style_grid,
    "privacy-story": style_privacy,
    "listing-journey": style_journey,
}


def probe(path: Path) -> str:
    if not path.exists():
        return "MISSING"
    res = subprocess.run(
        ["ffprobe", "-v", "error", "-show_entries", "format=duration",
         "-of", "csv=p=0", str(path)], capture_output=True, text=True)
    dur = res.stdout.strip()
    return f"{path.stat().st_size/1024:.0f} KB, {float(dur):.1f}s" if dur else "unprobeable"


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", default=str(Path.home() / "Desktop" / "nabd-release" / "promo107c"))
    ap.add_argument("--only", default="", help="comma-separated style names")
    args = ap.parse_args()

    if subprocess.run(["ffmpeg", "-version"], capture_output=True).returncode != 0:
        print("ffmpeg not on PATH", file=sys.stderr)
        return 2

    out_dir = Path(args.out)
    out_dir.mkdir(parents=True, exist_ok=True)
    work = out_dir / "_work"
    work.mkdir(exist_ok=True)

    names = [s for s in STYLES if not args.only or s in args.only.split(",")]
    failed = []
    for name in names:
        out = out_dir / f"promo-{name}.mp4"
        print(f"== {name} ==")
        if STYLES[name](work, out):
            print(f"  wrote {out.name}  ({probe(out)})")
        else:
            failed.append(name)
            print(f"  FAILED {name}")

    print(f"\ndone: {len(names) - len(failed)}/{len(names)} in {out_dir}"
          + (f"  failed: {failed}" if failed else ""))
    return 1 if failed else 0


if __name__ == "__main__":
    raise SystemExit(main())
