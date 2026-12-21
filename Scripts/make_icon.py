"""Generate the 1024x1024 app icon for the Teleprompter app.

Usage:
    python Scripts/make_icon.py

Requires Pillow. The output is written to
Teleprompter/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png
"""

from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter

SIZE = 2048  # draw at 2x, then downsample for smooth edges
FINAL = 1024
ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "Teleprompter" / "Assets.xcassets" / "AppIcon.appiconset" / "AppIcon-1024.png"


def lerp(a, b, t):
    return tuple(int(round(a[i] + (b[i] - a[i]) * t)) for i in range(3))


def rounded_mask(box, radius):
    mask = Image.new("L", (SIZE, SIZE), 0)
    ImageDraw.Draw(mask).rounded_rectangle(box, radius=radius, fill=255)
    return mask


def masked_layer(layer, mask):
    r, g, b, a = layer.split()
    return Image.merge("RGBA", (r, g, b, ImageChops.multiply(a, mask)))


def gradient_bar(width, height, left, right, radius):
    bar = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    pixels = bar.load()
    for x in range(width):
        color = lerp(left, right, x / max(1, width - 1))
        for y in range(height):
            pixels[x, y] = (*color, 255)
    mask = Image.new("L", (width, height), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, width - 1, height - 1], radius=radius, fill=255)
    bar.putalpha(mask)
    return bar


def main():
    # --- Background: deep navy vertical gradient -------------------------
    bg = Image.new("RGB", (SIZE, SIZE))
    pixels = bg.load()
    top = (8, 12, 30)
    bottom = (23, 38, 80)
    for y in range(SIZE):
        color = lerp(top, bottom, (y / (SIZE - 1)) ** 0.9)
        for x in range(SIZE):
            pixels[x, y] = color
    bg = bg.convert("RGBA")

    # Soft colored glows.
    glow = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.ellipse([-700, -900, 1050, 850], fill=(30, 205, 185, 95))
    gd.ellipse([900, 1000, 2700, 2700], fill=(76, 92, 255, 115))
    glow = glow.filter(ImageFilter.GaussianBlur(320))
    bg = Image.alpha_composite(bg, glow)

    # --- Teleprompter glass panel ---------------------------------------
    panel_box = [330, 300, 1718, 1460]
    panel_radius = 150
    panel_mask = rounded_mask(panel_box, panel_radius)

    panel = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    pd = ImageDraw.Draw(panel)
    pd.rounded_rectangle(panel_box, radius=panel_radius, fill=(255, 255, 255, 16))
    # Diagonal reflections on the glass.
    pd.polygon([(560, 300), (820, 300), (100, 1460), (-160, 1460)], fill=(255, 255, 255, 22))
    pd.polygon([(980, 300), (1080, 300), (360, 1460), (260, 1460)], fill=(255, 255, 255, 16))
    pd.rounded_rectangle(panel_box, radius=panel_radius, outline=(255, 255, 255, 80), width=8)
    bg = Image.alpha_composite(bg, masked_layer(panel, panel_mask))

    # Inner screen, slightly darker so the text lines read clearly.
    screen_box = [424, 394, 1624, 1366]
    screen = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    ImageDraw.Draw(screen).rounded_rectangle(screen_box, radius=86, fill=(6, 12, 30, 120))
    bg = Image.alpha_composite(bg, masked_layer(screen, rounded_mask(screen_box, 86)))

    draw = ImageDraw.Draw(bg, "RGBA")

    # --- Text lines ------------------------------------------------------
    center_x = SIZE // 2
    line_height = 70
    gap = 64
    widths = [850, 640, 790, 500, 720]
    alphas = [244, 232, 222, 208, 196]
    y = 462
    for width, alpha in zip(widths, alphas):
        x0 = center_x - width // 2
        draw.rounded_rectangle(
            [x0, y, x0 + width, y + line_height],
            radius=line_height // 2,
            fill=(255, 255, 255, alpha),
        )
        y += line_height + gap

    # Accent line (brand gradient).
    accent_width = 560
    accent = gradient_bar(accent_width, line_height, (70, 240, 212), (61, 139, 255), line_height // 2)
    bg.alpha_composite(accent, (center_x - accent_width // 2, y))

    # --- Play badge ------------------------------------------------------
    badge_radius = 148
    badge_center = (center_x, 1460)

    shadow = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    ImageDraw.Draw(shadow).ellipse(
        [
            badge_center[0] - badge_radius,
            badge_center[1] - badge_radius + 26,
            badge_center[0] + badge_radius,
            badge_center[1] + badge_radius + 26,
        ],
        fill=(0, 0, 0, 150),
    )
    shadow = shadow.filter(ImageFilter.GaussianBlur(42))
    bg = Image.alpha_composite(bg, shadow)

    draw = ImageDraw.Draw(bg, "RGBA")
    draw.ellipse(
        [
            badge_center[0] - badge_radius,
            badge_center[1] - badge_radius,
            badge_center[0] + badge_radius,
            badge_center[1] + badge_radius,
        ],
        fill=(250, 252, 255, 255),
    )
    triangle = [
        (badge_center[0] - 42, badge_center[1] - 72),
        (badge_center[0] - 42, badge_center[1] + 72),
        (badge_center[0] + 78, badge_center[1]),
    ]
    draw.polygon(triangle, fill=(12, 23, 48, 255))

    # --- Downsample & save ----------------------------------------------
    icon = bg.convert("RGB").resize((FINAL, FINAL), Image.Resampling.LANCZOS)
    OUT.parent.mkdir(parents=True, exist_ok=True)
    icon.save(OUT, "PNG", optimize=True)
    print(f"Wrote {OUT} ({icon.size[0]}x{icon.size[1]})")


if __name__ == "__main__":
    main()
