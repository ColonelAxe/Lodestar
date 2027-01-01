"""Draws every Lodestar picture and sound from scratch. Run: python3 art/build_art.py, then art/convert.sh"""
import json, math, os, re, shutil, wave
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter
HERE = os.path.dirname(os.path.abspath(__file__)); OUT = os.path.join(HERE, "png"); SND = os.path.join(HERE, "..", "addons", "main", "sounds")
os.makedirs(OUT, exist_ok=True); os.makedirs(SND, exist_ok=True)
def rgb(h, a=255): return tuple(int(h[i:i+2], 16) for i in (1, 3, 5)) + (a,)
W = (255, 255, 255, 255); CLEAR = (255, 255, 255, 0)
STEEL, STEEL_L, STEEL_D, GREEN, GREEN_L, LINE, HOLO, SCREEN, GOLD, FR, FRF, HO, HOF = map(rgb, "#54585a #7d8284 #1b1d1e #4b4e44 #5d6155 #3f484b #c3ccce #0c0e0f #d9a03e #7dbbdd #1f4a63 #e6675c #55211d".split())
S = 4
def canvas(w, h, bg=CLEAR): im = Image.new("RGBA", (w*S, h*S), bg); return im, ImageDraw.Draw(im)
def save(im, name, w, h): im.resize((w, h), Image.LANCZOS).save(f"{OUT}/{name}.png")
def P(pts): return [(x*S, y*S) for x, y in pts]
def line(d, pts, col, w, close=False):
    pts = P(pts + (pts[:1] if close else []))
    d.line(pts, fill=col, width=int(w*S), joint="curve")
    for x, y in pts: r = w*S/2; d.ellipse((x-r, y-r, x+r, y+r), fill=col)
def octo(x, y, w, h, c): return [(x+c, y), (x+w-c, y), (x+w, y+c), (x+w, y+h-c), (x+w-c, y+h), (x+c, y+h), (x, y+h-c), (x, y+c)]

# --- round corners: the part outside the curve, the part inside it, and the line -------------------------
for name, cx, cy in (("tl", 64, 64), ("tr", 0, 64), ("bl", 64, 0), ("br", 0, 0)):
    box = lambda q: ((cx-q)*S, (cy-q)*S, (cx+q)*S, (cy+q)*S)
    im, d = canvas(64, 64, W); d.ellipse(box(64), fill=CLEAR); save(im, f"cut_{name}_ca", 64, 64)
    im, d = canvas(64, 64); d.ellipse(box(64), fill=W); save(im, f"fill_{name}_ca", 64, 64)
# The device frames and item pictures are photographs of the 3D models: see build_frames.py.

# --- wall screen: everything except the map window and the words. Same shape as the display in displays.hpp ---
im, d = canvas(1024, 512, SCREEN); win = (13, 61, 1011, 449)
d.rectangle(P([(0, 0), (1024, 48)])[0]+P([(0, 0), (1024, 48)])[1], fill=rgb("#1a1e20")); d.rectangle((0, 462*S, 1024*S, 512*S), fill=rgb("#1a1e20")); line(d, [(0, 48), (1024, 48)], LINE, 1.6); line(d, [(0, 462), (1024, 462)], LINE, 1.6)
hole = Image.new("L", im.size, 255); ImageDraw.Draw(hole).rectangle([v*S for v in win], fill=0); im.putalpha(hole); ImageDraw.Draw(im).rectangle([v*S for v in win], outline=LINE, width=int(1.6*S))
im.resize((2048, 1024), Image.LANCZOS).save(f"{OUT}/wall_ca.png")
# target ring around an order on the map
im, d = canvas(128, 128); d.ellipse((20*S, 20*S, 108*S, 108*S), outline=GOLD, width=3*S)
for a, c in (((44, 7), (84, 7)), ((44, 121), (84, 121)), ((7, 44), (7, 84)), ((121, 44), (121, 84))): line(d, [a, c], GOLD, 7)
save(im, "target_ca", 256, 256)

# --- logos: finished pictures from art/logo, only copied ---------------------------------------------
for name in os.listdir(os.path.join(HERE, "logo")): shutil.copy(os.path.join(HERE, "logo", name), OUT)

# --- map symbols ------------------------------------------------------------------------------------
def inner(d, kind, cx, cy, s, col, w):
    L = lambda *p: line(d, [(cx+x*s, cy+y*s) for x, y in p], col, w)
    if kind == "infantry": L((-1, -.65), (1, .65)); L((1, -.65), (-1, .65))
    if kind == "armour": d.rounded_rectangle(((cx-.62*s)*S, (cy-.32*s)*S, (cx+.62*s)*S, (cy+.32*s)*S), radius=.32*s*S, outline=col, width=int(w*S))
    if kind == "vehicle": L((-1, -.65), (1, .65)); L((1, -.65), (-1, .65)); L((0, -.65), (0, .65))
    if kind == "air": L((-.6, -.32), (.6, .32), (.6, -.32), (-.6, .32), (-.6, -.32))
    if kind == "drone": L((-.62, -.28), (0, .28), (.62, -.28))
    if kind == "ship": L((0, -.45), (0, .45)); L((-.45, .1), (0, .45), (.45, .1)); L((-.25, -.2), (.25, -.2))
    if kind == "static": L((0, -.45), (0, .45)); L((-.45, .45), (.45, .45)); L((-.3, -.15), (0, -.45), (.3, -.15))
    if kind == "unknown":
        f = ImageFont.truetype(f"{HERE}/src/B612-Bold.ttf", int(s*S*1.3)); d.text((cx*S, cy*S), "?", font=f, fill=col, anchor="mm")
