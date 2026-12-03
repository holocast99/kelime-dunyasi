from PIL import Image, ImageDraw, ImageFont
import os, math

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FONT_PATH = os.path.join(ROOT, 'assets', 'fonts', 'Baloo2-VariableFont_wght.ttf')
RES = os.path.join(ROOT, 'android', 'app', 'src', 'main', 'res')

NAVY_TOP = (44, 54, 86)
NAVY_BOTTOM = (24, 32, 54)
CORAL = (255, 122, 89)
CORAL_DARK = (201, 73, 51)
CORAL_TOP = (255, 160, 128)
MINT = (51, 201, 174)
WHITE = (255, 255, 255)


def rounded_icon(size, foreground=False):
    scale = 4
    S = size * scale
    img = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    if not foreground:
        for y in range(S):
            t = y / max(1, S - 1)
            color = tuple(int(NAVY_TOP[i] * (1 - t) + NAVY_BOTTOM[i] * t) for i in range(3))
            d.line([(0, y), (S, y)], fill=color + (255,))
    # central toy tile
    if foreground:
        tile = int(S * 0.55)
    else:
        tile = int(S * 0.64)
    left = (S - tile) // 2
    top = (S - tile) // 2
    radius = int(tile * 0.24)
    depth = int(tile * 0.065)
    # shadow/base
    d.rounded_rectangle(
        [left, top + depth, left + tile, top + tile + depth],
        radius=radius,
        fill=CORAL_DARK + (255,),
    )
    # face
    d.rounded_rectangle(
        [left, top, left + tile, top + tile],
        radius=radius,
        fill=CORAL + (255,),
    )
    # top gloss
    gloss_h = int(tile * 0.22)
    gloss = Image.new('RGBA', (tile, gloss_h), (0, 0, 0, 0))
    gd = ImageDraw.Draw(gloss)
    gd.rounded_rectangle(
        [int(tile * 0.05), 0, int(tile * 0.95), gloss_h * 2],
        radius=int(radius * 0.8),
        fill=(255, 255, 255, 46),
    )
    img.alpha_composite(gloss, (left, top + int(tile * 0.06)))
    # K
    font = ImageFont.truetype(FONT_PATH, int(tile * 0.70))
    try:
        font.set_variation_by_axes([800])
    except Exception:
        pass
    bbox = d.textbbox((0, 0), 'K', font=font)
    tw = bbox[2] - bbox[0]
    th = bbox[3] - bbox[1]
    tx = left + (tile - tw) / 2 - bbox[0]
    ty = top + (tile - th) / 2 - bbox[1] - int(tile * 0.035)
    d.text((tx, ty), 'K', font=font, fill=WHITE + (255,))
    # mint dot
    dot_r = max(2, int(tile * 0.035))
    cx = left + tile - int(tile * 0.17)
    cy = top + int(tile * 0.17)
    d.ellipse([cx - dot_r, cy - dot_r, cx + dot_r, cy + dot_r], fill=MINT + (255,))
    return img.resize((size, size), Image.LANCZOS)


def main():
    densities = {
        'mdpi': 48,
        'hdpi': 72,
        'xhdpi': 96,
        'xxhdpi': 144,
        'xxxhdpi': 192,
    }
    fg_densities = {
        'mdpi': 108,
        'hdpi': 162,
        'xhdpi': 216,
        'xxhdpi': 324,
        'xxxhdpi': 432,
    }
    for name, size in densities.items():
        folder = os.path.join(RES, f'mipmap-{name}')
        os.makedirs(folder, exist_ok=True)
        rounded_icon(size, foreground=False).save(os.path.join(folder, 'ic_launcher.png'))
    for name, size in fg_densities.items():
        folder = os.path.join(RES, f'mipmap-{name}')
        os.makedirs(folder, exist_ok=True)
        rounded_icon(size, foreground=True).save(os.path.join(folder, 'ic_launcher_foreground.png'))
    print('icons generated')


if __name__ == '__main__':
    main()
