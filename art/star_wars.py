"""The map symbols for vehicles of Star Wars mods: our own drawings, seen from above, nose up. Used by build_art.py.
White and greys, because the game tints them. Run alone for a contact sheet: python3 art/star_wars.py sheet.png"""
import math, os, sys
from PIL import Image, ImageDraw
S = 8; DK = (12, 14, 15, 255); A, B, C, D = [(v, v, v, 255) for v in (255, 212, 160, 58)]   # hull, panel, deep panel, glass
def el(x, y, rx, ry=None, a0=0, a1=360, n=40): ry = ry or rx; return [(x+rx*math.cos(math.radians(a0+(a1-a0)*i/n)), y+ry*math.sin(math.radians(a0+(a1-a0)*i/n))) for i in range(n+(a1-a0 < 360))]
def box(x0, y0, x1, y1, r=0):
    if not r: return [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]
    return el(x1-r, y0+r, r, r, -90, 0, 6)+el(x1-r, y1-r, r, r, 0, 90, 6)+el(x0+r, y1-r, r, r, 90, 180, 6)+el(x0+r, y0+r, r, r, 180, 270, 6)
def mid(*pts): return [(x, y) for x, y in pts]+[(-x, y) for x, y in reversed(pts)]      # right outline from nose to tail, closed on the left
def draw(layers, rim=3.3, thin=1.5):
    """layers: (colour, outline, mirrored). x is measured from the middle line."""
    im = Image.new("RGBA", (128*S, 128*S), (255, 255, 255, 0)); d = ImageDraw.Draw(im); every = []
    for col, pts, mirror in layers:
        every.append((col, pts))
        if mirror: every.append((col, [(-x, y) for x, y in pts]))
    def path(p, w, close=True):
        q = [((64+x)*S, y*S) for x, y in p]; q += q[:1] if close else []; d.line(q, fill=DK, width=round(w*S), joint="curve")
        for x, y in q: r = w*S/2; d.ellipse((x-r, y-r, x+r, y+r), fill=DK)
    for col, p in every:
        if col: path(p, rim*2)
    for col, p in every:
        if col: d.polygon([((64+x)*S, y*S) for x, y in p], fill=col); path(p, thin)
        else: path(p, 2.0, False)
    return im.resize((256, 256), Image.LANCZOS)
