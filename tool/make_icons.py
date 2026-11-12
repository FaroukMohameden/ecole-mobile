"""Génère l'identité visuelle Elmedrassa (icône launcher, splash).

Usage : python tool/make_icons.py   (nécessite Pillow)
Marque : deux escaliers blancs (livre ouvert / vallée du savoir) et un soleil doré
qui se lève entre eux, sur un fond vert oasis en dégradé avec une étoile à 8 branches.
"""
import math
import os

from PIL import Image, ImageChops, ImageDraw, ImageFilter

OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "brand")
os.makedirs(OUT, exist_ok=True)

S = 1024          # taille finale
K = 3             # sur-échantillonnage
N = S * K

GREEN_LIGHT = (31, 150, 120)
GREEN_DARK = (6, 54, 43)
GOLD_LIGHT = (246, 200, 112)
GOLD = (214, 150, 52)

LEFT = [(4, 26), (15, 26), (15, 16), (11, 16), (11, 12), (7, 12), (7, 8), (4, 8)]
RIGHT = [(17, 26), (28, 26), (28, 8), (25, 8), (25, 12), (21, 12), (21, 16), (17, 16)]
SUN = (16, 10.6, 3.6)  # cx, cy, r (unités de la grille)
CENTER = (16, 16.8)


def tr(pts, scale, dy=0):
    cx, cy = CENTER
    return [(N / 2 + (x - cx) * scale * K, N / 2 + (y - cy) * scale * K + dy * K) for x, y in pts]


def gradient(c1, c2, size, diagonal=True):
    img = Image.new("RGB", (size, size))
    px = img.load()
    for y in range(size):
        for x in range(size):
            t = ((x + y) / (2 * size)) if diagonal else y / size
            px[x, y] = tuple(int(c1[i] + (c2[i] - c1[i]) * t) for i in range(3))
    return img


def star_pattern(alpha=22):
    """Étoile à 8 branches répétée, très discrète."""
    layer = Image.new("RGBA", (N, N), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    cx = cy = N / 2
    for r_mul, a in ((0.47, alpha), (0.33, alpha + 4)):
        r = N * r_mul
        for rot in (math.pi / 4, math.pi / 2 - math.pi / 4 + math.pi / 4):
            pts = [
                (cx + r * math.cos(rot + i * math.pi / 2 + k), cy + r * math.sin(rot + i * math.pi / 2 + k))
                for i in range(4)
                for k in (0,)
            ]
            d.polygon(pts, outline=(255, 255, 255, a), width=K * 3)
    d.ellipse([cx - N * 0.49, cy - N * 0.49, cx + N * 0.49, cy + N * 0.49], outline=(255, 255, 255, alpha), width=K * 3)
    return layer


def glyph(scale, color_fn, sun=True, shadow=True):
    """Calque RGBA du pictogramme. color_fn -> (stairs_rgba, sun_rgba | gradient)."""
    layer = Image.new("RGBA", (N, N), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    stairs, sun_fill = color_fn
    mask = Image.new("L", (N, N), 0)
    md = ImageDraw.Draw(mask)
    for poly in (LEFT, RIGHT):
        md.polygon(tr(poly, scale), fill=255)
    # arrondi : flou puis seuil
    mask = mask.filter(ImageFilter.GaussianBlur(N * 0.014)).point(lambda v: 255 if v > 128 else 0)
    mask = mask.filter(ImageFilter.GaussianBlur(K * 1.2))
    layer.paste(Image.new("RGBA", (N, N), stairs), (0, 0), mask)
    if sun:
        cx, cy, r = SUN
        (px, py), = tr([(cx, cy)], scale)
        rr = r * scale * K
        if isinstance(sun_fill, tuple):
            d.ellipse([px - rr, py - rr, px + rr, py + rr], fill=sun_fill)
        else:  # dégradé doré
            mask = Image.new("L", (N, N), 0)
            ImageDraw.Draw(mask).ellipse([px - rr, py - rr, px + rr, py + rr], fill=255)
            g = gradient(GOLD_LIGHT, GOLD, N, diagonal=True).convert("RGBA")
            layer.paste(g, (0, 0), mask)
    if shadow:
        a = layer.split()[3]
        sh = Image.new("RGBA", (N, N), (0, 0, 0, 0))
        black = Image.new("RGBA", (N, N), (0, 0, 0, 90))
        sh.paste(black, (0, int(N * 0.012)), a)
        sh = sh.filter(ImageFilter.GaussianBlur(N * 0.012))
        sh.alpha_composite(layer)
        layer = sh
    return layer


def down(img):
    return img.resize((S, S), Image.LANCZOS)


WHITE = (255, 255, 255, 255)

# 1) fond dégradé + motif (adaptive background)
bg = gradient(GREEN_LIGHT, GREEN_DARK, N).convert("RGBA")
bg.alpha_composite(star_pattern())
# halo doux derrière le pictogramme
halo = Image.new("RGBA", (N, N), (0, 0, 0, 0))
ImageDraw.Draw(halo).ellipse([N * 0.2, N * 0.2, N * 0.8, N * 0.8], fill=(255, 255, 255, 38))
halo = halo.filter(ImageFilter.GaussianBlur(N * 0.09))
bg.alpha_composite(halo)
down(bg).convert("RGB").save(os.path.join(OUT, "icon_bg.png"))

# 2) premier plan adaptatif (zone sûre : le pictogramme occupe ~52 % de la largeur)
fg = glyph(21.5, (WHITE, "gradient"))
down(fg).save(os.path.join(OUT, "icon_fg.png"))

# 3) icône complète (iOS / anciens Android)
full = bg.copy()
full.alpha_composite(glyph(24, (WHITE, "gradient")))
down(full).convert("RGB").save(os.path.join(OUT, "icon.png"))

# 4) monochrome (icônes thématiques Android 13)
mono = glyph(21.5, (WHITE, WHITE), shadow=False)
down(mono).save(os.path.join(OUT, "icon_mono.png"))

# 5) logo splash (sans fond, blanc + soleil doré)
down(glyph(23, (WHITE, "gradient"), shadow=False)).save(os.path.join(OUT, "splash_logo.png"))

print("ok", sorted(os.listdir(OUT)))
