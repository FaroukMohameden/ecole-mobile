"""Génère l'identité visuelle Elmedrassa (icône launcher, splash).

Usage : py -3.13 tool/make_icons.py   (nécessite Pillow)
Marque « Aube » : un livre ouvert aux pages courbes, un soleil doré qui se lève
au creux des pages et un fin arc doré au-dessus, sur un fond vert oasis en dégradé
avec une étoile à 8 branches très discrète.
Le même tracé est repris dans l'app par BrandMark (lib/widgets.dart).
"""
import math
import os

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = os.path.join(os.path.dirname(__file__), "..")
OUT = os.path.join(ROOT, "assets", "brand")
STORE = os.path.join(ROOT, "store")          # visuels de la fiche Play Store
FONTS = os.path.join(ROOT, "assets", "fonts")
os.makedirs(OUT, exist_ok=True)
os.makedirs(STORE, exist_ok=True)

S = 1024          # taille finale
K = 3             # sur-échantillonnage
N = S * K

GREEN_LIGHT = (31, 150, 120)
GREEN_DARK = (6, 54, 43)
GOLD_LIGHT = (246, 200, 112)
GOLD = (214, 150, 52)
WHITE = (255, 255, 255, 255)
PAGE_SHADE = (236, 244, 240, 255)   # page de droite, à peine ombrée

# Tracé sur une grille de 100 unités (zone utile : x 18..82, y 18..80).
# Page gauche : M50 80 C41 71 29 70 19 74 L19 48 C29 44 41 45 50 54 Z ; la droite est son miroir.
PAGE = [((50, 80), (41, 71), (29, 70), (19, 74)), ((19, 48), (29, 44), (41, 45), (50, 54))]
SPINE_GAP = 0.7            # demi-écart entre les deux pages
SUN = (50, 38, 10)         # cx, cy, r
ARC = (50, 47, 28, 1.6)    # cx, cy, r, épaisseur
CENTER = (50, 49.5)


def bezier(p0, p1, p2, p3, n=48):
    pts = []
    for i in range(n + 1):
        t = i / n
        a, b, c, d = (1 - t) ** 3, 3 * (1 - t) ** 2 * t, 3 * (1 - t) * t * t, t ** 3
        pts.append((a * p0[0] + b * p1[0] + c * p2[0] + d * p3[0], a * p0[1] + b * p1[1] + c * p2[1] + d * p3[1]))
    return pts


def page(mirror):
    pts = [q for seg in PAGE for q in bezier(*seg)]
    if mirror:
        return [(100 - x + SPINE_GAP, y) for x, y in pts]
    return [(x - SPINE_GAP, y) for x, y in pts]


def gradient(c1, c2, size):
    img = Image.new("RGB", (size, size))
    px = img.load()
    for y in range(size):
        for x in range(size):
            t = (x + y) / (2 * size)
            px[x, y] = tuple(int(c1[i] + (c2[i] - c1[i]) * t) for i in range(3))
    return img


