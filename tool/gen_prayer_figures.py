# Generates premium prayer-posture pictograms for the "Sifat Shalat Nabi"
# guide. Chunky rounded emerald figures on transparent background with gold
# motion accents. Output: assets/figures/*.png (512x512)
import math
import os
from PIL import Image, ImageDraw

S = 4          # supersample
U = 512        # final size
W = U * S

EM = (14, 110, 84, 255)        # emerald (near limbs)
EM_DARK = (8, 72, 55, 255)     # emerald dark (far limbs)
GOLD = (201, 162, 39, 255)     # motion accents
SHADOW = (14, 110, 84, 55)

OUT = os.path.join(os.path.dirname(__file__), '..', 'assets', 'figures')
os.makedirs(OUT, exist_ok=True)


def sc(v):
    return v * S


def limb(d, pts, w=34, fill=EM):
    p = [(sc(x), sc(y)) for x, y in pts]
    d.line(p, fill=fill, width=sc(w), joint='curve')
    r = sc(w) / 2
    for x, y in p:
        d.ellipse([x - r, y - r, x + r, y + r], fill=fill)


def head(d, x, y, r=32):
    d.ellipse([sc(x - r), sc(y - r), sc(x + r), sc(y + r)], fill=EM)


def shadow(d, cx, rx, cy=428):
    d.ellipse([sc(cx - rx), sc(cy - 11), sc(cx + rx), sc(cy + 11)], fill=SHADOW)


def gold_arc(d, bbox, start, end, w=9):
    d.arc([sc(bbox[0]), sc(bbox[1]), sc(bbox[2]), sc(bbox[3])],
          start=start, end=end, fill=GOLD, width=sc(w))


def arrow_head(d, x, y, ang_deg, size=20):
    """Small gold triangle pointing along ang_deg (0 = right, CCW)."""
    a = math.radians(ang_deg)
    tip = (sc(x), sc(y))
    left = (sc(x - size * math.cos(a - 0.5)), sc(y + size * math.sin(a - 0.5)))
    right = (sc(x - size * math.cos(a + 0.5)), sc(y + size * math.sin(a + 0.5)))
    d.polygon([tip, left, right], fill=GOLD)


def canvas():
    return Image.new('RGBA', (W, W), (0, 0, 0, 0))


def save(img, name):
    img = img.resize((U, U), Image.LANCZOS)
    img.save(os.path.join(OUT, name))
    print('wrote', name)


def standing_base(d, arms):
    shadow(d, 256, 105)
    head(d, 256, 130)
    limb(d, [(256, 168), (256, 330)])                    # spine
    limb(d, [(256, 330), (290, 418)], fill=EM_DARK)      # far leg
    limb(d, [(256, 330), (222, 418)])                    # near leg
    arms()


# ---------------------------------------------------------------- takbir
img = canvas()
d = ImageDraw.Draw(img)


def arms_takbir():
    limb(d, [(260, 192), (326, 150), (344, 92)], fill=EM_DARK)
    limb(d, [(252, 192), (186, 150), (168, 92)])


standing_base(d, arms_takbir)
gold_arc(d, (120, 40, 210, 130), start=100, end=200)   # motion: hands up
gold_arc(d, (302, 40, 392, 130), start=-20, end=80)
save(img, 'takbir.png')

# ---------------------------------------------------------------- qiyam
img = canvas()
d = ImageDraw.Draw(img)


def arms_qiyam():
    limb(d, [(262, 195), (314, 238), (204, 252)], fill=EM_DARK)
    limb(d, [(250, 195), (198, 238), (308, 246)])


standing_base(d, arms_qiyam)
save(img, 'qiyam.png')

# --------------------------------------------------------------- itidal
img = canvas()
d = ImageDraw.Draw(img)


def arms_itidal():
    limb(d, [(262, 195), (282, 305)], fill=EM_DARK)
    limb(d, [(250, 195), (230, 305)])


standing_base(d, arms_itidal)
save(img, 'itidal.png')

# ----------------------------------------------------------------- ruku
img = canvas()
d = ImageDraw.Draw(img)
shadow(d, 280, 125)
head(d, 148, 248)
limb(d, [(182, 256), (332, 272)])                      # flat back
limb(d, [(332, 272), (356, 418)], fill=EM_DARK)        # far leg
limb(d, [(332, 272), (314, 418)])                      # near leg
limb(d, [(206, 266), (326, 338)], fill=EM_DARK)        # far arm
limb(d, [(192, 260), (308, 330)])                      # near arm (on knee)
save(img, 'ruku.png')

# ----------------------------------------------------------------- sujud
img = canvas()
d = ImageDraw.Draw(img)
shadow(d, 240, 155)
head(d, 128, 384, r=30)
limb(d, [(162, 378), (300, 322)])                      # back
limb(d, [(306, 320), (340, 398), (404, 398)], fill=EM_DARK)  # far leg
limb(d, [(296, 326), (318, 406), (396, 406)])          # near leg
limb(d, [(178, 368), (132, 384), (100, 390)], fill=EM_DARK)  # far arm
limb(d, [(170, 374), (120, 392), (88, 398)])           # near arm
save(img, 'sujud.png')

# ----------------------------------------------------------------- julus
def julus_base(d):
    shadow(d, 250, 130)
    head(d, 224, 168)
    limb(d, [(224, 206), (224, 330)])                   # spine
    limb(d, [(224, 330), (300, 350), (180, 390)], fill=EM_DARK)  # far leg
    limb(d, [(224, 330), (316, 362), (196, 402)])       # near leg
    limb(d, [(232, 230), (312, 350)], fill=EM_DARK)     # far arm
    limb(d, [(218, 226), (296, 344)])                   # near arm


img = canvas()
d = ImageDraw.Draw(img)
julus_base(d)
save(img, 'julus.png')

# ----------------------------------------------------------- tashahhud
img = canvas()
d = ImageDraw.Draw(img)
julus_base(d)
# telunjuk diacungkan (aksen emas)
limb(d, [(296, 344), (296, 314)], w=10, fill=GOLD)
save(img, 'tashahhud.png')

# ---------------------------------------------------------------- salam
img = canvas()
d = ImageDraw.Draw(img)
julus_base(d)
gold_arc(d, (252, 118, 336, 202), start=200, end=330)  # menoleh kanan
arrow_head(d, 330, 172, ang_deg=-55)
gold_arc(d, (112, 118, 196, 202), start=210, end=340)  # lalu kiri
arrow_head(d, 118, 172, ang_deg=235)
save(img, 'salam.png')