for kind in "infantry vehicle armour air drone ship".split():
    im, d = canvas(128, 128); d.rectangle(P([(12, 31), (116, 97)])[0] + P([(12, 31), (116, 97)])[1], fill=FRF, outline=FR, width=6*S)
    inner(d, kind, 64, 64, 49, FR, 6); save(im, f"friend_{kind}_ca", 256, 256)
for kind in "infantry vehicle armour air static unknown".split():
    im, d = canvas(128, 128); q = [(64, 6), (122, 64), (64, 122), (6, 64)]; d.polygon(P(q), fill=HOF); line(d, q, HO, 6, True)
    inner(d, kind, 64, 64, 31, HO, 6); save(im, f"hostile_{kind}_ca", 256, 256)
# order marker and selection brackets
im, d = canvas(128, 128); q = [(64, 12), (116, 64), (64, 116), (12, 64)]; line(d, q, GOLD, 8, True); d.polygon(P([(64, 44), (84, 64), (64, 84), (44, 64)]), fill=GOLD); save(im, "order_ca", 256, 256)
im, d = canvas(128, 128)
for sx in (-1, 1):
    for sy in (-1, 1): line(d, [(64+sx*54, 64+sy*28), (64+sx*54, 64+sy*52), (64+sx*30, 64+sy*52)], W, 7)
save(im, "bracket_ca", 256, 256)
im, d = canvas(128, 128); d.ellipse((10*S, 10*S, 118*S, 118*S), outline=W, width=6*S); d.ellipse((54*S, 54*S, 74*S, 74*S), fill=W); save(im, "ping_ca", 128, 128)
im, d = canvas(64, 64); d.polygon(P([(32, 4), (56, 58), (32, 45), (8, 58)]), fill=W); save(im, "arrow_ca", 64, 64)
im, d = canvas(64, 64); d.polygon(P([(8, 14), (56, 14), (32, 50)]), fill=W); save(im, "chevron_ca", 64, 64)
im, d = canvas(64, 64); d.polygon(P([(32, 6), (58, 32), (32, 58), (6, 32)]), fill=W); save(im, "diamond_ca", 64, 64)

# --- vehicles from above, nose up. Our own simple shapes: white, tinted in game, with dark lines ------------------
DK = (12, 14, 15, 255)
def rect(x0, y0, x1, y1): return [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]
def veh(name, parts, details=(), rings=(), mid=()):
    """parts: right half shapes, mirrored. mid: whole shapes on top. details: dark lines. rings: (x, y, radius) rotors, mirrored."""
    im, d = canvas(128, 128); shapes = []
    for q in parts: shapes += [q, [(128-x, y) for x, y in q]]
    for q in shapes + list(mid): line(d, q, DK, 7, True)
    for x, y, r in rings:
        for cx in {x, 128-x}: d.ellipse(((cx-r-3)*S, (y-r-3)*S, (cx+r+3)*S, (y+r+3)*S), fill=DK)
    for q in shapes: d.polygon(P(q), fill=W)
    for x, y, r in rings:
        for cx in {x, 128-x}: d.ellipse(((cx-r)*S, (y-r)*S, (cx+r)*S, (y+r)*S), fill=W); d.ellipse(((cx-r*.68)*S, (y-r*.68)*S, (cx+r*.68)*S, (y+r*.68)*S), outline=DK, width=int(2.6*S)); line(d, [(cx-r*.6, y), (cx+r*.6, y)], DK, 2.6)
    for q in details: line(d, q, DK, 3.4); line(d, [(128-x, y) for x, y in q], DK, 3.4)
    for q in mid: line(d, q, DK, 7, True); d.polygon(P(q), fill=W)
    save(im, f"veh_{name}_ca", 256, 256)