def star_pattern(alpha=22):
    """Étoile à 8 branches (deux carrés croisés) et cercle, très discrets."""
    layer = Image.new("RGBA", (N, N), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    cx = cy = N / 2
    for r_mul, a in ((0.47, alpha), (0.33, alpha + 4)):
        r = N * r_mul
        for rot in (math.pi / 4, math.pi / 2):
            pts = [(cx + r * math.cos(rot + i * math.pi / 2), cy + r * math.sin(rot + i * math.pi / 2)) for i in range(4)]
            d.polygon(pts, outline=(255, 255, 255, a), width=K * 3)
    d.ellipse([cx - N * 0.49, cy - N * 0.49, cx + N * 0.49, cy + N * 0.49], outline=(255, 255, 255, alpha), width=K * 3)
    return layer


def glyph(scale, mono=False, shadow=True):
    """Calque RGBA du pictogramme ; scale = pixels finaux par unité de grille."""
    k = scale * K

    def tr(x, y):
        return (N / 2 + (x - CENTER[0]) * k, N / 2 + (y - CENTER[1]) * k)

    layer = Image.new("RGBA", (N, N), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)

    # soleil et arc (dorés, ou blancs en monochrome)
    gold_mask = Image.new("L", (N, N), 0)
    gd = ImageDraw.Draw(gold_mask)
    cx, cy, r = SUN
    (px, py), rr = tr(cx, cy), r * k
    gd.ellipse([px - rr, py - rr, px + rr, py + rr], fill=255)
    ax, ay, ar, aw = ARC
    (qx, qy), qr, qw = tr(ax, ay), ar * k, aw * k
    gd.arc([qx - qr - qw / 2, qy - qr - qw / 2, qx + qr + qw / 2, qy + qr + qw / 2], 180, 360, fill=255, width=round(qw))
    for ex in (qx - qr, qx + qr):   # extrémités arrondies
        gd.ellipse([ex - qw / 2, qy - qw / 2, ex + qw / 2, qy + qw / 2], fill=255)
    if mono:
        layer.paste(Image.new("RGBA", (N, N), WHITE), (0, 0), gold_mask)
    else:
        box = [round(v) for v in (qx - qr - qw, qy - qr - qw, qx + qr + qw, qy + qw)]
        side = max(box[2] - box[0], box[3] - box[1])
        g = gradient(GOLD_LIGHT, GOLD, side).convert("RGBA")
        gold = Image.new("RGBA", (N, N), GOLD + (255,))
        gold.paste(g, (box[0], box[1]))
        layer.paste(gold, (0, 0), gold_mask)

    # pages du livre
    d.polygon([tr(x, y) for x, y in page(False)], fill=WHITE)
    d.polygon([tr(x, y) for x, y in page(True)], fill=WHITE if mono else PAGE_SHADE)

    if shadow:
        a = layer.split()[3]
        sh = Image.new("RGBA", (N, N), (0, 0, 0, 0))
        sh.paste(Image.new("RGBA", (N, N), (0, 0, 0, 80)), (0, int(N * 0.01)), a)
        sh = sh.filter(ImageFilter.GaussianBlur(N * 0.012))
        sh.alpha_composite(layer)
        layer = sh
    return layer


def down(img):
    return img.resize((S, S), Image.LANCZOS)


def save(img, name):
    img.save(os.path.join(OUT, name), optimize=True)


# 1) fond dégradé + motif (adaptive background)
bg = gradient(GREEN_LIGHT, GREEN_DARK, N).convert("RGBA")
bg.alpha_composite(star_pattern())
halo = Image.new("RGBA", (N, N), (0, 0, 0, 0))
ImageDraw.Draw(halo).ellipse([N * 0.2, N * 0.2, N * 0.8, N * 0.8], fill=GREEN_LIGHT + (70,))
halo = halo.filter(ImageFilter.GaussianBlur(N * 0.09))
bg.alpha_composite(halo)
save(down(bg).convert("RGB"), "icon_bg.png")

# 2) premier plan adaptatif. flutter_launcher_icons ajoute un inset de 16 % : à cette échelle
#    le pictogramme occupe ~59 % de l'icône visible et reste dans la zone sûre (cercle de 66 dp).
FG_SCALE = 9.6
save(down(glyph(FG_SCALE)), "icon_fg.png")

# 3) icône complète (Android < 8) : carré arrondi à coins transparents
full = bg.copy()
full.alpha_composite(glyph(9.8))
corners = Image.new("L", (N, N), 0)
ImageDraw.Draw(corners).rounded_rectangle([0, 0, N - 1, N - 1], radius=N * 0.22, fill=255)
full.putalpha(corners)
save(down(full), "icon.png")

# 4) monochrome (icônes thématiques Android 13)
save(down(glyph(FG_SCALE, mono=True, shadow=False)), "icon_mono.png")

# 5) logo splash (sans fond, blanc + or)
save(down(glyph(8.6, shadow=False)), "splash_logo.png")

# 6) icône Play Store : 512 x 512, carré plein (Google applique son propre masque arrondi)
store_icon = bg.copy()
store_icon.alpha_composite(glyph(9.8))
store_icon.resize((512, 512), Image.LANCZOS).convert("RGB").save(os.path.join(STORE, "icone-512.png"), optimize=True)

# 7) bannière Play Store (feature graphic) : 1024 x 500, sans transparence
BW, BH = 1024, 500
small = Image.new("RGB", (BW // 4, BH // 4))
spx = small.load()
for y in range(small.height):
    for x in range(small.width):
        t = (x / small.width + y / small.height) / 2
        spx[x, y] = tuple(int(GREEN_LIGHT[i] + (GREEN_DARK[i] - GREEN_LIGHT[i]) * t) for i in range(3))
banner = small.resize((BW, BH), Image.BICUBIC).convert("RGBA")
GX, GY = 262, 250                       # centre du pictogramme
# motif et halo centrés sur le pictogramme, rognés par les bords
deco = Image.new("RGBA", (N, N), (0, 0, 0, 0))
ImageDraw.Draw(deco).ellipse([N * 0.26, N * 0.26, N * 0.74, N * 0.74], fill=GREEN_LIGHT + (80,))
deco = deco.filter(ImageFilter.GaussianBlur(N * 0.06))
deco.alpha_composite(star_pattern(alpha=26))
deco = deco.resize((760, 760), Image.LANCZOS)
banner.alpha_composite(deco, (GX - 380, GY - 380))
mark = down(glyph(4.9))
banner.alpha_composite(mark.crop((512 - GX, 512 - GY, 512 - GX + BW, 512 - GY + BH)))
# Nom de l'app. Pillow est installé sans moteur de mise en forme arabe (raqm) : le mot « المدرسة »
# est donc écrit avec ses formes de présentation déjà liées, dans l'ordre visuel (gauche → droite).
# (les lettres isolées, alif et ra, gardent leur code de base : la police n'a pas leur forme de présentation)
AR_NAME = "\ufe94\ufeb3\u0631\ufeaa\ufee4\ufedf\u0627"
d = ImageDraw.Draw(banner)
f_ar = ImageFont.truetype(os.path.join(FONTS, "Tajawal-ExtraBold.ttf"), 124)
f_fr = ImageFont.truetype(os.path.join(FONTS, "Tajawal-Medium.ttf"), 46)
TX = 700                                # axe du bloc de texte
d.text((TX, 222), AR_NAME, font=f_ar, fill=WHITE, anchor="mm")
d.line([(TX - 40, 318), (TX + 40, 318)], fill=GOLD_LIGHT + (255,), width=3)
d.text((TX, 362), "Elmedrassa", font=f_fr, fill=GOLD_LIGHT + (255,), anchor="mm")
banner.convert("RGB").save(os.path.join(STORE, "banniere-1024x500.png"), optimize=True)

print("ok", sorted(os.listdir(OUT)), sorted(f for f in os.listdir(STORE) if f.endswith(".png")))
