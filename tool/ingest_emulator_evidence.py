"""Turn an emulator-verify artifact into staged evidence pairs.

`emulator_check.sh` leaves one directory per feature holding the exact bytes the
app read and wrote (copied out of its own cache), plus screenshots of the picker
and the result screen. This script finds the input/output pair in each of those
directories, measures it, and writes a self-describing folder under
`docs/evidence/_incoming/`.

It deliberately does **not** decide where a pair finally lives. A capture from
an emulator is not the same claim as a capture from the physical device, and
several folders here are already backed by a phone run; promotion into a
numbered folder is a judgement call that stays with a human. What this script
removes is the mechanical part: naming, measurement, and the provenance record.

Usage:
    python tool/ingest_emulator_evidence.py --artifact ci-out

Requires Pillow (already a test-time dependency of the evidence tooling).
"""

from __future__ import annotations

import argparse
import hashlib
import json
import re
import shutil
from pathlib import Path

HERE = Path(__file__).resolve().parent
REPO = HERE.parent
DEFAULT_ARTIFACT = REPO / "ci-out"
DEST = REPO / "docs" / "evidence" / "_incoming"

#: tag -> (tool as shown to a user, model that did the work, what a correct pair
#: has to show). The tag is the one `emulator_check.sh` writes; keep the two in
#: sync. The model column names the artifact, not the file, because a promo
#: frame has to name the model, and the file name is an implementation detail.
FEATURES: dict[str, tuple[str, str, str]] = {
    "remove_bg": ("Remove BG", "MODNet", "the subject kept, the background gone"),
    "enhance": ("Enhance", "NAFNet", "detail restored without a halo"),
    "portrait_blur": ("Portrait blur", "Depth-Anything-V2 small",
                       "the background blurred, the product sharp"),
    "auto_frame": ("Auto frame", "UniSal", "the crop lands on the subject"),
    "shadow": ("Shadow", "Depth-Anything-V2 small",
               "a grounded contact shadow under the product"),
    "relight": ("Relight", "Depth-Anything-V2 small + BiRefNet",
                "the dark side lifted, the structure kept"),
    "white_balance": ("White balance", "none (grey-world estimate)",
                      "the colour cast removed, no model run"),
    "brighten_face": ("Brighten face", "YuNet", "the face lifted, nothing else"),
    "straighten": ("Straighten", "M-LSD tiny", "the horizon becomes level"),
    "fix_angle": ("Fix angle", "M-LSD tiny", "the keystone squared up"),
    "deblur": ("Deblur", "NAFNet", "shake removed, detail kept"),
    "low_light": ("Low light", "CPGA-Net", "the dark lifted, noise not amplified"),
    "upscale_true": ("Upscale true", "EDSR x4", "4x with real detail"),
    "upscale_crisp": ("Upscale crisp", "Real-ESRGAN x4v3",
                      "4x sharper than interpolation"),
    "read_label": ("Read label", "PP-OCRv5 det + rec",
                   "the recognised text matches the print"),
    "erase_text": ("Erase text", "PP-OCRv5 det + MI-GAN",
                   "the letters gone, the packaging intact"),
    "searchable": ("Searchable image", "PP-OCRv5 det + rec + MI-GAN",
                   "the text kept as searchable data and painted out"),
    "person_cutout": ("Person cut-out", "MediaPipe Selfie Multiclass 256",
                      "a clean person matte"),
    "face_light": ("Face light", "MediaPipe Selfie Multiclass 256",
                   "the face lit, the body kept"),
    "quality": ("Quality", "NIMA aesthetic + technical", "two scores, not one"),
    "tap_to_select": ("Tap to select", "MediaPipe Interactive Segmenter (Magic Touch)",
                      "only the touched object kept"),
    "backdrop": ("Replace background", "MODNet + software composite",
                 "the product on the chosen backdrop with a contact shadow"),
    "publish": ("Prepare for sale", "none (software flatten/pad/resize)",
                "a marketplace-ready file that passes the same check"),
    "extend": ("Extend canvas", "MI-GAN + software padding",
               "the canvas grown with generated margins"),
}

#: Suffixes the app appends, so the input copy can be told from the results even
#: when a name has no separator to split on.
SUFFIXES = (
    "_migan", "_modnet", "_cutout", "_portrait", "_portrait_light", "_framed",
    "_depth", "_shadow", "_relight", "_balanced", "_faces", "_straight",
    "_squared", "_upscale", "_deblur", "_lowlight", "_quality", "_searchable",
    "_text", "_publish", "_extend", "_backdrop", "_tapcut", "_tapmask",
)


def sha256(path: Path) -> str:
    h = hashlib.sha256()
    h.update(path.read_bytes())
    return h.hexdigest()


