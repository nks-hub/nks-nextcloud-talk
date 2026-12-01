"""Renders the OwnTalk SVG for every launcher, the splash screen and the store icon.

The mark is two speech bubbles on the ink tile the Own apps share. Nothing
here reuses Nextcloud's own mark; the app talks to Nextcloud servers but is not
published by them.

    python -m pip install Pillow resvg-py
    python tools/generate_app_icon.py        (from apps/mobile)
"""

from __future__ import annotations

import copy
import io
import json
from pathlib import Path
import xml.etree.ElementTree as ET

from PIL import Image, ImageChops
from resvg_py import svg_to_bytes

ROOT = Path(__file__).resolve().parent.parent
BRAND = ROOT / "assets" / "brand"
RES = ROOT / "android" / "app" / "src" / "main" / "res"
SVG = "http://www.w3.org/2000/svg"
ET.register_namespace("", SVG)

SIZE = 1024
LANCZOS = Image.Resampling.LANCZOS
DENSITIES = {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}

# Android shows the middle 72 of the 108 dp adaptive layer and may mask it to a
# circle. At 76 % the mark stays inside the 66 dp every mask keeps.
ADAPTIVE_SCALE = 0.76

# Android 12 crops the splash icon to a circle two thirds of its canvas wide.
SPLASH_SCALE = 0.62

# macOS and Windows apply no mask of their own, so the tile carries the margin.
DESKTOP_TILE = 880

# A larger mark keeps the two bubbles apart at 16–24 px.
SMALL_MARK = "translate(64 64) scale(1.06) translate(-63 -65)"


def raster(svg: ET.Element) -> Image.Image:
    png = svg_to_bytes(svg_string=ET.tostring(svg, encoding="unicode"), width=SIZE)
    with Image.open(io.BytesIO(png)) as image:
        return image.convert("RGBA")


def save(art: Image.Image, path: Path, size: int, *, opaque: bool = False) -> None:
    icon = art.resize((size, size), LANCZOS)
    path.parent.mkdir(parents=True, exist_ok=True)
    (icon.convert("RGB") if opaque else icon).save(path, optimize=True)


def scaled(art: Image.Image, scale: float) -> Image.Image:
    """Shrinks the artwork around the centre of a transparent canvas."""
    edge = round(SIZE * scale)
    canvas = Image.new("RGBA", (SIZE, SIZE))
    offset = (SIZE - edge) // 2
    canvas.alpha_composite(art.resize((edge, edge), LANCZOS), (offset, offset))
    return canvas


def apple_catalog(
    directory: Path, art: Image.Image, small: Image.Image, *, opaque: bool
) -> None:
    catalogue = json.loads((directory / "Contents.json").read_text(encoding="utf-8"))
    for entry in catalogue["images"]:
        if "filename" not in entry:
            continue
        points = float(entry["size"].split("x")[0])
        size = round(points * float(entry["scale"].rstrip("x")))
        save(small if size <= 24 else art, directory / entry["filename"], size, opaque=opaque)


def silhouette(svg: ET.Element) -> Image.Image:
    """One-tint mark for Android themed icons, the gap and the dots cut out."""

    def alpha(*ids: str) -> Image.Image:
        part = copy.deepcopy(svg)
        part.remove(part.find(f"{{{SVG}}}rect"))
        mark = part.find(f"{{{SVG}}}g")
        for path in list(mark):
            if path.attrib["id"] not in ids:
                mark.remove(path)
        return raster(part).getchannel("A")

    shape = ImageChops.lighter(
        ImageChops.subtract(alpha("reply"), alpha("gap")),
        ImageChops.subtract(alpha("depth", "bubble"), alpha("typing")),
    )
    mono = Image.new("RGBA", (SIZE, SIZE), (255, 255, 255, 0))
    mono.putalpha(shape)
    return mono


def main() -> None:
    svg = ET.parse(BRAND / "owntalk.svg").getroot()
    tile = svg.find(f"{{{SVG}}}rect")
    mark = svg.find(f"{{{SVG}}}g")
    ink = tile.attrib["fill"]
    regular = mark.attrib["transform"]

    mono = silhouette(svg)
    rounded = raster(svg)
    mark.set("transform", SMALL_MARK)
    rounded_small = raster(svg)
    tile.set("rx", "0")
    square_small = raster(svg)
    mark.set("transform", regular)
    square = raster(svg)
    svg.remove(tile)
    foreground = raster(svg)

    save(square, BRAND / "app-icon.png", SIZE, opaque=True)
    save(square, BRAND / "play-store-icon.png", 512, opaque=True)
    save(foreground, BRAND / "app-icon-foreground.png", SIZE)

    save(scaled(foreground, SPLASH_SCALE), RES / "drawable-nodpi/splash_icon_foreground.png", SIZE)
    for density, px in DENSITIES.items():
        folder = RES / f"mipmap-{density}"
        layer = round(px * 108 / 48)
        save(rounded, folder / "ic_launcher.png", px)
        save(scaled(foreground, ADAPTIVE_SCALE), folder / "ic_launcher_foreground.png", layer)
        save(scaled(mono, ADAPTIVE_SCALE), folder / "ic_launcher_monochrome.png", layer)
    (RES / "values/ic_launcher_background.xml").write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n<resources>\n'
        f'    <color name="ic_launcher_background">{ink}</color>\n</resources>\n',
        encoding="utf-8",
        newline="\n",
    )
    layers = (
        '    <background android:drawable="@color/ic_launcher_background" />\n'
        '    <foreground android:drawable="@mipmap/ic_launcher_foreground" />\n'
    )
    themed = '    <monochrome android:drawable="@mipmap/ic_launcher_monochrome" />\n'
    for api, extra in (("v26", ""), ("v33", themed)):
        for name in ("ic_launcher", "ic_launcher_round"):
            path = RES / f"mipmap-anydpi-{api}/{name}.xml"
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(
                '<?xml version="1.0" encoding="utf-8"?>\n'
                '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
                f"{layers}{extra}</adaptive-icon>\n",
                encoding="utf-8",
                newline="\n",
            )

    # The App Store rejects an icon with an alpha channel.
    apple_catalog(
        ROOT / "ios/Runner/Assets.xcassets/AppIcon.appiconset",
        square, square_small, opaque=True,
    )
    desktop = Image.new("RGBA", (SIZE, SIZE))
    offset = (SIZE - DESKTOP_TILE) // 2
    desktop.alpha_composite(rounded.resize((DESKTOP_TILE, DESKTOP_TILE), LANCZOS), (offset, offset))
    apple_catalog(
        ROOT / "macos/Runner/Assets.xcassets/AppIcon.appiconset",
        desktop, rounded_small, opaque=False,
    )

    sizes = [(n, n) for n in (16, 20, 24, 32, 40, 48, 64, 128, 256)]
    tiny = [rounded_small.resize(size, LANCZOS) for size in sizes if size[0] <= 24]
    rounded.save(
        ROOT / "windows/runner/resources/app_icon.ico", sizes=sizes, append_images=tiny
    )


if __name__ == "__main__":
    main()