M, O = True, False
WHEEL = lambda y, x0=17, x1=29, h=8: (B, box(x0, y-h, x1, y+h, 2), M)
V = {
# The first five follow screenshots of the 3AS vehicles from above (Stijn, 2027-01-01). The rest are from memory.
# LAAT/i: bubble cockpits in a row, gun pods beside them, two long engines, straight wings with a ball turret near each tip, no tail
"laat": [(A, [(10, 67), (57, 67), (60, 70), (60, 84), (57, 87), (12, 95)], M), (B, [(12, 71), (33, 69), (30, 75), (30, 85), (12, 89)], M), (C, box(56, 68, 60, 86, 1), M), (A, el(49, 76, 6, 7), M), (D, el(49, 74, 4), M), (B, box(16, 93, 22, 112, 1), M), (B, box(8, 34, 15, 56, 2), M), (A, mid((0, 14), (4, 15), (8, 25), (10, 36), (11, 50), (11, 110), (0, 111)), O), (B, box(5.5, 42, 12, 112, 3), M), (C, box(5.5, 100, 12, 106), M), (D, el(0, 23, 3.8, 6), O), (D, el(0, 37, 3.8, 6), O), *[(None, [(x, 78), (x, 92)], O) for x in (-3, 0, 3)], (D, box(-4, 100, 4, 109, 1), O)],
# LAAT/C, its carrier: the same head on a thin open spine, plain wings, short thick engines at the back
"laatc": [(A, [(8, 62), (57, 62), (60, 65), (60, 81), (57, 84), (12, 90)], M), (B, [(14, 65), (30, 64), (27, 71), (27, 83), (14, 86)], M), (C, box(56, 63, 60, 83, 1), M), (C, box(5, 38, 8, 47, 1), M), (B, mid((0, 30), (5, 32), (5, 60), (7, 70), (7, 102), (0, 103)), O), (A, mid((0, 12), (5, 13), (9, 22), (11, 36), (6, 39), (0, 39)), O), (D, el(0, 21, 4, 6), O), (D, el(0, 33, 3.6, 4), O), (A, box(6.5, 60, 15, 102, 4), M), (C, box(6.5, 67, 15, 72), M), (C, box(6.5, 84, 15, 88), M), (A, box(-6, 72, 6, 90, 2), O), (D, box(-4, 76, -1, 85, 0), M), (None, [(-5, 46), (5, 46)], O), (None, [(-5, 54), (5, 54)], O)],
# LAS: a dark round canopy, fins that sweep back from the nose, a thin tail with two short wings
"las": [(C, [(4, 84), (26, 100), (20, 110), (4, 114)], M), (A, [(7, 62), (34, 80), (40, 101), (34, 104), (8, 88)], M), (A, mid((0, 36), (15, 38), (15, 52), (10, 64), (7, 92), (6, 104), (0, 104)), O), (B, [(8, 8), (17, 16), (36, 48), (35, 55), (20, 43), (12, 40)], M), (D, mid((0, 6), (8, 7), (14, 17), (15, 36), (0, 40)), O), (C, box(-9, 43, 9, 51, 1), O), (B, box(-5.5, 90, 5.5, 104, 1), O), (D, box(-5.5, 104, 5.5, 121, 2), O), (None, [(0, 56), (0, 88)], O), (None, [(4, 10), (6, 36)], M)],
# Nu and Rho shuttles: the cockpit out in front on a neck, two big side hulls with guns, wings folded along them
"rho": [(C, box(20, 24, 23, 40, 1), M), (A, [(9, 36), (27, 38), (28, 108), (9, 112)], M), (B, [(9, 36), (27, 38), (27, 46), (9, 45)], M), *[(C, box(13, y, 23, y+7, 1), M) for y in (66, 76, 86)], (A, [(27, 50), (32, 50), (38, 78), (39, 100), (30, 124), (24, 118), (22, 96), (29, 74)], M), (C, [(29, 74), (31, 80), (28, 97), (30, 124), (24, 118), (22, 96)], M), (A, box(-9, 38, 9, 114, 2), O), (B, box(-9, 38, 9, 52, 1), O), (C, box(-2, 54, 2, 112, 1), O), (B, el(10, 19, 4, 6), M), (A, mid((0, 4), (6, 5), (9, 14), (10, 26), (7, 32), (6, 41), (0, 41)), O), (D, mid((0, 7), (4, 8), (5, 18), (0, 20)), O)],
# droid gunship: a wide flat shell, sensor eyes in front, guns under stub wings
"hmp": [(B, [(34, 50), (56, 58), (60, 66), (58, 76), (34, 80)], M), (B, box(51, 42, 55, 74, 1), M), (A, mid((0, 18), (16, 20), (30, 29), (38, 44), (40, 62), (35, 82), (22, 98), (10, 106), (0, 107)), O), (B, mid((0, 30), (14, 33), (22, 46), (22, 70), (12, 88), (0, 92)), O), (D, el(10, 24, 4, 3), M), (C, el(0, 58, 11), O), (None, [(23, 30), (30, 52), (28, 82)], M)],
# Lambda and other shuttles: a long flat nose, a tall fin and two wide wings that sweep back
"lambda": [(B, [(9, 50), (22, 54), (56, 102), (54, 112), (40, 110), (10, 92)], M), (A, mid((0, 5), (6, 7), (9, 16), (9, 30), (14, 40), (14, 98), (9, 106), (0, 106)), O), (D, mid((0, 9), (5, 11), (6, 18), (0, 19)), O), (C, box(-2, 40, 2, 120, 1), O), (C, box(6, 86, 12, 104, 2), M), (None, [(22, 66), (46, 104)], M)],
"tie": [(B, [(12, 54), (52, 60), (52, 68), (12, 74)], M), (A, box(50, 10, 56, 118, 2), M), (A, el(0, 64, 20), O), (D, el(0, 52, 9, 6), O), (C, el(0, 69, 7), O), (None, [(50, 44), (56, 44)], M), (None, [(50, 84), (56, 84)], M)],
# vulture droid: a small head between two pairs of long blades
"vulture": [(A, [(17, 44), (24, 32), (34, 8), (37, 8), (40, 34), (40, 62), (36, 92), (31, 120), (28, 120), (24, 92), (17, 78)], M), (B, [(40, 30), (44, 10), (47, 10), (52, 40), (51, 70), (44, 104), (40, 108), (41, 70)], M), (B, mid((8, 50), (18, 50), (18, 74), (8, 76)), O), (A, mid((0, 32), (7, 36), (10, 48), (10, 72), (5, 86), (0, 88)), O), (D, el(4, 43, 2, 4), M), (C, el(0, 64, 5), O)],
# tri-fighter: a round body with curved arms that reach forward
"trifighter": [(A, [(12, 74), (30, 76), (41, 62), (42, 42), (34, 16), (37, 10), (52, 36), (54, 62), (44, 86), (22, 98), (8, 94)], M), (A, el(0, 72, 20), O), (C, el(0, 72, 11), O), (D, el(0, 64, 5), O), (B, box(-3, 20, 3, 58, 2), O), (B, mid((7, 92), (9, 108), (4, 114)), O)],
# ARC-170: very wide wings with huge cannons at the tips, two fat engines, long tail
"arc170": [(A, [(10, 58), (24, 56), (58, 66), (58, 80), (24, 84), (10, 82)], M), (C, box(53, 26, 57, 92, 1), M), (B, box(51, 62, 60, 86, 2), M), (A, mid((0, 6), (5, 8), (8, 20), (10, 50), (9, 84), (5, 104), (4, 120), (0, 121)), O), (B, box(11, 46, 22, 94, 4), M), (D, box(13, 44, 20, 50, 2), M), (D, box(-4, 30, 4, 54, 3), O), (D, el(0, 99, 3, 5), O), (None, [(34, 62), (34, 82)], M)],
# X-wing: a long thin nose, wings far back, long guns at the tips
"xwing": [(A, [(8, 76), (54, 82), (54, 96), (8, 102)], M), (C, box(53, 40, 57, 100, 1), M), (A, mid((0, 3), (4, 5), (6, 24), (9, 62), (9, 108), (5, 112), (0, 112)), O), (B, box(10, 74, 21, 116, 4), M), (D, box(12, 72, 19, 78, 2), M), (D, mid((0, 56), (4, 60), (5, 74), (0, 76)), O), (C, el(0, 84, 4), O), (None, [(0, 8), (0, 50)], O)],
# Y-wing: a wide cockpit on a neck, a cross beam and two long engines
"ywing": [(B, box(-44, 74, 44, 86, 2), O), (B, mid((7, 40), (8, 100), (0, 104)), O), (A, box(34, 44, 47, 92, 6), M), (B, [(36, 92), (45, 92), (43, 122), (38, 122)], M), (C, el(40.5, 52, 5, 7), M), (A, mid((0, 5), (9, 7), (17, 20), (19, 32), (12, 44), (0, 46)), O), (D, mid((0, 18), (6, 20), (7, 32), (0, 34)), O), (C, el(0, 54, 4), O), (None, [(4, 62), (4, 98)], M)],
# Delta-7: a pure arrowhead
"delta7": [(A, mid((0, 4), (4, 14), (34, 98), (35, 108), (28, 112), (14, 104), (10, 116), (0, 116)), O), (D, mid((0, 62), (6, 68), (7, 84), (0, 88)), O), (C, mid((9, 92), (9, 108), (0, 108)), O), (None, [(4, 30), (22, 98)], M), (B, el(-16, 82, 4.5), O)],
# Eta-2: two long prongs in front of a round cockpit
"eta2": [(A, [(4, 52), (10, 10), (15, 8), (20, 40), (24, 78), (22, 100), (8, 104)], M), (B, [(24, 62), (36, 52), (38, 104), (30, 108), (22, 92)], M), (B, mid((8, 46), (12, 104), (6, 112), (0, 112)), O), (A, el(0, 70, 14), O), (D, el(0, 67, 9), O)],
# V-wing: a narrow wedge with a wing blade on each side
"vwing": [(B, [(8, 70), (30, 76), (30, 88), (8, 92)], M), (A, [(28, 48), (34, 40), (38, 60), (38, 104), (33, 118), (28, 100)], M), (A, mid((0, 4), (4, 8), (11, 62), (13, 98), (8, 110), (0, 110)), O), (D, mid((0, 50), (5, 56), (6, 72), (0, 76)), O), (C, el(0, 86, 4), O), (None, [(4, 24), (4, 46)], M)],
# V-19: a short body, wings that reach forward
"v19": [(A, [(10, 60), (30, 62), (56, 40), (58, 52), (48, 86), (12, 96)], M), (C, box(53, 20, 57, 62, 1), M), (A, mid((0, 14), (7, 18), (12, 40), (13, 92), (8, 106), (0, 108)), O), (D, mid((0, 30), (6, 34), (7, 50), (0, 54)), O), (C, box(4, 88, 11, 110, 2), M), (None, [(22, 74), (46, 62)], M)],
# snowspeeder: a flat wedge, two long guns, split at the back
"snowspeeder": [(C, box(30, 22, 34, 78, 1), M), (A, mid((0, 18), (12, 20), (22, 34), (38, 62), (42, 84), (40, 104), (18, 110), (12, 92), (0, 90)), O), (D, mid((0, 30), (9, 33), (12, 50), (10, 62), (0, 64)), O), (B, box(20, 74, 36, 100, 3), M), (None, [(0, 30), (0, 64)], O), (None, [(-11, 46), (11, 46)], O)],
# BARC speeder: two long prongs, a wide nose, the seat far back
"barc": [(B, box(5, 5, 9, 52, 1), M), (A, [(4, 34), (16, 32), (21, 42), (18, 56), (8, 62)], M), (B, [(-24, 62), (24, 62), (25, 67), (-25, 67)], O), (A, mid((0, 24), (6, 28), (9, 52), (8, 82), (13, 96), (12, 112), (6, 121), (0, 121)), O), (D, box(-5, 74, 5, 96, 4), O), (C, box(-3, 100, 3, 118, 1), O), (None, [(0, 30), (0, 60)], O)],
# STAP: a droid on a stand with two long guns
"stap": [(C, box(7, 8, 11, 66, 1), M), (A, [(4, 52), (20, 50), (26, 60), (24, 76), (8, 82)], M), (A, mid((0, 32), (5, 36), (8, 60), (9, 86), (5, 108), (0, 110)), O), (B, el(0, 74, 9), O), (D, el(0, 66, 4, 5), O), (None, [(14, 54), (16, 76)], M)],
# AT-TE: two hull halves, six spread legs, the long gun on top, small ball turrets in front
"atte": [(B, [(14, 26), (34, 16), (44, 18), (46, 32), (36, 36), (14, 42)], M), (B, [(14, 58), (40, 54), (48, 58), (48, 72), (40, 76), (14, 72)], M), (B, [(14, 88), (36, 94), (46, 98), (44, 112), (34, 114), (14, 104)], M), (A, mid((0, 14), (12, 16), (19, 26), (20, 58), (15, 64), (20, 70), (20, 106), (13, 116), (0, 117)), O), (D, mid((0, 18), (9, 20), (11, 26), (0, 27)), O), (C, el(20, 28, 4), M), (C, el(19, 104, 4), M), (None, [(-16, 64), (16, 64)], O), (B, box(-10, 56, 10, 88, 4), O), (C, box(-3, 3, 3, 66, 1), O), (C, el(0, 74, 6), O)],
# AT-AT: a head with chin guns on a short neck, a long hull, four feet
"atat": [(B, el(28, 54, 10, 9), M), (B, el(28, 108, 10, 9), M), (C, box(-6, 30, 6, 46), O), (A, mid((14, 42), (20, 48), (22, 60), (22, 108), (16, 119), (0, 119)), O), (C, box(3, 2, 6, 14, .5), M), (C, box(11, 8, 15, 24, 1), M), (A, mid((0, 8), (8, 9), (11, 16), (11, 30), (7, 35), (0, 35)), O), (D, box(-8, 12, 8, 16, 1), O), (None, [(-20, 66), (20, 66)], O), (None, [(-20, 98), (20, 98)], O), (None, [(13, 50), (13, 112)], M)],
# AT-RT: an open walker with one rider and one gun
"atrt": [(B, [(8, 60), (20, 52), (20, 34), (32, 34), (33, 58), (24, 74), (10, 76)], M), (C, box(-3, 10, 3, 50, 1), O), (A, mid((0, 36), (9, 40), (13, 56), (12, 86), (7, 104), (0, 106)), O), (B, el(0, 72, 11, 9), O), (D, el(0, 68, 6), O), (None, [(20, 46), (32, 46)], M)],
# AT-ST: a boxy head with chin guns, a gun on one side and a launcher on the other, narrow legs
"atst": [(B, [(16, 76), (30, 72), (30, 54), (42, 54), (42, 90), (30, 96), (16, 92)], M), (C, box(3, 8, 7, 40, 1), M), (A, mid((0, 26), (13, 28), (21, 42), (22, 82), (14, 96), (0, 97)), O), (D, [(3, 33), (11, 34), (12, 40), (3, 39)], M), (C, box(22, 32, 28, 56, 1), O), (C, box(-33, 42, -22, 58, 2), O), (B, el(0, 66, 9), O), (None, [(-20, 82), (20, 82)], O)],
# AT-AP: a pod with one very long gun, two legs and a third in the middle
"atap": [(B, [(16, 70), (34, 60), (34, 40), (48, 40), (48, 78), (34, 86), (16, 88)], M), (C, box(-4, 2, 4, 52, 1), O), (A, mid((0, 36), (14, 40), (23, 56), (24, 84), (15, 106), (0, 110)), O), (C, box(13, 24, 18, 54, 1), O), (D, box(-18, 46, -8, 58, 2), O), (B, el(0, 78, 10), O), (None, [(-18, 96), (18, 96)], O)],
# dwarf spider droid: a dome, one long gun and four legs
"spider": [(B, [(12, 46), (34, 20), (40, 8), (46, 12), (42, 28), (20, 56)], M), (B, [(12, 88), (34, 108), (40, 121), (46, 117), (42, 102), (20, 76)], M), (C, box(-4, 4, 4, 48, 1), O), (A, el(0, 66, 26), O), (B, el(0, 66, 16), O), (D, el(8, 47, 3.6), M)],
# octuptarra: a big ball on three legs
"octuptarra": [(B, [(-6, 64), (-5, 10), (0, 3), (5, 10), (6, 64)], O), (B, [(8, 62), (48, 96), (54, 106), (44, 106), (2, 74)], M), (A, el(0, 68, 27), O), (B, el(0, 68, 17), O), (D, el(0, 50, 5), O), (D, el(16, 77, 5), M)],
# MTT: a huge round forehead, a long hull
"mtt": [(A, mid((0, 8), (16, 10), (28, 18), (33, 30), (33, 48), (27, 56), (27, 112), (21, 119), (0, 120)), O), (B, mid((0, 14), (13, 16), (22, 24), (25, 36), (0, 40)), O), (D, box(-7, 20, 7, 25, 1), O), (C, box(28, 20, 32, 34, 1), M), (None, [(-27, 56), (27, 56)], O), (None, [(-27, 84), (27, 84)], O), (None, [(14, 56), (14, 116)], M), (C, box(-8, 94, 8, 110, 2), O)],
# troop transports: a sloped cab, a flat hull with a hatch and stepped sides
"hauler": [(B, box(24, 42, 34, 74, 2), M), (B, box(24, 78, 34, 110, 2), M), (A, mid((0, 10), (14, 12), (22, 28), (26, 42), (26, 114), (0, 118)), O), (D, mid((0, 17), (11, 18), (15, 27), (0, 28)), O), (C, box(-12, 50, 12, 84, 3), O), (None, [(0, 50), (0, 84)], O), (None, [(-25, 96), (25, 96)], O)],
# AAT: the wide curved shovel in front, a narrow back, turret with a long gun and a gun on each side
"aat": [(A, [(0, 30), (22, 32), (40, 40), (52, 54), (54, 66), (46, 74), (30, 76), (25, 96), (16, 114), (0, 118), (-16, 114), (-25, 96), (-30, 76), (-46, 74), (-54, 66), (-52, 54), (-40, 40), (-22, 32)], O), (None, [(-46, 66), (-28, 50), (0, 45), (28, 50), (46, 66)], O), (C, box(28, 34, 32, 70, 1), M), (B, el(0, 84, 17, 19), O), (C, box(-3.5, 4, 3.5, 78, 1), O), (D, el(0, 92, 5), O)],
# TX-130 Saber: two broad rounded side hulls around a low cockpit, a gun on each side
"saber": [(A, [(12, 40), (18, 20), (30, 12), (42, 18), (50, 40), (52, 70), (46, 98), (32, 112), (16, 106)], M), (B, mid((0, 36), (14, 38), (17, 60), (17, 98), (10, 112), (0, 113)), O), (C, box(20, 30, 24, 72, 1), M), (D, mid((0, 44), (8, 47), (9, 60), (0, 62)), O), (A, el(0, 82, 11), O), (C, box(-1.8, 62, 1.8, 80, 0), O), (None, [(34, 24), (42, 50), (41, 82), (32, 102)], M)],
# Juggernaut: a very long hull on ten wheels, a cab at each end
"juggernaut": [*[WHEEL(y) for y in (22, 43, 64, 85, 106)], (A, mid((0, 4), (11, 6), (18, 16), (18, 112), (11, 122), (0, 124)), O), (D, box(-9, 9, 9, 14, 1), O), (D, box(-9, 114, 9, 119, 1), O), (B, box(-12, 28, 12, 98, 3), O), (C, el(0, 46, 9), O), (C, box(1, 20, 3.5, 44, 0), M), (B, el(0, 82, 7), O)],
# RX-200: a track on each side in front and one behind, a turret with two guns
"rx200": [(C, box(16, 14, 36, 66, 5), M), (C, box(-12, 84, 12, 121, 5), O), (A, mid((0, 34), (16, 36), (28, 50), (30, 78), (18, 98), (0, 100)), O), *[(None, [(18, y), (34, y)], M) for y in (20, 28)], *[(None, [(-10, y), (10, y)], O) for y in (106, 113)], (C, box(3, 6, 7, 62, 1), M), (B, el(0, 68, 16), O), (D, el(0, 70, 5), O)],
# NR-N99: one giant track down the middle, two small ones on arms
"n99": [(B, [(12, 66), (40, 78), (40, 90), (12, 90)], M), (C, box(34, 60, 48, 110, 4), M), (A, box(-16, 6, 16, 122, 9), O), *[(None, [(-15, y), (15, y)], O) for y in (22, 32, 42, 96, 106)], (B, mid((0, 50), (20, 54), (22, 80), (12, 90), (0, 91)), O), (C, box(22, 34, 26, 66, 1), M), (D, el(0, 64, 6, 4), O)],
}
if __name__ == "__main__":
    im = Image.new("RGB", (8*150, math.ceil(len(V)/8)*205), (70, 80, 60)); d = ImageDraw.Draw(im); tint = Image.new("RGBA", (256, 256), (125, 187, 221, 255))
    from PIL import ImageChops
    for i, (n, l) in enumerate(V.items()):
        p = ImageChops.multiply(draw(l), tint); x, y = i % 8*150, i//8*205
        for size, at in ((140, (x+5, y+4)), (50, (x+50, y+146))): q = p.resize((size, size), Image.LANCZOS); im.paste(q, at, q)
        d.text((x+6, y+190), n, fill=(255, 255, 255))
    im.save(sys.argv[1])