def disc(x, y, r): return [(x+r*np.cos(a), y+r*np.sin(a)) for a in np.linspace(0, 2*np.pi, 25)[:-1]]
def bar(y0, y1, w=2.6): return rect(64-w, y0, 64+w, y1)
veh("dropship", [[(64, 6), (71, 9), (77, 26), (78, 40), (80, 86), (74, 100), (64, 102)], [(77, 34), (104, 44), (104, 60), (78, 62)], rect(100, 32, 114, 74), [(72, 84), (98, 98), (100, 110), (68, 104)], rect(92, 92, 102, 120), rect(64, 98, 70, 114)], [[(64, 20), (72, 28)], [(64, 46), (78, 46)], [(100, 58), (114, 58)]])
veh("tiltrotor", [[(64, 10), (71, 18), (75, 42), (72, 74), (68, 116), (64, 118)], [(73, 44), (92, 48), (92, 58), (73, 60)], [(66, 102), (84, 108), (84, 117), (66, 114)]], [[(64, 28), (72, 34)]], [(101, 52, 19)])
veh("fanlift", [[(64, 18), (72, 26), (77, 48), (74, 74), (69, 90), (64, 92)], [(74, 42), (88, 46), (88, 60), (74, 64)], [(84, 26), (98, 22), (104, 34), (104, 78), (96, 88), (86, 80)], [(66, 84), (72, 84), (78, 114), (70, 114)]], [[(64, 36), (74, 42)], [(86, 42), (104, 42)], [(86, 66), (104, 66)]])
veh("starfighter", [[(64, 4), (70, 26), (74, 48), (120, 92), (120, 104), (84, 100), (80, 114), (64, 110)]], [[(64, 34), (71, 42)], [(80, 66), (80, 98)]])
veh("scout", [[(64, 14), (82, 18), (84, 46), (78, 54), (80, 74), (86, 82), (84, 110), (64, 112)], rect(84, 20, 102, 48), rect(84, 80, 102, 108)], [[(64, 24), (80, 30)], [(64, 56), (78, 56)]], mid=[bar(54, 88), disc(64, 90, 11)])
veh("quad", [[(64, 22), (74, 28), (76, 54), (72, 76), (76, 100), (64, 106)], rect(76, 20, 96, 48), rect(76, 76, 96, 106)], [[(64, 44), (82, 52)]], mid=[[(59, 62), (69, 62), (71, 90), (57, 90)]])
veh("heavytank", [[(64, 34), (82, 38), (84, 100), (64, 104)], [(80, 22), (94, 14), (106, 20), (108, 58), (82, 60)], [(82, 72), (108, 72), (110, 112), (96, 120), (82, 114)]], [[(84, 28), (106, 28)], [(84, 48), (108, 48)], [(84, 84), (108, 84)], [(84, 104), (110, 104)]], mid=[bar(4, 70, 3.4), [(50, 60), (78, 60), (82, 74), (76, 92), (52, 92), (46, 74)]])
veh("glider", [[(64, 12), (74, 24), (78, 50), (72, 100), (64, 104)], [(74, 44), (100, 40), (116, 60), (112, 104), (100, 112), (98, 78), (74, 72)]], [[(64, 34), (74, 42)]])
veh("lander", [[(64, 22), (84, 26), (102, 48), (108, 78), (94, 104), (64, 110)], [(74, 8), (84, 14), (86, 32), (74, 30)]], [[(64, 54), (92, 58)], [(64, 84), (100, 84)]])
veh("skimmer", [[(64, 12), (80, 22), (86, 44), (74, 62), (70, 100), (64, 104)], [(80, 44), (108, 52), (112, 72), (94, 74), (76, 64)]], [[(64, 40), (78, 44)]])
veh("hovertank", [[(64, 38), (86, 40), (92, 88), (64, 108)], [(80, 12), (102, 22), (114, 54), (110, 92), (88, 104), (86, 44)]], [[(98, 40), (102, 80)]], mid=[disc(64, 72, 14)])
veh("helicopter", [[(64, 24), (73, 34), (75, 54), (68, 72), (67, 116), (64, 118)], [(66, 106), (80, 108), (80, 114), (66, 114)]], [[(64, 38), (72, 42)]], mid=[[(20, 14), (24, 10), (108, 94), (104, 98)], [(108, 14), (104, 10), (20, 94), (24, 98)], disc(64, 54, 6)])
veh("plane", [[(64, 6), (70, 22), (72, 46), (116, 66), (116, 78), (72, 74), (69, 98), (88, 108), (88, 116), (64, 114)]], [[(64, 26), (70, 32)]])
veh("drone", [[(64, 24), (69, 34), (69, 48), (122, 56), (122, 64), (69, 64), (67, 92), (84, 108), (80, 112), (64, 100)]])
veh("tank", [[(64, 30), (84, 32), (84, 108), (64, 112)], rect(82, 24, 98, 114)], [[(82, 44), (98, 44)], [(82, 68), (98, 68)], [(82, 92), (98, 92)]], mid=[bar(6, 62, 3), [(50, 54), (78, 54), (82, 72), (76, 90), (52, 90), (46, 72)]])
veh("apc", [[(64, 14), (82, 24), (86, 104), (64, 110)], rect(86, 28, 96, 48), rect(86, 54, 96, 74), rect(86, 80, 96, 100)], [[(64, 34), (82, 36)]], mid=[bar(40, 66, 2.6), disc(64, 70, 12)])
veh("car", [[(64, 14), (80, 18), (86, 32), (86, 104), (80, 112), (64, 114)], rect(86, 28, 94, 46), rect(86, 82, 94, 102)], [[(64, 44), (80, 48), (80, 60), (64, 58)], [(64, 92), (80, 92)]])
veh("truck", [[(64, 8), (80, 10), (82, 36), (64, 36)], rect(64, 42, 86, 118)], [[(64, 22), (78, 24)], [(64, 60), (86, 60)], [(64, 80), (86, 80)], [(64, 100), (86, 100)]])
veh("boat", [[(64, 6), (78, 30), (84, 60), (82, 114), (64, 118)]], [[(64, 48), (76, 52), (76, 78), (64, 78)], [(64, 96), (80, 96)]])

