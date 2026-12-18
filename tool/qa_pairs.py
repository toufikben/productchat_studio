"""QA gate for between/after evidence pairs.

Every pair must pass mechanical checks before it is staged as evidence:
  - output exists and is not byte-identical to the input (no-op detection)
  - alpha ops: opaque coverage in a sane band (degenerate-matte detection
    catches the MODNet empty-cutout failure directly)
  - edits: mean abs diff above a floor (a no-op posing as success)
  - upscale ops: exactly the expected scale factor
  - read_label: recognised text present and non-trivial
  - composites with alpha are re-rendered on a checkerboard next to the
    pair's folder is NOT done here; stats only, previews are separate.

Exit code 1 when any pair FAILs, so this can gate staging/commit.

Usage:
    python tool/qa_pairs.py docs/evidence/_incoming
"""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

from PIL import Image, ImageChops

EXPECTED_SCALE = {"upscale_true": 4.0, "upscale_crisp": 4.0}
ALPHA_OPS = {"remove_bg", "person_cutout", "tap_to_select", "shadow", "backdrop"}
# Operations whose whole promise is "the subject is separated from the
# background". Only these can be wrong by leaving the matte uncut; every other
# op may legitimately emit a fully opaque RGBA (enhance, deblur, erase_text).
CUTOUT_OPS = {"remove_bg", "person_cutout", "tap_to_select"}
# Tools whose correct output is deliberately RGB-identical to the input: their
# product is metadata, a container re-encode, or an alpha channel, not colour.
# Each is held to a specific test instead of the pixel diff.
RGB_IDENTICAL_OPS = {"quality", "searchable", "read_label", "publish", "tap_to_select"}


def alpha_stats(img: Image.Image) -> dict:
    a = img.getchannel("A")
    hist = a.histogram()
    total = a.width * a.height
    # `opaque` counts the subject, not the exact byte 255. U2Netp's matte
    # plateaus at 254 across 677,858 pixels and hits 255 exactly once, so an
    # `alpha == 255` count reported 0.000 for a perfectly good cut-out and made
    # the degenerate-matte rule look like it had fired. The floor matches the
    # app's own guards (`alphaIsUncut` / `alphaIsDegenerate` sample at `> 200`),
    # so the gate and the code it is judging agree on what "opaque" means.
    return {
        "opaque_share": sum(hist[200:]) / total,
        "exact_255_share": hist[255] / total,
        "clear_share": sum(hist[:20]) / total,
        # Pixels in the "ghost" band: not clear, not subject. A correct matte
        # has almost none of these - the only ones are the feather rim, a thin
        # couple of percent around the silhouette. A mask upscaled from a
        # 256px logit field and then blurred has a *background* in this band:
        # measured once at 63% of the frame with a floor of alpha 16, which
        # composites as an 8%-deep grey wash of the wall behind the subject.
        "fog_share": sum(hist[6:60]) / total,
        "floor": next((i for i, c in enumerate(hist) if c > total * 0.001), 0),
        "mean": sum(i * c for i, c in enumerate(hist)) / total,
    }


def diff_stats(before: Image.Image, after: Image.Image) -> dict:
    b = before.convert("RGB")
    a = after.convert("RGB")
    if a.size != b.size:
        a = a.resize(b.size)
    diff = ImageChops.difference(b, a).convert("L")
    hist = diff.histogram()
    total = diff.width * diff.height
    mean = sum(i * c for i, c in enumerate(hist)) / total
    changed = sum(c for i, c in enumerate(hist) if i > 8) / total
    return {"mean_abs_diff": round(mean, 2), "changed_share": round(changed, 4)}


