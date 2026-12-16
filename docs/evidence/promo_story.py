"""Build short promo story videos from evidence pairs.

Each story is a sequence of the standard wipe clips (see build_ad_video.py)
bookended by title cards, so a whole workflow reads as one narrative instead
of 24 disconnected before/afters:

  seller    snapshot -> cut-out -> shadow -> backdrop -> store-ready file
  text      read the label -> erase it -> keep it searchable
  people    cut the person -> light the face -> lift the face
  repair    unblur -> low light -> enhance -> upscale
  geometry  straighten -> fix the angle -> auto-frame

Usage:
    python docs/evidence/promo_story.py --root <pairs dir> --out <dir>

Requires ffmpeg on PATH and Pillow. Title cards are rendered with PIL so the
text shaping is deterministic across platforms.
"""

from __future__ import annotations

import argparse
import importlib.util
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("build_ad_video", HERE / "build_ad_video.py")
bav = importlib.util.module_from_spec(spec)
spec.loader.exec_module(bav)

W, H = bav.W, bav.H
BG = (16, 16, 20)

STORIES = {
    "seller": (
        "From snapshot to store-ready",
        ["remove_bg", "shadow", "backdrop", "publish"],
    ),
    "text": (
        "Read it. Erase it. Keep it searchable",
        ["read_label", "erase_text", "searchable"],
    ),
    "people": (
        "Portraits, on-device",
        ["person_cutout", "face_light", "brighten_face"],
    ),
    "repair": (
        "Damaged photos, repaired",
        ["deblur", "low_light", "enhance", "upscale_crisp"],
    ),
    "geometry": (
        "Crooked in. Straight out",
        ["straighten", "fix_angle", "auto_frame"],
    ),
}


def title_card(text: str, sub: str, out: Path) -> Path:
    from PIL import Image, ImageDraw, ImageFont

    img = Image.new("RGB", (W, H), BG)
    d = ImageDraw.Draw(img)
    font = None
    for cand in bav.FONT_CANDIDATES:
        if Path(cand).exists():
            font = ImageFont.truetype(cand, 92)
            sub_font = ImageFont.truetype(cand, 44)
            break
    if font is None:
        font = ImageFont.load_default()
        sub_font = font

    def centred(y, s, fnt, fill):
        box = d.textbbox((0, 0), s, font=fnt)
        w = box[2] - box[0]
        d.text(((W - w) // 2, y), s, font=fnt, fill=fill)

    centred(H // 2 - 130, text, font, (240, 240, 245))
    if sub:
        centred(H // 2 + 20, sub, sub_font, (150, 155, 170))
    img.save(out)
    return out


def card_clip(card_png: Path, seconds: float, out: Path) -> Path:
    subprocess.run(
        ["ffmpeg", "-y", "-v", "error", "-loop", "1", "-t", f"{seconds:.3f}",
         "-i", str(card_png), "-c:v", "libx264", "-pix_fmt", "yuv420p",
         "-r", "30", str(out)],
        check=True,
    )
    return out


def concat(clips: list[Path], out: Path, work: Path) -> None:
    listing = work / f"list_{out.stem}.txt"
    listing.write_text("".join(f"file '{c.as_posix()}'\n" for c in clips), encoding="utf-8")
    res = subprocess.run(
        ["ffmpeg", "-y", "-loglevel", "error", "-f", "concat", "-safe", "0",
         "-i", str(listing), "-c", "copy", str(out)],
        capture_output=True, text=True,
    )
    if res.returncode != 0:
        raise RuntimeError(res.stderr[-1500:])


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--root", required=True, help="pairs dir (e.g. docs/evidence/_incoming)")
    ap.add_argument("--out", required=True, help="output dir for story mp4s")
    ap.add_argument("--only", default="", help="comma-separated story names")
    args = ap.parse_args()

    if shutil.which("ffmpeg") is None:
        print("ffmpeg not on PATH", file=sys.stderr)
        return 2

    root = Path(args.root)
    out_dir = Path(args.out)
    out_dir.mkdir(parents=True, exist_ok=True)
    work = Path(tempfile.mkdtemp(prefix="promo_story_"))
    print(f"workdir {work}")

    wanted = [s for s in STORIES if not args.only or s in args.only.split(",")]
    # Render every needed wipe clip once.
    needed = sorted({tag for name in wanted for tag in STORIES[name][1]})
    clips: dict[str, Path] = {}
    for tag in needed:
        folder = root / tag
        clip = bav.build_pair(folder, work)
        if clip:
            clips[tag] = clip
        else:
            print(f"  !! {tag}: no clip (skipped in stories)")

    for name in wanted:
        title, tags = STORIES[name]
        seq: list[Path] = []
        seq.append(card_clip(title_card(title, "ProductChat Studio — on-device AI", work / f"{name}_t0.png"),
                             1.6, work / f"{name}_t0.mp4"))
        for tag in tags:
            if tag in clips:
                seq.append(clips[tag])
        seq.append(card_clip(title_card("Photos never leave your phone", "No account · No upload · No server", work / f"{name}_t1.png"),
                             1.6, work / f"{name}_t1.mp4"))
        out = out_dir / f"story_{name}.mp4"
        concat(seq, out, work)
        print(f"wrote {out}")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