# Star Wars mods: see star_wars.py
import star_wars
for name, layers in star_wars.V.items(): star_wars.draw(layers).save(f"{OUT}/veh_sw_{name}_ca.png")

# --- our own map markers (white, tinted in game) -----------------------------------------------------------------
def mark(name, draw):
    im, d = canvas(128, 128); draw(d, lambda *p, c=False, w=9: (line(d, list(p), W, w, c))); a = im.filter(ImageFilter.MaxFilter(4*S+1)); q = np.asarray(a).copy(); q[..., :3] = (12, 14, 15)
    save(Image.alpha_composite(Image.fromarray(q), im), f"mark_{name}_ca", 256, 256)
def fill(d, *p): d.polygon(P(p), fill=W)
def ring(d, x, y, r, w=9): d.ellipse(((x-r)*S, (y-r)*S, (x+r)*S, (y+r)*S), outline=W, width=w*S)
def dot(d, x, y, r, c=W): d.ellipse(((x-r)*S, (y-r)*S, (x+r)*S, (y+r)*S), fill=c)
mark("point", lambda d, L: dot(d, 64, 64, 26))
mark("objective", lambda d, L: (ring(d, 64, 64, 34), dot(d, 64, 64, 11), [L(a, b) for a, b in (((64, 12), (64, 38)), ((64, 90), (64, 116)), ((12, 64), (38, 64)), ((90, 64), (116, 64)))]))
mark("rally", lambda d, L: (L((36, 14), (36, 116)), fill(d, (36, 16), (104, 38), (36, 62))))
mark("danger", lambda d, L: (L((64, 16), (114, 106), (14, 106), c=True), L((64, 46), (64, 74)), dot(d, 64, 90, 6)))
mark("mines", lambda d, L: (dot(d, 64, 64, 28), [L((64+26*np.cos(a), 64+26*np.sin(a)), (64+48*np.cos(a), 64+48*np.sin(a))) for a in np.arange(8)*np.pi/4]))
mark("medical", lambda d, L: (fill(d, *rect(48, 16, 80, 112)), fill(d, *rect(16, 48, 112, 80))))
mark("supply", lambda d, L: (L((20, 40), (64, 18), (108, 40), (108, 90), (64, 112), (20, 90), c=True), L((20, 40), (64, 62), (108, 40)), L((64, 62), (64, 112))))
mark("landing", lambda d, L: (ring(d, 64, 64, 48), L((48, 40), (48, 88)), L((80, 40), (80, 88)), L((48, 64), (80, 64))))
mark("observe", lambda d, L: (L((12, 64), (38, 38), (90, 38), (116, 64), (90, 90), (38, 90), c=True), dot(d, 64, 64, 14)))

