"""Met les captures d'écran brutes au format exigé par le Play Store.

Usage : py -3.13 tool/make_screenshots.py   (nécessite Pillow)
Le Play Store n'accepte que le 9:16 ; le téléphone de test capture en 720 x 1600 (9:20).
Chaque capture de store/captures-brutes/ est donc posée, entière et à coins arrondis,
sur un fond vert de la marque de 1080 x 1920, puis écrite dans store/captures/.
"""
import glob
import os

from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.join(os.path.dirname(__file__), "..")
SRC = os.path.join(ROOT, "store", "captures-brutes")
OUT = os.path.join(ROOT, "store", "captures")
os.makedirs(OUT, exist_ok=True)

W, H = 1080, 1920
GREEN_LIGHT = (31, 150, 120)
GREEN_DARK = (6, 54, 43)
SHOT_H = 1740          # hauteur de la capture dans le cadre
RADIUS = 44


def background():
    small = Image.new("RGB", (W // 8, H // 8))
    px = small.load()
    for y in range(small.height):
        for x in range(small.width):
            t = (x / small.width + y / small.height) / 2
            px[x, y] = tuple(int(GREEN_LIGHT[i] + (GREEN_DARK[i] - GREEN_LIGHT[i]) * t) for i in range(3))
    return small.resize((W, H), Image.BICUBIC).convert("RGBA")


BG = background()

for path in sorted(glob.glob(os.path.join(SRC, "*.png"))):
    shot = Image.open(path).convert("RGB")
    w = round(shot.width * SHOT_H / shot.height)
    shot = shot.resize((w, SHOT_H), Image.LANCZOS)
    x, y = (W - w) // 2, (H - SHOT_H) // 2

    mask = Image.new("L", (w * 2, SHOT_H * 2), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, w * 2 - 1, SHOT_H * 2 - 1], radius=RADIUS * 2, fill=255)
    mask = mask.resize((w, SHOT_H), Image.LANCZOS)

    canvas = BG.copy()
    shadow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    shadow.paste(Image.new("RGBA", (w, SHOT_H), (0, 0, 0, 110)), (x, y + 14), mask)
    canvas.alpha_composite(shadow.filter(ImageFilter.GaussianBlur(26)))
    canvas.paste(shot, (x, y), mask)
    canvas.convert("RGB").save(os.path.join(OUT, os.path.basename(path)), optimize=True)

print("ok", sorted(os.listdir(OUT)))
