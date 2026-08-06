# Generates the Siraj app icon artwork (premium emerald + gold lantern).
# Outputs into assets/icon/:
#   siraj_icon.png     1024x1024 full icon (background + emblem)
#   siraj_icon_fg.png  1024x1024 adaptive-icon foreground (transparent)
#   siraj_icon_bg.png  1024x1024 adaptive-icon background
#   play_store_512.png 512x512 Play Store listing icon
import math
import os
from PIL import Image, ImageDraw

S = 4                     # supersample factor
U = 1024                  # final unit canvas
W = U * S                 # working canvas

EMERALD_CENTER = (24, 112, 84)    # rich emerald glow
EMERALD_EDGE = (4, 26, 19)        # deep emerald edge
GOLD = (227, 193, 94)             # primary gold
GOLD_SOFT = (242, 220, 148)       # light gold
GOLD_DEEP = (168, 126, 42)        # shadow gold

OUT = os.path.join(os.path.dirname(__file__), '..', 'assets', 'icon')
os.makedirs(OUT, exist_ok=True)


def lerp(a, b, t):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))


def radial_bg():
    """Deep emerald radial gradient, lighter at center."""
    img = Image.new('RGB', (W, W), EMERALD_EDGE)
    d = ImageDraw.Draw(img)
    cx = cy = W / 2
    maxr = math.hypot(cx, cy)
    steps = 900
    for i in range(steps, 0, -1):
        t = i / steps
        d.ellipse([cx - maxr * t, cy - maxr * t, cx + maxr * t, cy + maxr * t],
                  fill=lerp(EMERALD_CENTER, EMERALD_EDGE, t ** 1.2))
    return img


def star8_pts(cx, cy, r, rot=0.0):
    """Vertices of an 8-point star (two overlapped squares)."""
    squares = []
    for base in (rot, rot + math.pi / 4):
        squares.append([(cx + r * math.cos(base + k * math.pi / 2),
                         cy + r * math.sin(base + k * math.pi / 2))
                        for k in range(4)])
    return squares