# --- walking display ---------------------------------------------------------------------------------
im, d = canvas(512, 512); d.ellipse((8*S, 8*S, 504*S, 504*S), fill=SCREEN[:3] + (165,), outline=HOLO, width=7*S)
for r in (165, 83): d.ellipse(((256-r)*S, (256-r)*S, (256+r)*S, (256+r)*S), outline=LINE[:3] + (190,), width=2*S)
cone = Image.new("RGBA", im.size, CLEAR); ImageDraw.Draw(cone).pieslice((14*S, 14*S, 498*S, 498*S), -125, -55, fill=HOLO[:3] + (34,)); im = Image.alpha_composite(im, cone); save(im, "tracker_ca", 512, 512)
im, d = canvas(1024, 128); pts = [(x, 14+92*((x-512)/500)**2) for x in range(12, 1013, 10)]; line(d, pts, HOLO[:3]+(200,), 3); save(im, "compass_ca", 1024, 128)
# --- walking display in thin lines. White: the game colours them ---
k = 1024/60  # the health part is 60 x 8 units, the bar in it 42 x 3.6
def U(*p): return [(x*k, y*k) for x, y in p]
im, d = canvas(1024, 137); d.rounded_rectangle((8*k*S, 1.2*k*S, 52*k*S, 5.6*k*S), radius=.7*k*S, fill=(12, 14, 15, 110), outline=(255, 255, 255, 190), width=int(2.2*S))
for i in range(1, 4): x = 9+42*i/4; line(d, U((x, 5.6), (x, 6.3)), W[:3]+(150,), 1.8)
im.resize((1024, 128), Image.LANCZOS).save(f"{OUT}/bar_frame_ca.png")
for name, w in (("bar_fill", 64), ("bar_left", 32), ("bar_right", 32)): save(canvas(w, 64, W)[0], name + "_ca", w, 64)
# message panel, 44 x 17 units
k = 1024/44; box = (.4*k*S, .4*k*S, 43.6*k*S, 16.6*k*S)
im, d = canvas(1024, 396); d.rounded_rectangle(box, radius=.7*k*S, fill=W); im.resize((1024, 512), Image.LANCZOS).save(f"{OUT}/call_fill_ca.png")
im, d = canvas(1024, 396); d.rounded_rectangle(box, radius=.7*k*S, outline=W[:3]+(150,), width=2*S); d.rectangle((.4*k*S, 1.2*k*S, .95*k*S, 15.8*k*S), fill=W); im.resize((1024, 512), Image.LANCZOS).save(f"{OUT}/call_line_ca.png")
# one round, and a hand grenade
im, d = canvas(32, 64); d.polygon(P([(7, 60), (7, 24), (10, 12), (16, 4), (22, 12), (25, 24), (25, 60)]), fill=W); save(im, "round_ca", 32, 64)
im, d = canvas(128, 128); d.ellipse((30*S, 42*S, 90*S, 120*S), outline=W, width=6*S); line(d, [(34, 68), (86, 68)], W, 4); line(d, [(33, 94), (87, 94)], W, 4); line(d, [(60, 45), (60, 117)], W, 4)
d.rectangle((48*S, 26*S, 72*S, 42*S), fill=W); line(d, [(50, 18), (82, 18), (102, 40), (102, 74)], W, 6); d.ellipse((24*S, 12*S, 46*S, 34*S), outline=W, width=4*S); save(im, "grenade_ca", 128, 128)
im, d = canvas(2048//2, 1024//2); w, h = 1024, 512
edge = [(30, 70), (75, 26), (300, 9), (724, 9), (949, 26), (994, 70), (1012, 230), (1004, 400), (960, 470), (860, 494), (720, 500), (670, 488), (354, 488), (304, 500), (164, 494), (64, 470), (20, 400), (12, 230)]
line(d, edge, HOLO[:3] + (90,), 1.6, True); save(im, "visor_ca", 1024, 512)
im, d = canvas(64, 64); d.rectangle((7*S, 6*S, 57*S, 58*S), fill=W); save(im, "health_ca", 64, 64)

# --- app and tool icons: solid shapes, white, tinted in game ---------------------------------------------------------
N = (255, 255, 255, 0)   # cuts a hole
def icon(name, draw, app=None):
    """draw(d, L, R, C): L line, R rounded box, C disc. app: the colour of its tile on the home screen."""
    im, d = canvas(128, 128)
    L = lambda *p, c=False, w=9, f=W: line(d, list(p), f, w, c)
    R = lambda x0, y0, x1, y1, r=8, f=W: d.rounded_rectangle((x0*S, y0*S, x1*S, y1*S), radius=r*S, fill=f)
    C = lambda x, y, r, f=W: d.ellipse(((x-r)*S, (y-r)*S, (x+r)*S, (y+r)*S), fill=f)
    draw(d, L, R, C); save(im, f"icon_{name}_ca", 256, 256)
    if app: tile(name, im, app)
def tile(name, glyph, colour):
    n = 256; y = np.linspace(1.10, .90, n*S)[:, None]; c = np.array(rgb(colour)[:3])[None]; a = np.zeros((n*S, n*S, 4), "uint8"); a[..., :3] = np.clip(y*c, 0, 255)[:, None]; m = Image.new("L", (n*S, n*S), 0); ImageDraw.Draw(m).rounded_rectangle((2*S, 2*S, (n-2)*S, (n-2)*S), radius=56*S, fill=255); a[..., 3] = np.asarray(m)
    im = Image.fromarray(a); g = glyph.resize((156*S, 156*S), Image.LANCZOS); im.alpha_composite(g, (50*S, 50*S)); im.resize((n, n), Image.LANCZOS).save(f"{OUT}/app_{name}_ca.png")
MAPS, PEOPLE, COMMAND, SENSE, MACHINES, SYSTEM = "#2f6592", "#3b7a58", "#a87429", "#2c7375", "#5b6673", "#4b5058"
def poly(d, *p, f=W, r=3): d.polygon(P(list(p)), fill=f); line(d, list(p), f, 2*r, True)
icon("comms", lambda d, L, R, C: (R(12, 20, 116, 88, 16), poly(d, (34, 84), (62, 84), (36, 108)), L((36, 45), (92, 45), f=N, w=8), L((36, 64), (74, 64), f=N, w=8)), PEOPLE)
icon("cameras", lambda d, L, R, C: (R(10, 32, 82, 96, 13), poly(d, (92, 58), (114, 42), (114, 86), (92, 70), r=4)), SENSE)
icon("photos", lambda d, L, R, C: (poly(d, (44, 34), (52, 22), (76, 22), (84, 34), r=5), R(10, 32, 118, 106, 14), C(64, 69, 25, N), C(64, 69, 16)), SENSE)
icon("reports", lambda d, L, R, C: (R(24, 12, 104, 116, 12), L((42, 42), (86, 42), f=N, w=8), L((42, 64), (86, 64), f=N, w=8), L((42, 86), (70, 86), f=N, w=8)), COMMAND)
icon("radio", lambda d, L, R, C: (R(36, 38, 92, 118, 11), L((48, 42), (48, 12), w=10), R(48, 50, 80, 68, 4, N), C(64, 92, 13, N), C(64, 92, 6)), PEOPLE)
icon("callsign", lambda d, L, R, C: (R(10, 26, 118, 102, 13), C(42, 55, 12, N), d.pieslice((22*S, 72*S, 62*S, 112*S), 180, 360, fill=N), L((76, 54), (100, 54), f=N, w=8), L((76, 74), (94, 74), f=N, w=8)))
im, d = canvas(512, 512)
for r0, cl in ((255.4, (20, 22, 23, 255)), (252.5, (62, 66, 67, 255)), (249, (40, 43, 44, 255)), (219.5, (16, 18, 19, 255))): d.ellipse([(256-r0)*S, (256-r0)*S, (256+r0)*S, (256+r0)*S], fill=cl)
for a in range(0, 360, 10):
    if a: c, s_ = math.sin(math.radians(a)), -math.cos(math.radians(a)); k = 246 if a % 90 == 0 else 242 if a % 30 == 0 else 233; line(d, [(256+c*225, 256+s_*225), (256+c*k, 256+s_*k)], (222, 226, 224, 255 if a % 30 == 0 else 150), 3.4 if a % 30 == 0 else 2)
d.ellipse([(256-215)*S, (256-215)*S, (256+215)*S, (256+215)*S], fill=(0, 0, 0, 0)); save(im, "dial_ca", 1024, 1024)
icon("flight", lambda d, L, R, C: (poly(d, (60, 14), (68, 14), (71, 44), (116, 74), (116, 84), (71, 72), (68, 98), (84, 108), (84, 114), (64, 109), (44, 114), (44, 108), (60, 98), (57, 72), (12, 84), (12, 74), (57, 44), r=2)), MAPS)
icon("posts", lambda d, L, R, C: (R(10, 20, 118, 90, 12), R(20, 30, 108, 80, 5, N), poly(d, (32, 70), (54, 46), (70, 62), (82, 50), (96, 70), r=2), L((64, 90), (64, 108), w=12), L((42, 110), (86, 110), w=9)), PEOPLE)
icon("settings", lambda d, L, R, C: ([poly(d, *[(64+x*math.cos(a)-y*math.sin(a), 64+x*math.sin(a)+y*math.cos(a)) for x, y in ((30, -13), (52, -9), (52, 9), (30, 13))], r=3) for a in np.arange(8)*np.pi/4], C(64, 64, 40), C(64, 64, 17, N)), SYSTEM)
icon("center", lambda d, L, R, C: (C(64, 64, 38), C(64, 64, 28, N), C(64, 64, 12), L((64, 12), (64, 30)), L((64, 98), (64, 116)), L((12, 64), (30, 64)), L((98, 64), (116, 64))))
icon("order", lambda d, L, R, C: (L((26, 102), (98, 30), w=12), L((54, 26), (102, 26), (102, 74), w=12)))
icon("contact", lambda d, L, R, C: (poly(d, (64, 16), (112, 64), (64, 112), (16, 64), r=5), L((64, 42), (64, 68), f=N, w=10), C(64, 86, 6, N)))
icon("draw", lambda d, L, R, C: (poly(d, (24, 104), (30, 78), (74, 34), (94, 54), (50, 98), r=4), poly(d, (84, 24), (92, 16), (112, 36), (104, 44), r=3)))
icon("marker", lambda d, L, R, C: (C(64, 48, 36), poly(d, (31, 62), (97, 62), (64, 115), r=1), C(64, 48, 14, N)))
icon("vehicles", lambda d, L, R, C: (poly(d, (12, 82), (12, 60), (32, 54), (46, 32), (86, 32), (100, 54), (116, 60), (116, 82), r=5), poly(d, (46, 52), (54, 40), (62, 40), (62, 52), f=N, r=1), poly(d, (71, 40), (81, 40), (88, 52), (71, 52), f=N, r=1), C(36, 86, 18, N), C(36, 86, 12), C(92, 86, 18, N), C(92, 86, 12)), MACHINES)
icon("timers", lambda d, L, R, C: (R(50, 8, 78, 19, 4), L((64, 14), (64, 34), w=10), L((97, 34), (103, 28), w=11), C(64, 72, 45), L((64, 72), (64, 46), f=N, w=9), L((64, 72), (82, 82), f=N, w=9)), COMMAND)
icon("drones", lambda d, L, R, C: (L((32, 32), (96, 96), w=11), L((96, 32), (32, 96), w=11), [(C(x, y, 23), C(x, y, 13, N), C(x, y, 6)) for x in (29, 99) for y in (29, 99)], R(46, 46, 82, 82, 9)), MACHINES)
icon("sensors", lambda d, L, R, C: (C(64, 92, 13), [d.arc(((64-r)*S, (92-r)*S, (64+r)*S, (92+r)*S), 218, 322, fill=W, width=11*S) for r in (36, 60, 84)]), SENSE)
icon("campaign", lambda d, L, R, C: (poly(d, (64, 14), (108, 30), (108, 66), (90, 94), (64, 112), (38, 94), (20, 66), (20, 30), r=4), L((44, 60), (59, 75), (86, 47), f=N, w=11)), COMMAND)
icon("quick", lambda d, L, R, C: (poly(d, (14, 36), (42, 24), (42, 92), (14, 104), r=4), poly(d, (54, 24), (74, 36), (74, 104), (54, 92), r=4), poly(d, (86, 36), (114, 24), (114, 92), (86, 104), r=4)), MAPS)
icon("layout", lambda d, L, R, C: (R(12, 16, 58, 60, 9), R(70, 16, 116, 44, 9), R(70, 56, 116, 112, 9), R(12, 72, 58, 112, 9)), SYSTEM)
icon("ping", lambda d, L, R, C: (C(64, 64, 50), C(64, 64, 39, N), C(64, 64, 20)))
icon("back", lambda d, L, R, C: L((78, 24), (38, 64), (78, 104), w=13))
icon("close", lambda d, L, R, C: (L((32, 32), (96, 96), w=13), L((96, 32), (32, 96), w=13)))
icon("apps", lambda d, L, R, C: [R(x, y, x+22, y+22, 6) for x in (18, 53, 88) for y in (18, 53, 88)])
tile("holocom", Image.open(os.path.join(HERE, "logo", "logo_holocom_ca.png")).convert("RGBA").resize((128*S, 128*S), Image.LANCZOS), MAPS)
im, d = canvas(64, 64); d.ellipse((2*S, 2*S, 62*S, 62*S), fill=W); save(im, "badge_ca", 64, 64)

# --- the start-up: the Lodestar logo from its original outlines, large, in brushed steel -------------------------------
def big_logo():
    q = 8; n = 2048; H = [[tuple(map(float, p.split())) for p in re.split("L|M", part.strip(" MZ")) if p.strip()] for part in open(f"{HERE}/src/logo_lodestar.path").read().split("Z") if part.strip()]
    big = n*2; k = big/256; out = np.zeros((big, big, 4), "float32"); rng = np.random.default_rng(4); yy = np.linspace(0, 1, big)[:, None]
    grain = np.asarray(Image.fromarray((rng.random((big, big//64))*255).astype("uint8")).resize((big, big), Image.BICUBIC)).astype("float32")/255-.5
    for part in H:
        m = Image.new("L", (big, big), 0); ImageDraw.Draw(m).polygon([(x*k, y*k) for x, y in part], fill=255); cx, cy = np.mean(part, 0); gold = abs(cx-128) < 2 and abs(cy-128) < 2
        a = np.asarray(m).astype("float32")/255; light = 1.0 if cx+cy < 255 else .86 if abs(cx-cy) > 40 and cx > cy else .74   # each plate is one flat face, lit from the top left
        if cx < cy and cx+cy >= 255 and not gold: light = .80
        base = np.array((222, 166, 74) if gold else (226, 230, 232), "float32"); tone = (light if not gold else 1)*(1.03-.14*yy)+grain*.022
        soft = Image.fromarray((a*255).astype("uint8")); inner = np.asarray(soft.filter(ImageFilter.MinFilter(9)).filter(ImageFilter.MinFilter(9))).astype("float32")/255; edge = a-inner   # a machined edge
        up = np.roll(a, 14, 0); tone = tone*np.where(edge > .5, np.where(up < .5, 1.12, .82), 1); col = np.clip(base*tone[..., None], 0, 255); out = np.where(a[..., None] > 0, np.dstack([col, a*255]), out)
    # keep the colour under the soft edge, so no dark rim shows
    im = Image.fromarray(out.astype("uint8")); al = im.split()[3].resize((n, n), Image.LANCZOS); pre = np.asarray(im).astype("float32"); w = pre[..., 3:]/255; f = lambda c: np.asarray(Image.fromarray(c).resize((n, n), Image.BOX)); den = f(w[..., 0]); rgb_ = np.dstack([f(pre[..., i]*w[..., 0])/np.maximum(den, 1e-3) for i in range(3)]); rgb_[den < 1e-3] = 200
    Image.fromarray(np.dstack([np.clip(rgb_, 0, 255), np.asarray(al)]).astype("uint8")).save(f"{OUT}/start_logo_ca.png")
big_logo()
# the name in the logo's own letters, 1040 x 117 units
k = 2048/1070; ss = 3; im = Image.new("RGBA", (2048*ss, 256*ss), CLEAR); d = ImageDraw.Draw(im)
def stroke(p, close=False):
    p = [((x+14)*k*ss, (y+8)*k*ss) for x, y in p]; w = 21*k*ss
    if close: p = p+p[:2]
    d.line(p, fill=W, width=round(w))
    for i in range(1, len(p)-1):   # pointed joints
        (ax, ay), (bx, by), (cx, cy) = p[i-1:i+2]; u = np.array([bx-ax, by-ay]); v = np.array([cx-bx, cy-by]); u, v = u/np.hypot(*u), v/np.hypot(*v); s_ = np.sign(u[0]*v[1]-u[1]*v[0]); n1, n2 = np.array([u[1], -u[0]])*s_, np.array([v[1], -v[0]])*s_; b_ = np.array([bx, by]); t = (n1+n2)/(1+n1@n2); d.polygon([tuple(b_), tuple(b_+n1*w/2), tuple(b_+t*w/2), tuple(b_+n2*w/2)], fill=W)
for close, pts in json.load(open(f"{HERE}/src/logo_lodestar_word.json")): stroke(pts, close)
im.resize((2048, 256), Image.LANCZOS).save(f"{OUT}/start_name_ca.png")

f = ImageFont.truetype(f"{HERE}/src/B612-Bold.ttf", 42*S)
# the big words of the start-up
for t, n, w, anchor in (("United Nations Space Command", "owner", 1024, "mm"), ("Grand Army of the Republic", "republic", 1024, "mm"), ("Imperial Army", "empire", 1024, "mm"), ("Rebel Alliance", "rebel", 1024, "mm"), ("Separatist Droid Army", "cis", 1024, "mm"), ("Lodestar system", "system", 1024, "mm"), ("Lodestar system", "system_left", 1024, "lm"), ("Identity verification", "login", 1024, "lm"), ("Command post verification", "post", 1024, "lm"), ("System online", "online", 512, "rm")):
    im, d = canvas(w, 64); d.text(({"l": 2, "m": w/2, "r": w-2}[anchor[0]]*S, 32*S), t.upper(), font=f, fill=W, anchor=anchor)
    if d.textlength(t.upper(), font=f) > (w-4)*S: raise SystemExit("title too wide: " + t)
    save(im, "boot_" + n + "_ca", 2*w, 128)
# the glow of the lit screen, and a soldier in a helmet for the identity panel
y_, x_ = np.mgrid[-1:1:256j, -1:1:256j]; a_ = np.clip(1-np.hypot(x_, y_)/1.15, 0, 1)**1.3
Image.fromarray(np.dstack([np.full((256, 256, 3), 255, "uint8"), (a_*255).astype("uint8")])).save(f"{OUT}/boot_glow_ca.png")
im, d = canvas(256, 256); P = lambda *q: [(x*S, y*S) for x, y in q]
d.polygon(P((30, 256), (38, 212), (58, 190), (96, 176), (128, 194), (160, 176), (198, 190), (218, 212), (226, 256)), fill=W)
d.polygon(P((78, 100), (84, 66), (104, 46), (128, 40), (152, 46), (172, 66), (178, 100), (172, 140), (152, 164), (104, 164), (84, 140)), fill=W)
d.polygon(P((90, 92), (166, 92), (160, 122), (138, 130), (118, 130), (96, 122)), fill=(0, 0, 0, 0)); d.rectangle((*[120*S, 140*S], *[136*S, 146*S]), fill=(0, 0, 0, 0))
save(im, "boot_person_ca", 256, 256)
# --- sounds: short, soft tones ------------------------------------------------------------------------------
def tone(name, notes, vol=.32, rate=44100):
    out = np.zeros(int(rate*(max(t+l for t, l, _ in notes)+.05)))
    for t, l, hz in notes:
        n = int(rate*l); x = np.arange(n)/rate; env = np.minimum(1, x/.006)*np.exp(-x*5/l)
        i = int(t*rate); out[i:i+n] += env*(np.sin(2*np.pi*hz*x)+.25*np.sin(4*np.pi*hz*x)+.08*np.sin(6*np.pi*hz*x))
    out = (out/np.abs(out).max()*vol*32767).astype("<i2")
    with wave.open(f"{SND}/{name}.wav", "wb") as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(rate); w.writeframes(out.tobytes())
tone("message", [(0, .22, 880), (.09, .3, 1320)]); tone("order", [(0, .2, 523), (.13, .2, 659), (.26, .45, 784)], .42)
tone("threat", [(0, .24, 440), (.26, .24, 587), (.52, .4, 440)], .36); tone("timer", [(0, .12, 1047), (.14, .12, 1047), (.28, .5, 1568)], .36); tone("sensor", [(0, .1, 1175), (.14, .1, 1175), (.34, .1, 1175), (.48, .16, 1175)], .32)
tone("call", [(0, .16, 880), (.2, .16, 1175), (.7, .16, 880), (.9, .16, 1175)], .3); tone("call_on", [(0, .5, 220), (.12, .5, 440), (.26, .6, 880)], .3); tone("call_off", [(0, .2, 880), (.12, .3, 440), (.26, .4, 220)], .28)
tone("contact", [(0, .16, 740), (.18, .3, 554)], .38); tone("accept", [(0, .12, 988), (.08, .22, 1480)], .28); tone("click", [(0, .05, 1200)], .12)

# start-up: a low hum that rises, then two short answers
tone("boot", [(0, 1.1, 110), (.05, 1.0, 165), (.35, .8, 220), (.6, .6, 440)], .22); tone("boot_online", [(0, .14, 660), (.1, .3, 990)], .2); tone("boot_granted", [(0, .12, 784), (.09, .14, 988), (.18, .4, 1318)], .24)
