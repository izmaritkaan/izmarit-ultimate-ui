"""Palette audit for anti-slop UI (see ref/anti-slop.md). Read-only, stdlib + Pillow.

  python -I tools/palette_audit.py --hex 5E7256 EBDDC0 261F33
  python -I tools/palette_audit.py --img screenshot.png refs/some-folder

Reports hue families (>=4% of pixels, 30-degree bins), pure black/white,
raw neon (s>0.9 and v>0.9), banned slate, and a verdict. Exit code 1 on any FAIL.
"""
import argparse
import colorsys
import os
import re
import sys

SLATE = {"10131A", "11141B", "181D27", "0F172A", "1E293B"}
FAMILY_MIN = 0.04  # share of pixels for a hue bin to count as a family


def hsv(rgb):
    return colorsys.rgb_to_hsv(*(c / 255 for c in rgb))


def families(weighted):
    """weighted: list of (rgb, weight). Returns count of 30-degree hue bins above FAMILY_MIN of total weight."""
    total = sum(w for _, w in weighted) or 1
    bins = [0.0] * 12
    for rgb, w in weighted:
        h, s, v = hsv(rgb)
        if s >= 0.12 and v > 0.2:
            bins[int(h * 12) % 12] += w
    return sum(1 for b in bins if b / total >= FAMILY_MIN)


def parse_hex(value):
    if not re.fullmatch(r"#?[0-9A-Fa-f]{6}", value):
        raise argparse.ArgumentTypeError("expected six hex digits, got " + value)
    return tuple(bytes.fromhex(value.removeprefix("#")))


def luminance(rgb):
    def linear(channel):
        c = channel / 255
        return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
    return sum(linear(c) * w for c, w in zip(rgb, (0.2126, 0.7152, 0.0722)))


def report(name, weighted, swatches=False, hud=False):
    if not weighted:
        print(name, "FAIL no visible pixels")
        return True
    total = sum(w for _, w in weighted) or 1
    black = sum(w for rgb, w in weighted if rgb == (0, 0, 0)) / total
    white = sum(w for rgb, w in weighted if rgb == (255, 255, 255)) / total
    neon = sum(w for rgb, w in weighted if hsv(rgb)[1] > 0.9 and hsv(rgb)[2] > 0.9) / total
    slate = sorted({bytes(rgb).hex().upper() for rgb, _ in weighted} & SLATE)
    vivid = {int(h * 12) % 12 for h, s, v in (hsv(rgb) for rgb, _ in weighted) if s > 0.7 and v > 0.2}
    fam = families(weighted)
    fails, warns = [], []
    if swatches and len(vivid) > 2:
        fails.append(f"{len(vivid)} vivid hue families, maximum 2")
    if fam < 3:
        fails.append(f"only {fam} hue family(ies), target 3-6")
    if fam > 6:
        warns.append(f"{fam} hue families, target 3-6")
    if black > 0:
        fails.append(f"pure black {black:.1%}")
    if white > 0:
        (fails if swatches else warns).append(f"pure white {white:.1%}")
    if neon > (0 if swatches else 0.02):
        fails.append(f"raw neon {neon:.1%}")
    if slate:
        fails.append("banned slate " + ",".join(slate))
    if hud:
        # The game world contributes most pixels. Never grade HUD readability from hue count.
        warns = [m for m in warns + fails if "target 3-6" not in m]
        fails = []
    print(f"{name}: families={fam} black={black:.1%} white={white:.1%} neon={neon:.1%}")
    for m in fails:
        print("  FAIL", m)
    for m in warns:
        print("  WARN", m)
    return bool(fails)


def image_paths(items):
    for it in items:
        if os.path.isdir(it):
            for root, _, files in os.walk(it):
                for f in sorted(files):
                    if f.lower().endswith((".png", ".jpg", ".jpeg", ".webp")):
                        yield os.path.join(root, f)
        else:
            yield it


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--hud", action="store_true", help="treat whole-frame palette rules as observations, still enforce explicit text contrast")
    ap.add_argument("--hex", nargs="+", type=parse_hex, help="RRGGBB swatches")
    ap.add_argument("--img", nargs="+", help="image files or folders")
    ap.add_argument("--pair", nargs=2, type=parse_hex, action="append", metavar=("INK", "SURFACE"))
    a = ap.parse_args()
    if not (a.hex or a.img or a.pair):
        ap.error("give --hex, --pair or --img")
    bad = False
    if a.hex:
        bad |= report("hex", [(c, 1) for c in a.hex], swatches=True, hud=a.hud)
    for ink, surface in a.pair or []:
        low, high = sorted(map(luminance, (ink, surface)))
        ratio = (high + 0.05) / (low + 0.05)
        print("PASS" if ratio >= 4.5 else "FAIL", bytes(ink).hex(), bytes(surface).hex(),
              f"text contrast {ratio:.3f}:1 (target 4.5)")
        bad |= ratio < 4.5
    if a.img:
        from PIL import Image
        found = False
        for path in image_paths(a.img):
            found = True
            try:
                with Image.open(path) as image:
                    rgba = image.convert("RGBA")
                    rgba.thumbnail((640, 360), Image.Resampling.NEAREST)
                    weighted = [(color[:3], count * color[3] / 255)
                                for count, color in rgba.getcolors(640 * 360) if color[3]]
                bad |= report(os.path.basename(path), weighted, hud=a.hud)
            except (OSError, Image.DecompressionBombError) as error:
                print("FAIL", path, error)
                bad = True
        if not found:
            ap.error("no images found")
    sys.exit(1 if bad else 0)


if __name__ == "__main__":
    main()
