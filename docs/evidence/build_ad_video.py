"""Build an ad video from the device evidence pairs.

Each feature folder holds a `before.png` and an `after*.png` plus a `meta.json`
naming the tool and the model. This script turns those into one vertical
1080x1920 reel: a hold on the input, a wipe to the output, a hold on the result,
with the tool name and the model printed underneath.

Why a wipe and not a cross-fade: a cross-fade between a photo and its cut-out
looks like a dissolve, which reads as "faded" rather than "acted on". A wipe has
a moving edge, so the eye sees the same pixels change in place and attributes the
change to the app.

Usage:
    python docs/evidence/build_ad_video.py [--out reel.mp4] [--fps 30]

Requires ffmpeg on PATH. Writes nothing into the repo except the output file.
"""

from __future__ import annotations

import argparse
import json
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent

#: Vertical, because the reel goes to Reels / Shorts / TikTok.
W, H = 1080, 1920

#: Seconds. A hold of 1.3s is enough to read a photo; the wipe takes 0.55s, which
#: is fast enough to feel like a result and slow enough to follow.
HOLD_IN = 1.3
WIPE = 0.55
HOLD_OUT = 1.6

#: The card the photo sits on. Near-black, so the app UI reads as a dark reel,
#: but the transparent part of a cut-out is drawn *before* this padding in a
#: checkerboard, because a dark photo on a dark card makes a transparent area
#: look like a black area - the viewer cannot tell the background was removed.
BG = "0x101014"

#: Checkerboard cell size, in frame pixels.
CELL = 60

#: Text is drawn with ffmpeg's drawtext, which needs a font file. Windows ships
#: Arial; anything else falls back to ffmpeg's default.
FONT_CANDIDATES = [
    r"C:\Windows\Fonts\arialbd.ttf",
    r"C:\Windows\Fonts\arial.ttf",
    "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
]


def font_arg() -> str:
    for path in FONT_CANDIDATES:
        if Path(path).exists():
            # ffmpeg on Windows needs the colon escaped inside a filter graph.
            return path.replace(":", r"\:")
    return ""


def esc(text: str) -> str:
    """Escape a string for a drawtext value inside a filter graph.

    Commas and colons split filter arguments, and an apostrophe ends the quoted
    value; all three appear in a feature name sooner or later.
    """
    for ch in ("\\", ":", "'", ",", "%"):
        text = text.replace(ch, "\\" + ch)
    return text


def probe_size(path: Path) -> tuple[int, int]:
    out = subprocess.run(
        ["ffprobe", "-v", "error", "-select_streams", "v:0",
         "-show_entries", "stream=width,height", "-of", "csv=p=0", str(path)],
        capture_output=True, text=True, check=True,
    ).stdout.strip()
    w, h = out.split(",")[:2]
    return int(w), int(h)


#: Filename fragments that mark a capture as a recorded failure or a superseded
#: result. A promo reel must never show one, so they lose to anything else.
REJECT_MARKERS = ("BUGGY", "STALE")


def find_after(folder: Path) -> Path | None:
    """The result image, preferring a fixed one over a recorded failure.

    `03_auto_frame` keeps `after_BUGGY_auto_mode.png` and `02_portrait_blur`
    keeps `after_STALE_pre_fix_curve.png` on purpose, because both are the
    evidence for a defect. A promo reel must not use either, so a plain
    `after.png` always wins and a marked one is only used when it is the only
    thing present.
    """
    plain = folder / "after.png"
    if plain.exists():
        return plain
    # after.jpg too: publish writes JPEG (the marketplace-ready file).
    candidates = sorted(
        list(folder.glob("after*.png")) + list(folder.glob("after*.jpg"))
    )
    good = [
        p for p in candidates
        if not any(m in p.name.upper() for m in REJECT_MARKERS)
    ]
    if good:
        return good[0]
    return candidates[0] if candidates else None


def transparent_share(path: Path) -> float:
    """How much of [path] is actually transparent, 0..1.

    This decides the backdrop, and the decision has to be measured rather than
    assumed: a Remove BG result is mostly transparent and must show the
    checkerboard, while a portrait-blur result is fully opaque and looks better
    over a blurred enlargement of itself. Guessing wrong either hides the cut-out
    or paints a checkerboard behind a photo that has no transparency at all.
    """
    try:
        from PIL import Image

        im = Image.open(path)
        if im.mode != "RGBA":
            return 0.0
        alpha = im.getchannel("A")
        hist = alpha.histogram()
        clear = sum(hist[:20])
        return clear / max(1, alpha.width * alpha.height)
    except Exception:
        return 0.0


