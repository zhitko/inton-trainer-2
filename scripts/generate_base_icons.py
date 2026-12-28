#!/usr/bin/env python3
"""Generate per-base launcher, desktop, and Play icons.

Usage:
  python3 scripts/generate_base_icons.py en
  python3 scripts/generate_base_icons.py zh --from-existing
"""

from __future__ import annotations

import argparse
import shutil
import subprocess
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[1]
NAVY = (61, 93, 153, 255)
HICOLOR_SIZES = (16, 24, 32, 48, 64, 128, 256, 512)
MIPMAP_SIZES = {
    "mdpi": 48,
    "hdpi": 72,
    "xhdpi": 96,
    "xxhdpi": 144,
    "xxxhdpi": 192,
}
FOREGROUND_SIZES = {
    "mdpi": 108,
    "hdpi": 162,
    "xhdpi": 216,
    "xxhdpi": 324,
    "xxxhdpi": 432,
}
ICO_SIZES = (16, 24, 32, 48, 64, 128, 256)


def load_font(size: int) -> ImageFont.FreeTypeFont:
    for path in (
        "/usr/share/fonts/opentype/noto/NotoSerifCJK-Bold.ttc",
        "/usr/share/fonts/truetype/dejavu/DejaVuSerif-Bold.ttf",
    ):
        if Path(path).exists():
            return ImageFont.truetype(path, size, index=0)
    raise SystemExit("No bold serif font found for the language mark")


def mark_english(master: Image.Image) -> Image.Image:
    """Draw the en-US mark: "EN" stacked above "US" in the upper-left corner."""
    icon = master.convert("RGBA")
    draw = ImageDraw.Draw(icon)
    font = load_font(72)
    labels = ("EN", "US")
    boxes = [font.getbbox(label, anchor="ls") for label in labels]
    width = max(box[2] - box[0] for box in boxes)
    x, baseline = 52, 106
    for label, box in zip(labels, boxes):
        left = x + (width - (box[2] - box[0])) // 2
        draw.text((left - box[0], baseline), label, font=font, fill=NAVY, anchor="ls")
        baseline += 70
    return icon


def save_png(image: Image.Image, path: Path) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    image.save(path, format="PNG")


def resize(image: Image.Image, size: int) -> Image.Image:
    return image.resize((size, size), Image.Resampling.LANCZOS)


def write_hicolor(icon: Image.Image, dest: Path) -> None:
    for size in HICOLOR_SIZES:
        save_png(
            resize(icon, size),
            dest / "hicolor" / f"{size}x{size}" / "apps" / "by.intontrainer.IntonTrainer2.png",
        )


def rounded_icon(icon: Image.Image, size: int, radius_ratio: float = 0.18) -> Image.Image:
    scaled = resize(icon, size)
    mask = Image.new("L", (size, size), 0)
    draw = ImageDraw.Draw(mask)
    radius = max(1, int(round(size * radius_ratio)))
    draw.rounded_rectangle((0, 0, size - 1, size - 1), radius=radius, fill=255)
    out = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    out.paste(scaled, (0, 0), mask)
    return out


def write_android(icon: Image.Image, dest: Path) -> None:
    for density, size in MIPMAP_SIZES.items():
        scaled = resize(icon, size)
        save_png(scaled, dest / f"mipmap-{density}" / "ic_launcher.png")
        save_png(scaled, dest / f"mipmap-{density}" / "ic_launcher_round.png")
    for density, canvas in FOREGROUND_SIZES.items():
        content = int(round(canvas * 312 / 432))
        pad = (canvas - content) // 2
        fg = Image.new("RGBA", (canvas, canvas), (0, 0, 0, 0))
        rounded = rounded_icon(icon, content)
        fg.paste(rounded, (pad, pad), rounded)
        save_png(fg, dest / f"drawable-{density}" / "ic_launcher_foreground.png")


def write_ico(icon: Image.Image, path: Path) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    icon.save(path, format="ICO", sizes=[(s, s) for s in ICO_SIZES])


def write_icns(png_1024: Path, path: Path) -> None:
    # ImageMagick writes a PNG when it cannot emit a real ICNS container.
    if shutil.which("png2icns"):
        subprocess.check_call(["png2icns", str(path), str(png_1024)])
        return
    if path.exists():
        return


def generate(base: str, source_512: Path) -> None:
    base_dir = ROOT / "bases" / base
    icon_512 = Image.open(source_512).convert("RGBA")
    if icon_512.size != (512, 512):
        raise SystemExit(f"{source_512} must be 512x512")

    play_dir = base_dir / "packaging" / "google-play"
    save_png(icon_512, play_dir / f"icon-512-{base}.png")
    save_png(icon_512, play_dir / "icon-512.png")

    icons = base_dir / "icons"
    icon_1024 = resize(icon_512, 1024)
    save_png(icon_1024, icons / "intontrainer.png")
    write_hicolor(icon_512, icons)
    write_ico(icon_512, icons / "intontrainer.ico")
    write_icns(icons / "intontrainer.png", icons / "intontrainer.icns")
    write_android(icon_512, base_dir / "android" / "res")
    print(f"Wrote icons for base '{base}' under {base_dir}")


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("base", choices=("zh", "en"))
    parser.add_argument(
        "--from-existing",
        action="store_true",
        help="Use an existing 512 Play icon instead of drawing a language mark",
    )
    args = parser.parse_args()

    play_icon = ROOT / "bases" / args.base / "packaging" / "google-play" / f"icon-512-{args.base}.png"
    generic = ROOT / "packaging" / "google-play" / "icon-512.png"
    if args.base == "en" and not args.from_existing:
        if not generic.exists():
            raise SystemExit(f"Missing unmarked master icon: {generic}")
        marked = mark_english(Image.open(generic))
        tmp = ROOT / "bases" / "en" / "packaging" / "google-play" / "icon-512-en.png"
        save_png(marked, tmp)
        generate("en", tmp)
        return 0

    source = play_icon if play_icon.exists() else ROOT / "packaging" / "google-play" / f"icon-512-{args.base}.png"
    if not source.exists():
        raise SystemExit(f"Missing source icon for {args.base}: {source}")
    generate(args.base, source)
    return 0


if __name__ == "__main__":
    sys.exit(main())
