#!/usr/bin/env python3
"""Generate Gratia's 1024x1024 opaque app icon from the official logo."""

from __future__ import annotations

import sys
from pathlib import Path

try:
    from PIL import Image
except ImportError as error:
    print(
        "ERROR: Pillow is required to generate the app icon. "
        "Install it with: python -m pip install pillow",
        file=sys.stderr,
    )
    raise SystemExit(1) from error

REPOSITORY_ROOT = Path(__file__).resolve().parent.parent
LOGO_PATH = REPOSITORY_ROOT / "gratia-logo.png"
ICON_DIRECTORY = (
    REPOSITORY_ROOT
    / "Gratia"
    / "Resources"
    / "Assets.xcassets"
    / "AppIcon.appiconset"
)
ICON_PATH = ICON_DIRECTORY / "AppIcon.png"

EXPECTED_LOGO_SIZE = (2172, 724)
EMBLEM_CROP = (895, 134, 1278, 597)
CANVAS_SIZE = 1024
ARTWORK_FRACTION = 0.68
BACKGROUND_HEX = "#0E0D12"
GOLD_HEX = "#D4B26A"


def hex_to_rgb(value: str) -> tuple[int, int, int]:
    value = value.lstrip("#")
    return tuple(int(value[index : index + 2], 16) for index in (0, 2, 4))


def main() -> int:
    if not LOGO_PATH.is_file():
        print(
            f"ERROR: Missing official logo at {LOGO_PATH}. "
            "Upload gratia-logo.png (2172x724, transparent PNG) to the "
            "repository root and run this script again.",
            file=sys.stderr,
        )
        return 1

    with Image.open(LOGO_PATH) as opened:
        source = opened.convert("RGBA")

    if source.size != EXPECTED_LOGO_SIZE:
        print(
            f"ERROR: gratia-logo.png must be {EXPECTED_LOGO_SIZE[0]}x"
            f"{EXPECTED_LOGO_SIZE[1]}, but it is {source.size[0]}x{source.size[1]}.",
            file=sys.stderr,
        )
        return 1

    emblem = source.crop(EMBLEM_CROP)
    alpha = emblem.getchannel("A")

    longest_side = round(CANVAS_SIZE * ARTWORK_FRACTION)
    scale = longest_side / max(emblem.size)
    target_size = (
        round(emblem.width * scale),
        round(emblem.height * scale),
    )
    resized_alpha = alpha.resize(target_size, Image.Resampling.LANCZOS)

    background = hex_to_rgb(BACKGROUND_HEX)
    gold = hex_to_rgb(GOLD_HEX)

    canvas = Image.new("RGB", (CANVAS_SIZE, CANVAS_SIZE), background)
    offset = (
        (CANVAS_SIZE - target_size[0]) // 2,
        (CANVAS_SIZE - target_size[1]) // 2,
    )
    canvas.paste(Image.new("RGB", target_size, gold), offset, resized_alpha)

    if canvas.mode != "RGB":
        print("ERROR: App icon must not contain an alpha channel.", file=sys.stderr)
        return 1

    ICON_DIRECTORY.mkdir(parents=True, exist_ok=True)
    canvas.save(ICON_PATH, format="PNG", optimize=True)

    with Image.open(ICON_PATH) as written:
        if written.size != (CANVAS_SIZE, CANVAS_SIZE) or written.mode != "RGB":
            print(
                "ERROR: Generated icon failed validation "
                f"(size={written.size}, mode={written.mode}).",
                file=sys.stderr,
            )
            return 1

    print(f"Generated {ICON_PATH.relative_to(REPOSITORY_ROOT)}")
    print(f"  Canvas: {CANVAS_SIZE}x{CANVAS_SIZE}, mode={canvas.mode} (no alpha)")
    print(
        f"  Emblem crop: {EMBLEM_CROP} ({emblem.width}x{emblem.height}); "
        f"placed at {target_size[0]}x{target_size[1]} "
        f"({longest_side / CANVAS_SIZE:.1%} of canvas) at offset {offset}"
    )
    print(f"  Colors: artwork {GOLD_HEX}, background {BACKGROUND_HEX}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