def checkerboard(work: Path) -> Path:
    """Render the transparency backdrop once, as a PNG.

    `geq` per pixel per frame is far too expensive at 1080x1920x30fps - it
    evaluates an expression for two million pixels sixty times a second and the
    build took over fifteen minutes. The pattern never changes, so it is drawn
    once with Pillow and looped as an image.
    """
    from PIL import Image, ImageDraw

    target = work / "checker.png"
    if target.exists():
        return target
    im = Image.new("RGB", (W, H), (30, 30, 35))
    d = ImageDraw.Draw(im)
    light, dark = (58, 58, 66), (38, 38, 44)
    for cy in range(0, H // CELL + 2):
        for cx in range(0, W // CELL + 2):
            on = (cx + cy) % 2 == 0
            d.rectangle(
                [cx * CELL, cy * CELL, (cx + 1) * CELL - 1, (cy + 1) * CELL - 1],
                fill=light if on else dark,
            )
    im.save(target)
    return target


def fit_filter(label: str, t_in: float, t_out: float, bg_index: int,
               backdrop: str) -> str:
    """Scale one image into the frame, alive for [t_in, t_out).

    Two backdrops, because two different results have two different jobs:

    * `checker` - a transparency grid. A Remove BG result is mostly transparent,
      and on a solid card a removed background and a black background look
      identical. The grid is the only backdrop that says "this is empty".
    * `blur` - a blurred, darkened enlargement of the same photo filling the
      9:16 frame behind the contained original. A 3:4 photo padded with flat
      colour wastes half the screen; a blurred copy fills it without inventing
      anything.

    Both are composited *before* the wipe, so what the wipe reveals is the final
    image and not an intermediate.
    """
    duration = t_out - t_in
    if backdrop == "checker":
        return (
            f"[{label}]scale={W}:{H}:force_original_aspect_ratio=decrease,"
            f"setsar=1,format=rgba[im{label}];"
            f"[{bg_index}:v][im{label}]overlay=(W-w)/2:(H-h)/2:format=auto,"
            f"format=rgba,"
            f"tpad=stop_mode=clone:stop_duration={duration:.3f},"
            f"trim=duration={duration:.3f},setpts=PTS-STARTPTS+{t_in}/TB"
            f"[{label}v]"
        )
    return (
        # Background: cover-scale, blur hard, darken, then desaturate slightly so
        # it never competes with the product.
        f"[{label}]scale={W}:-2,setsar=1[sc{label}];"
        f"[sc{label}]scale={W}:{H}:force_original_aspect_ratio=increase,"
        f"crop={W}:{H}[cov{label}];"
        f"[cov{label}]gblur=sigma=28,eq=brightness=-0.22:saturation=0.7,"
        f"format=rgba[bgc{label}];"
        # Foreground: the whole photo, contained, with a soft shadow edge.
        f"[{label}]scale={W}:{H}:force_original_aspect_ratio=decrease,"
        f"setsar=1,format=rgba[fg{label}];"
        f"[bgc{label}][fg{label}]overlay=(W-w)/2:(H-h)/2:format=auto,"
        f"format=rgba,"
        f"tpad=stop_mode=clone:stop_duration={duration:.3f},"
        f"trim=duration={duration:.3f},setpts=PTS-STARTPTS+{t_in}/TB"
        f"[{label}v]"
    )


def build_pair(folder: Path, work: Path) -> Path | None:
    meta = {}
    meta_path = folder / "meta.json"
    if meta_path.exists():
        meta = json.loads(meta_path.read_text(encoding="utf-8"))

    before = folder / "before.png"
    after = find_after(folder)
    if not before.exists() or after is None:
        print(f"  skip {folder.name}: needs before.png and an after*.png")
        return None

    tool = meta.get("tool", folder.name)
    model = meta.get("model", "")
    verdict = meta.get("verdict", "")

    total = HOLD_IN + WIPE + HOLD_OUT
    f = font_arg()
    bg = checkerboard(work)

    # The backdrop is a measurement, not a guess. Only an image that really is
    # transparent gets the grid; a fully opaque result reads as "the whole frame
    # is the picture" and gets the blurred fill instead.
    after_clear = transparent_share(after)
    before_clear = transparent_share(before)
    rev_backdrop = "checker" if after_clear >= 0.05 else "blur"
    in_backdrop = "checker" if before_clear >= 0.05 else "blur"
    print(
        f"  {folder.name}: transparent after={after_clear:.1%} "
        f"before={before_clear:.1%} -> {in_backdrop} / {rev_backdrop}"
    )

    draw = []
    if f:
        # Tool name, bottom third, big enough to read on a phone.
        draw.append(
            f"drawtext=fontfile='{f}':text='{esc(tool)}'"
            f":fontcolor=white:fontsize=68:x=(w-text_w)/2:y=h-330"
        )
        if model:
            draw.append(
                f"drawtext=fontfile='{f}':text='{esc(model)}'"
                f":fontcolor=0x9aa0a6:fontsize=42:x=(w-text_w)/2:y=h-240"
            )
        # A short verdict, only when it is short enough to read.
        if verdict and len(verdict) <= 46:
            draw.append(
                f"drawtext=fontfile='{f}':text='{esc(verdict)}'"
                f":fontcolor=0x4ade80:fontsize=38:x=(w-text_w)/2:y=h-170"
            )

    # The wipe is `xfade` with a `wipeleft` transition, not `maskedmerge`.
    #
    # `maskedmerge` was the first attempt because it blends two full-opacity
    # frames by a mask, which is exactly the right *idea*. It operates in YUV and
    # collapses the result to one plane here: measured on the finished frame, a
    # red band of (196,92,60) came back as (118,118,118) - a fully greyscale
    # video. `xfade` is built for this, handles the format conversion itself, and
    # `wipeleft` gives the moving edge without any manual mask arithmetic.
    #
    # Timing: the input holds for HOLD_IN, the wipe runs for WIPE (during which
    # xfade blends both), and the result holds for HOLD_OUT.
    graph = ";".join(
        [
            fit_filter("0", 0.0, HOLD_IN + WIPE, 2, in_backdrop),
            fit_filter("1", 0.0, HOLD_OUT + WIPE, 2, rev_backdrop),
            f"[0v][1v]xfade=transition=wipeleft:duration={WIPE:.3f}"
            f":offset={HOLD_IN:.3f}[base]",
            f"[base]{','.join(draw) if draw else 'null'}[out]",
        ]
    )

    out = work / f"{folder.name}.mp4"
    cmd = [
        "ffmpeg", "-y", "-loglevel", "error",
        "-loop", "1", "-t", f"{total:.3f}", "-i", str(before),
        "-loop", "1", "-t", f"{total:.3f}", "-i", str(after),
        "-loop", "1", "-t", f"{total:.3f}", "-i", str(bg),
        "-filter_complex", graph,
        "-map", "[out]",
        "-t", f"{total:.3f}",
        "-r", "30", "-c:v", "libx264", "-pix_fmt", "yuv420p",
        "-preset", "medium", "-crf", "20",
        str(out),
    ]
    res = subprocess.run(cmd, capture_output=True, text=True)
    if res.returncode != 0:
        print(f"  ffmpeg failed for {folder.name}:\n{res.stderr[-1500:]}")
        return None
    print(f"  built {out.name}  ({tool} / {model})  {total:.2f}s")
    return out


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", default=str(HERE / "reel.mp4"))
    ap.add_argument("--only", default="", help="build only this folder name")
    ap.add_argument("--root", default=str(HERE),
                    help="folder whose subfolders are the pairs "
                         "(default: these numbered folders; use _incoming for the full sweep)")
    args = ap.parse_args()

    if shutil.which("ffmpeg") is None:
        print("ffmpeg not on PATH", file=sys.stderr)
        return 2

    root = Path(args.root)
    folders = sorted(p for p in root.iterdir() if p.is_dir())
    if args.only:
        folders = [p for p in folders if p.name == args.only]

    work = Path(tempfile.mkdtemp(prefix="evidence_clips_"))
    clips = []
    print(f"building {len(folders)} clip(s) at {W}x{H}")
    for folder in folders:
        clip = build_pair(folder, work)
        if clip:
            clips.append(clip)

    if not clips:
        print("nothing to stitch")
        return 1

    # Concatenate. Stream copy is safe here because every clip came from the same
    # encoder settings; anything else and the join would drift.
    listing = work / "list.txt"
    listing.write_text(
        "".join(f"file '{c.as_posix()}'\n" for c in clips), encoding="utf-8"
    )
    res = subprocess.run(
        ["ffmpeg", "-y", "-loglevel", "error", "-f", "concat", "-safe", "0",
         "-i", str(listing), "-c", "copy", args.out],
        capture_output=True, text=True,
    )
    if res.returncode != 0:
        print(res.stderr[-1500:], file=sys.stderr)
        return 1

    total = subprocess.run(
        ["ffprobe", "-v", "error", "-show_entries", "format=duration",
         "-of", "csv=p=0", args.out],
        capture_output=True, text=True,
    ).stdout.strip()
    print(f"\nwrote {args.out}  ({float(total):.1f}s, {len(clips)} clips)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