def split_pair(tag_dir: Path) -> tuple[Path | None, Path | None, str]:
    """The input copy, the result, and the suffix that produced it.

    The app writes the result next to the input copy it made, named
    `<input stem><suffix>_<micros>.<ext>`. So the input is the file whose stem
    prefixes another file's name, and the result is the longest of those.
    """
    files = [p for p in sorted(tag_dir.iterdir()) if p.is_file()]
    if not files:
        return None, None, ""

    # A text result (read_label writes `<stem>_text_<micros>.txt`): the pixels
    # are unchanged, so the input copy is both before and after, and the caller
    # records the recognised text from the txt file itself.
    texts = [p for p in files if p.suffix.lower() == ".txt"]
    images = [p for p in files if p.suffix.lower() in (".png", ".jpg", ".jpeg", ".webp")]
    if texts and len(images) == 1 and not any(
        o.name.startswith(images[0].stem) and o != images[0] for o in images
    ):
        return images[0], texts[0], "_text"

    best: tuple[Path, Path, str] | None = None
    for src in files:
        for out in files:
            if out == src or not out.name.startswith(src.stem):
                continue
            suffix = out.stem[len(src.stem):]
            suffix = re.sub(r"_\d{6,}$", "", suffix)
            candidate = (src, out, suffix)
            if best is None or out.name > best[1].name:
                best = candidate
    if best is None:
        # A single file: the result overwrote or nothing was written.
        return files[0], None, ""
    return best


def measure(before: Path, after: Path) -> dict:
    from PIL import Image, ImageChops

    b = Image.open(before).convert("RGB")
    a = Image.open(after)
    out: dict = {
        "before_size": list(b.size),
        "after_size": list(a.size),
    }
    if a.size != b.size:
        out["scale"] = round(a.size[0] / max(1, b.size[0]), 3)

    if a.mode == "RGBA":
        alpha = a.getchannel("A")
        hist = alpha.histogram()
        total = alpha.width * alpha.height
        out["alpha"] = {
            "min": min(i for i, c in enumerate(hist) if c),
            "max": max(i for i, c in enumerate(hist) if c),
            "transparent_share": round(sum(hist[:20]) / max(1, total), 4),
            "opaque_share": round(hist[255] / max(1, total), 4),
        }

    a_rgb = a.convert("RGB")
    if a_rgb.size == b.size:
        diff = ImageChops.difference(b, a_rgb).convert("L")
        hist = diff.histogram()
        total = diff.width * diff.height
        mean = sum(i * c for i, c in enumerate(hist)) / max(1, total)
        changed = sum(c for i, c in enumerate(hist) if i > 8) / max(1, total)
        out["mean_abs_diff"] = round(mean, 2)
        out["changed_share"] = round(changed, 4)
    else:
        out["mean_abs_diff"] = None
        out["note"] = "sizes differ; rescale before comparing"
    return out


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--artifact", default=str(DEFAULT_ARTIFACT))
    ap.add_argument("--dest", default=str(DEST))
    ap.add_argument("--source", default="emulator (x86_64), app built by emulator-verify.yml",
                    help="provenance string recorded in every meta.json")
    args = ap.parse_args()

    artifact = Path(args.artifact)
    dest = Path(args.dest)
    if not artifact.is_dir():
        print(f"no such artifact dir: {artifact}")
        return 2

    written = 0
    for tag, (tool, model, claim) in FEATURES.items():
        tag_dir = artifact / tag
        if not tag_dir.is_dir():
            print(f"skip {tag}: no capture dir")
            continue
        before, after, suffix = split_pair(tag_dir)
        if before is None:
            print(f"skip {tag}: empty capture dir")
            continue
        record: dict = {
            "feature": tool,
            "tool": tool,
            "model": model,
            "what_a_correct_pair_shows": claim,
            "source": args.source,
            "output_suffix": suffix or None,
            "artifacts": {
                "before": f"{before.name} ({before.stat().st_size} B, sha256 {sha256(before)[:16]})",
            },
        }
        if after is None:
            record["verdict"] = "no output file written"
            record["artifacts"]["after"] = None
        target = dest / tag
        target.mkdir(parents=True, exist_ok=True)
        if after is None:
            pass
        elif after.suffix.lower() == ".txt":
            # Text-only result: pixels unchanged by construction.
            record["artifacts"]["after"] = record["artifacts"]["before"]
            record["recognised_text"] = after.read_text(encoding="utf-8", errors="replace")
            record["measured"] = measure(before, before)
            shutil.copy2(before, target / "before.png")
            shutil.copy2(before, target / "after.png")
            shutil.copy2(after, target / after.name)
        else:
            record["artifacts"]["after"] = (
                f"{after.name} ({after.stat().st_size} B, sha256 {sha256(after)[:16]})"
            )
            try:
                record["measured"] = measure(before, after)
            except Exception as exc:  # Pillow missing or unreadable bytes
                record["measured"] = {"error": str(exc)}
            shutil.copy2(before, target / "before.png")
            shutil.copy2(after, target / f"after{after.suffix}")

        for shot in ("picker", "result"):
            s = artifact / f"{tag}-{shot}.png"
            if s.exists():
                record.setdefault("screenshots", {})[shot] = s.name
                shutil.copy2(s, dest / tag / f"{shot}.png")

        (dest / tag / "meta.json").write_text(
            json.dumps(record, indent=2, ensure_ascii=False) + "\n",
            encoding="utf-8",
        )
        written += 1
        print(f"staged {tag}: {tool} / {model} suffix={suffix!r}")

    print(f"\n{written} pair(s) staged under {dest}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