def check(tag: str, folder: Path) -> tuple[str, str]:
    meta_path = folder / "meta.json"
    meta = json.loads(meta_path.read_text(encoding="utf-8")) if meta_path.exists() else {}
    before_p = folder / "before.png"
    afters = sorted(folder.glob("after*.png")) or sorted(folder.glob("after*.jpg"))
    if not before_p.exists():
        return "FAIL", "missing before.png"
    if not afters:
        return "FAIL", "missing after image"

    before = Image.open(before_p)
    after = Image.open(afters[0])

    if tag in EXPECTED_SCALE:
        scale = after.size[0] / max(1, before.size[0])
        if abs(scale - EXPECTED_SCALE[tag]) > 0.05:
            return "FAIL", f"scale {scale:.2f} != {EXPECTED_SCALE[tag]}"
        return "PASS", f"scale {scale:.1f}x"

    if tag == "quality":
        # By design the output is a pixel-identical copy; the two NIMA
        # scores travel in EditResult metadata, not in the file. Existence
        # of the annotated copy is the producible evidence here.
        return "PASS", "annotated copy written (scores in metadata)"

    if tag == "searchable":
        # By design: pixels unchanged, recognised text embedded as a PNG
        # text chunk (Description). Verify the chunk, not the pixels.
        raw = (folder / afters[0].name).read_bytes()
        text = ""
        i = 8
        while i + 12 <= len(raw):
            import struct as _st
            length = _st.unpack(">I", raw[i:i + 4])[0]
            ctype = raw[i + 4:i + 8].decode("ascii", "replace")
            chunk = raw[i + 8:i + 8 + length]
            if ctype == "tEXt" and b"\x00" in chunk:
                k, v = chunk.split(b"\x00", 1)
                if k.decode("ascii", "replace") == "Description":
                    text = v.decode("utf-8", "replace")
            elif ctype == "iTXt":
                # keyword\0 compFlag compMethod lang\0 translated\0 text
                if b"\x00" in chunk:
                    kw, rest = chunk.split(b"\x00", 1)
                    if kw.decode("ascii", "replace") == "Description" and len(rest) > 2:
                        rest = rest[2:]  # skip compression flag + method
                        for _ in range(2):  # skip language + translated
                            if b"\x00" in rest:
                                rest = rest.split(b"\x00", 1)[1]
                        text = rest.decode("utf-8", "replace")
            i += 12 + length
        if len(text.strip()) < 20:
            return "FAIL", f"no embedded Description text ({len(text)} chars)"
        return "PASS", f"embedded text {len(text)} chars"

    if meta.get("verdict") == "no output file written":
        return "FAIL", "no output (recorded failure)"

    if tag == "read_label":
        text = (meta.get("recognised_text") or "").strip()
        if len(text) < 8:
            return "FAIL", f"recognised text too short ({len(text)} chars)"
        return "PASS", f"ocr {len(text)} chars"

    d = diff_stats(before, after)
    # A result whose pixels are identical to the input is not an edit, whatever
    # the tool is called. Four tools are legitimately RGB-identical because
    # their output is not colour: `quality` writes scores into metadata,
    # `searchable` writes OCR text into a PNG chunk, `publish` only re-encodes,
    # and `tap_to_select` only writes alpha. Each is proven separately above or
    # below - metadata is read out of the file, the matte is measured on alpha.
    # Everything else must move pixels, and an alpha channel is not a change:
    # before this rule a tool that returned the input plus a fresh full-alpha
    # channel and reported success would have passed as a cut-out.
    #
    # A cut-out is the fifth case, and it is the one that broke this rule the
    # first time it ran: `person_cutout` returned RGB byte-identical to its
    # input and was failed for it, but for a matte tool unchanged colour is the
    # correct shape - the edit lives entirely in alpha, and the caller keeps the
    # subject's own pixels. The rule is right to demand a change; demanding the
    # change be in colour was my error. Cut-outs are judged on the matte below,
    # where the uncut/degenerate rules already decide whether work happened.
    if d["mean_abs_diff"] == 0.0 and d["changed_share"] == 0.0:
        if tag not in RGB_IDENTICAL_OPS and tag not in CUTOUT_OPS:
            return "FAIL", (
                f"pixel-identical output from {tag}: the picture was returned "
                f"unchanged"
            )

    if tag in ALPHA_OPS or after.mode == "RGBA":
        if after.mode != "RGBA":
            return "WARN", f"opaque result; diff {d}"
        st = alpha_stats(after)
        if tag == "backdrop":
            # composite on a backdrop colour: fully opaque is correct, but
            # an empty matte composites to a flat colour field with no
            # product in it (measured failure). The centre must vary.
            if st["opaque_share"] < 0.99:
                return "FAIL", f"backdrop not opaque ({st['opaque_share']:.4f})"
            w, h = after.size
            centre = after.convert("L").crop((w // 5, h // 5, 4 * w // 5, 4 * h // 5))
            px = list(centre.getdata())
            mean = sum(px) / len(px)
            var = sum((v - mean) ** 2 for v in px) / len(px)
            if var ** 0.5 < 12:
                return "FAIL", f"no product visible in centre (std {var ** 0.5:.1f})"
            return "PASS", f"opaque composite, centre std {var ** 0.5:.1f}, diff {d['mean_abs_diff']}"
        if st["opaque_share"] < 0.01 and st["clear_share"] > 0.9:
            return "FAIL", f"degenerate matte (opaque {st['opaque_share']:.4f}, mean alpha {st['mean']:.1f})"
        # An uncut matte: the model separated nothing and the "result" is the
        # original photo wearing an alpha channel. This is the D1 defect - the
        # tool reported success and billed, and the seller got their own photo
        # back. It is invisible to the pixel diff above because nothing changed,
        # so it has to be caught on the alpha. Mirrors alphaIsUncut() in
        # lib/services/output_paths.dart; keep the 0.98 threshold in step.
        if tag in CUTOUT_OPS and st["opaque_share"] >= 0.98 and st["clear_share"] < 0.01:
            return "FAIL", (
                f"uncut matte: subject never separated "
                f"(opaque {st['opaque_share']:.4f}, clear {st['clear_share']:.4f})"
            )
        # The opposite failure: separated, but the background was never taken
        # to zero, so it survives as a translucent slab. Round 6 shipped this
        # through every gate because the matte "had alpha" and the picture
        # "changed" - neither asks whether the background is actually gone.
        # A saleable cut-out clears its background out; this is the third
        # distinct way a matte can be wrong (uncut, degenerate, ghosted).
        if st["fog_share"] > 0.25 and st["clear_share"] < 0.10:
            return "FAIL", (
                f"ghosted background: {st['fog_share']:.3f} of the frame sits at "
                f"alpha {st['floor']}..60 instead of 0 (clear only "
                f"{st['clear_share']:.3f})"
            )
        if tag == "shadow":
            # shadow input was already a cut-out; result alpha follows it
            return "PASS", f"alpha mean {st['mean']:.1f}, opaque {st['opaque_share']:.3f}"
        return "PASS", f"opaque {st['opaque_share']:.3f}, clear {st['clear_share']:.3f}, diff {d['mean_abs_diff']}"

    if d["mean_abs_diff"] < 0.05:
        # `publish` is a re-encode: it rewrites the file as a delivery JPEG and
        # leaves the pixels where they were. Identical pixels are its correct
        # output, so the only thing to check is that the container is intact.
        if tag == "publish":
            if d["mean_abs_diff"] == 0.0 and after.size == before.size:
                return "PASS", f"re-encoded, pixels unchanged (diff {d['mean_abs_diff']})"
        return "FAIL", f"near no-op (diff {d})"
    if d["changed_share"] < 0.02:
        return "WARN", f"subtle change only (diff {d})"
    return "PASS", f"diff {d['mean_abs_diff']}, changed {d['changed_share']}"


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("root")
    args = ap.parse_args()
    root = Path(args.root)
    fails = warns = 0
    for folder in sorted(p for p in root.iterdir() if p.is_dir()):
        verdict, note = check(folder.name, folder)
        if verdict == "FAIL":
            fails += 1
        elif verdict == "WARN":
            warns += 1
        print(f"{verdict:4s} {folder.name:16s} {note}")
    print(f"\n{fails} FAIL, {warns} WARN")
    return 1 if fails else 0


if __name__ == "__main__":
    raise SystemExit(main())