def pattern_layer():
    """Faint khatam (8-point star) lattice in gold."""
    layer = Image.new('RGBA', (W, W), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    spacing = 215 * S
    r = 46 * S
    width = 4 * S
    alpha = 16
    row = 0
    y = spacing / 2
    while y < W:
        x = spacing / 2 + (spacing / 2 if row % 2 else 0)
        while x < W:
            for sq in star8_pts(x, y, r):
                d.polygon(sq, outline=GOLD + (alpha,), width=width)
            x += spacing
        y += spacing
        row += 1
    return layer


def glow_layer():
    """Soft golden glow behind the emblem."""
    layer = Image.new('RGBA', (W, W), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    cx = cy = W / 2
    steps = 60
    for i in range(steps, 0, -1):
        t = i / steps
        r = 400 * S * t
        a = int(30 * (1 - t) ** 1.6)
        d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=GOLD + (a,))
    return layer


def draw_emblem(size, m=1.0):
    """Gold double ring + lantern (siraj) line emblem on transparent layer."""
    layer = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    k = size / U            # unit scale for this canvas
    c = size / 2

    def L(v):               # scale a length
        return v * k * m

    # ---- double ring
    d.ellipse([c - L(430), c - L(430), c + L(430), c + L(430)],
              outline=GOLD + (255,), width=max(2, int(L(7))))
    d.ellipse([c - L(398), c - L(398), c + L(398), c + L(398)],
              outline=GOLD + (140,), width=max(1, int(L(2.5))))

    lw = lambda v: max(2, int(L(v)))

    # ---- hanging ring
    hr_cy = c - L(218)
    d.ellipse([c - L(20), hr_cy - L(20), c + L(20), hr_cy + L(20)],
              outline=GOLD + (255,), width=lw(10))
    # connector
    d.line([c, hr_cy + L(20), c, c - L(186)], fill=GOLD + (255,), width=lw(9))

    # ---- dome (onion hint): arc + base chord
    dome_cy = c - L(150)
    d.arc([c - L(80), dome_cy - L(64), c + L(80), dome_cy + L(64)],
          start=180, end=360, fill=GOLD + (255,), width=lw(12))
    d.line([c - L(80), dome_cy, c + L(80), dome_cy],
           fill=GOLD + (255,), width=lw(12))

    # ---- body (slightly flared)
    top_y, bot_y = dome_cy, c + L(150)
    top_hw, bot_hw = L(80), L(94)
    d.line([c - top_hw, top_y, c - bot_hw, bot_y], fill=GOLD + (255,), width=lw(12))
    d.line([c + top_hw, top_y, c + bot_hw, bot_y], fill=GOLD + (255,), width=lw(12))
    d.line([c - bot_hw, bot_y, c + bot_hw, bot_y], fill=GOLD + (255,), width=lw(12))

    # ---- arched window with warm glow
    win_hw = L(40)
    win_top = c - L(58)
    win_bot = c + L(92)
    # glow fill
    glow = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.rounded_rectangle([c - win_hw, win_top, c + win_hw, win_bot],
                         radius=win_hw, fill=GOLD_SOFT + (70,))
    layer.alpha_composite(glow)
    # arch outline: semicircle top + sides + sill
    d.arc([c - win_hw, win_top - win_hw, c + win_hw, win_top + win_hw],
          start=180, end=360, fill=GOLD_SOFT + (255,), width=lw(9))
    d.line([c - win_hw, win_top, c - win_hw, win_bot], fill=GOLD_SOFT + (255,), width=lw(9))
    d.line([c + win_hw, win_top, c + win_hw, win_bot], fill=GOLD_SOFT + (255,), width=lw(9))
    d.line([c - win_hw, win_bot, c + win_hw, win_bot], fill=GOLD_SOFT + (255,), width=lw(9))
    # flame dot inside window
    fl_y = c + L(18)
    d.ellipse([c - L(11), fl_y - L(16), c + L(11), fl_y + L(16)],
              fill=GOLD_SOFT + (255,))

    # ---- base + finial
    base_y2 = c + L(186)
    d.line([c - bot_hw, bot_y, c - L(56), base_y2], fill=GOLD + (255,), width=lw(11))
    d.line([c + bot_hw, bot_y, c + L(56), base_y2], fill=GOLD + (255,), width=lw(11))
    d.line([c - L(56), base_y2, c + L(56), base_y2], fill=GOLD + (255,), width=lw(11))
    fin_cy = c + L(208)
    d.ellipse([c - L(12), fin_cy - L(12), c + L(12), fin_cy + L(12)],
              fill=GOLD + (255,))

    # ---- sparkles (4-point stars) flanking the lantern
    for sx, sy, r in [(c - L(168), c - L(30), L(17)),
                      (c + L(168), c + L(24), L(13))]:
        d.polygon([(sx, sy - r), (sx + r * 0.28, sy - r * 0.28),
                   (sx + r, sy), (sx + r * 0.28, sy + r * 0.28),
                   (sx, sy + r), (sx - r * 0.28, sy + r * 0.28),
                   (sx - r, sy), (sx - r * 0.28, sy - r * 0.28)],
                  fill=GOLD_SOFT + (235,))

    return layer


def save(img, name, size):
    img = img.resize((size, size), Image.LANCZOS)
    img.save(os.path.join(OUT, name))
    print('wrote', name, img.size)


# ---------------- background (with pattern) ----------------
bg = radial_bg().convert('RGBA')
bg.alpha_composite(pattern_layer())

save(bg.convert('RGB'), 'siraj_icon_bg.png', U)

# ---------------- full legacy icon ----------------
icon = bg.copy()
icon.alpha_composite(glow_layer())
icon.alpha_composite(draw_emblem(W, m=1.0))
save(icon.convert('RGB'), 'siraj_icon.png', U)
save(icon.convert('RGB'), 'play_store_512.png', 512)

# ---------------- adaptive foreground ----------------
# flutter_launcher_icons wraps the foreground in a 16% inset, which scales
# the emblem into the adaptive safe zone — so draw it full size here.
fg = Image.new('RGBA', (W, W), (0, 0, 0, 0))
fg.alpha_composite(glow_layer())
fg.alpha_composite(draw_emblem(W, m=1.0))
save(fg, 'siraj_icon_fg.png', U)
