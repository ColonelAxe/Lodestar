"""The Lodestar equipment as real hardware, in Blender. Needs: pip install bpy. All sizes in millimetres, made to scale.
x to the right, y up, z towards whoever looks at the screen. build_model.py turns this into game models and textures.
Every device is built twice: hi (every screw, groove and letter, baked into the textures) and lo (what the game draws)."""
import math, os
import bpy, bmesh
import numpy as np
from mathutils import Vector, Matrix
HERE = os.path.dirname(os.path.abspath(__file__)); BEVEL = 1.2   # one bevel width for all moulded and machined edges
FONT = None
def srgb(h): return tuple(((int(h[i:i+2], 16)/255)/12.92 if int(h[i:i+2], 16)/255 <= .04045 else ((int(h[i:i+2], 16)/255+.055)/1.055)**2.4) for i in (1, 3, 5))
# name: (colour, metal, roughness, height of the surface grain in mm, size of the grain in mm)
MATS = {
    "polymer": ("#4b4e44", 0, .62, .020, .55),   # glass filled nylon, moulded with a fine texture
    "polymer_dark": ("#2b2d2c", 0, .60, .020, .55),
    "rubber": ("#1d1e1e", 0, .78, .014, .8),     # overmoulded TPU
    "key": ("#262827", 0, .70, .008, .5),        # silicone keys
    "glass": ("#0a0b0c", 0, .10, 0, 1),          # cover glass with a black printed edge
    "steel": ("#8f9294", 1, .36, .002, .3),      # stainless screws
    "black_steel": ("#3a3b3c", 1, .42, .003, .3),
    "alu": ("#55585a", 1, .46, .006, .25),       # bead blasted, hard anodised
    "label": ("#b9bab4", 0, .45, 0, 1),          # printed polyester label
    "ink": ("#1b1c1c", 0, .55, 0, 1),
    "print": ("#c9cbc6", 0, .55, 0, 1),          # white print on keys and housing
    "lens": ("#07080b", 0, .06, 0, 1),
    "gap": ("#0c0c0c", 0, .85, 0, 1),
    "orange": ("#ac3f14", 0, .50, .012, .7),     # powder coat, international orange
    "reflect": ("#c4c6c3", 0, .38, .010, .9),    # retroreflective tape
    "window": ("#3b3c3b", 0, .42, 0, 1),         # HDPE window for infrared
    "webbing": ("#2f322c", 0, .85, .06, .5),       # woven nylon
    "olive": ("#4a4c3c", 0, .64, .020, .55),
    "screen": ("#0d1012", 0, .10, 0, 1),
}
def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True); bpy.context.scene.unit_settings.scale_length = 1
def material(name):
    if name in bpy.data.materials: return bpy.data.materials[name]
    col, metal, rough, h, size = MATS[name]; m = bpy.data.materials.new(name); m.use_nodes = True; n, l = m.node_tree.nodes, m.node_tree.links; n.clear()
    out = n.new("ShaderNodeOutputMaterial"); b = n.new("ShaderNodeBsdfPrincipled"); l.new(b.outputs[0], out.inputs[0]); b.name = "bsdf"
    geo = n.new("ShaderNodeNewGeometry"); c = srgb(col)
    # a slow, faint variation, as handling leaves on any surface. No scratches, no dirt.
    big = n.new("ShaderNodeTexNoise"); big.inputs["Scale"].default_value = .035; big.inputs["Detail"].default_value = 3; l.new(geo.outputs["Position"], big.inputs["Vector"])
    def ramp(a, z):
        r = n.new("ShaderNodeMapRange"); l.new(big.outputs["Fac"], r.inputs["Value"]); r.inputs["From Min"].default_value = .3; r.inputs["From Max"].default_value = .7; r.inputs["To Min"].default_value = a; r.inputs["To Max"].default_value = z; return r.outputs["Result"]
    mul = n.new("ShaderNodeVectorMath"); mul.operation = "SCALE"; mul.inputs[0].default_value = c; l.new(ramp(.94, 1.06), mul.inputs["Scale"]); l.new(mul.outputs[0], b.inputs["Base Color"])
    l.new(ramp(rough-.04, rough+.04), b.inputs["Roughness"]); b.inputs["Metallic"].default_value = metal
    if h:
        g = n.new("ShaderNodeTexNoise"); g.inputs["Scale"].default_value = 1/size; g.inputs["Detail"].default_value = 2; l.new(geo.outputs["Position"], g.inputs["Vector"])
        bu = n.new("ShaderNodeBump"); bu.inputs["Distance"].default_value = h*4; bu.inputs["Strength"].default_value = .6; l.new(g.outputs["Fac"], bu.inputs["Height"]); l.new(bu.outputs[0], b.inputs["Normal"])
    return m

# ---- shapes -------------------------------------------------------------------------------------------
def rr(w, h, r, seg, cx=0, cy=0):
    """a rounded rectangle, counter clockwise"""
    r = max(r, .01); p = []
    for k, (sx, sy) in enumerate(((1, 1), (-1, 1), (-1, -1), (1, -1))):
        for i in range(seg+1): a = math.pi/2*(k+i/seg); p.append((cx+sx*(w/2-r)+r*math.cos(a), cy+sy*(h/2-r)+r*math.sin(a)))
    return p
def ring(r, seg, cx=0, cy=0): return [(cx+r*math.cos(2*math.pi*i/seg), cy+r*math.sin(2*math.pi*i/seg)) for i in range(seg)]
class Mesh:
    def __init__(s): s.v, s.f, s.m = [], [], []
    def loft(s, rings, mat, caps=(1, 1)):
        """rings: lists of 3D points, all as long, stacked from back to front"""
        n = len(rings[0]); base = len(s.v); s.v += [p for r in rings for p in r]
        for k in range(len(rings)-1):
            for i in range(n): j = (i+1) % n; a = base+k*n; s.f.append((a+i, a+j, a+n+j, a+n+i)); s.m.append(mat)
        if caps[0]: s.f.append(tuple(base+i for i in range(n))[::-1]); s.m.append(mat)
        if caps[1]: s.f.append(tuple(base+(len(rings)-1)*n+i for i in range(n))); s.m.append(mat)
        return s
    def move(s, m4, start=0): s.v[start:] = [tuple(m4 @ Vector(p)) for p in s.v[start:]]; return s
    def join(s, o): b = len(s.v); s.v += o.v; s.f += [tuple(b+i for i in f) for f in o.f]; s.m += o.m; return s
    def obj(s, name):
        me = bpy.data.meshes.new(name); names = sorted(set(s.m)); me.from_pydata(s.v, [], s.f)
        for x in names: me.materials.append(material(x))
        for p, x in zip(me.polygons, s.m): p.material_index = names.index(x)
        o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o); b = bmesh.new(); b.from_mesh(me); bmesh.ops.remove_doubles(b, verts=b.verts, dist=.0005); bmesh.ops.recalc_face_normals(b, faces=b.faces); b.to_mesh(me); b.free(); return o
def slab(w, h, r, z0, z1, mat, seg=6, cx=0, cy=0, b=BEVEL, back=True, front=True, bs=2, caps=(1, 1)):
    """a rounded plate with a bevel on its edges"""
    z = lambda p, q: [(x, y, q) for x, y in p]; R = []; arcs = [math.pi/2*i/bs for i in range(bs+1)]
    if back: R += [z(rr(w-2*b*(1-math.sin(a)), h-2*b*(1-math.sin(a)), r-b*(1-math.sin(a)), seg, cx, cy), z0+b*(1-math.cos(a))) for a in arcs]
    else: R += [z(rr(w, h, r, seg, cx, cy), z0)]
    if front: R += [z(rr(w-2*b*(1-math.cos(a)), h-2*b*(1-math.cos(a)), r-b*(1-math.cos(a)), seg, cx, cy), z1-b*(1-math.sin(a))) for a in arcs]
    else: R += [z(rr(w, h, r, seg, cx, cy), z1)]
    return Mesh().loft(R, mat, caps)
def turned(profile, mat, seg=32, caps=(1, 1)):
    """turned on a lathe around z: profile is (radius, z) from back to front"""
    return Mesh().loft([[(x, y, z) for x, y in ring(max(r, .01), seg)] for r, z in profile], mat, caps)
def disc(r, z0, z1, mat, seg=32, b=.4, cx=0, cy=0): return turned([(r, z0), (r, z1-b), (r-b*.3, z1-b*.3), (r-b, z1)], mat, seg).move(Matrix.Translation((cx, cy, 0)))
def cut(o, tool, op="DIFFERENCE"):
    t = tool if isinstance(tool, bpy.types.Object) else tool.obj("tool"); bpy.context.view_layer.objects.active = o
    m = o.modifiers.new("b", "BOOLEAN"); m.operation = op; m.object = t; m.solver = "EXACT"; m.material_mode = "TRANSFER"
    bpy.ops.object.select_all(action="DESELECT"); o.select_set(True); bpy.ops.object.modifier_apply(modifier="b"); bpy.data.objects.remove(t)
def words(text, size, x, y, z, mat, align="LEFT", bold=True, back=False, turn=0):
    cu = bpy.data.curves.new("t", "FONT"); cu.body = text; cu.size = size; cu.align_x = align; cu.align_y = "CENTER"; cu.font = bpy.data.fonts.load(f"{HERE}/src/B612-{'Bold' if bold else 'Regular'}.ttf", check_existing=True); cu.extrude = .02
    o = bpy.data.objects.new("t", cu); bpy.context.scene.collection.objects.link(o); bpy.context.view_layer.update(); me = bpy.data.meshes.new_from_object(o); bpy.data.objects.remove(o); me.materials.clear(); me.materials.append(material(mat))
    o = bpy.data.objects.new("words", me); bpy.context.scene.collection.objects.link(o); me.transform(Matrix.Translation((x, y, z)) @ Matrix.Rotation(turn, 4, "Z") @ (Matrix.Rotation(math.pi, 4, "Y") if back else Matrix.Identity(4))); return o
def stroke(pts, w, z, mat, close=False):
    """a printed line, for the signs on the keys"""
    M = Mesh(); pts = pts+pts[:1] if close else pts
    for i, ((x0, y0), (x1, y1)) in enumerate(zip(pts, pts[1:])):
        d = Vector((x1-x0, y1-y0)).normalized()*w/2; n = Vector((-d.y, d.x)); a, b = Vector((x0, y0))-d, Vector((x1, y1))+d; q = [a-n, b-n, b+n, a+n]; M.loft([[(p.x, p.y, z-.05) for p in q], [(p.x, p.y, z+.03+.002*i) for p in q]], mat)
    return M.obj("sign")
def screw(d, z, cx, cy, back=False, mat="black_steel"):
    """socket head screw in its counterbore: returns (hole, screw)"""
    r = d; hole = turned([(r*1.12, z-d*.62), (r*1.12, z+1)], "gap", 32); s = turned([(r, z-d*.62), (r, z-.45), (r-.12, z-.3), (r-.3, z-.25), (d*.56, z-.25), (d*.54, z-.3)], mat, 32, (1, 0)).join(Mesh().loft([[(x, y, q) for x, y in ring(d*.54, 6)] for q in (z-.3, z-d*.5)], "gap", (0, 1))).join(Mesh().loft([[(x, y, z-.3) for x, y in ring(d*.56, 6)], [(x, y, z-.3) for x, y in ring(d*.54, 6)]], mat, (0, 0)))
    m = Matrix.Translation((cx, cy, 0)) @ (Matrix.Rotation(math.pi, 4, "Y") if back else Matrix.Identity(4)); return hole.move(m), s.move(m)
def corner_guard(w, h, r, d, sx, sy, la, lb, t, wrap, mat, seg, lip=.9, bs=2):
    """A rubber corner: a U shaped section that grips front, side and back, swept around one corner of a w x h x d housing."""
    b = BEVEL; o = t; zf, zb = d/2+lip, -d/2-lip
    # section as (outward, z), closed, counter clockwise seen along the path
    arc = lambda cx, cz, a0: [(cx+b*math.cos(a), cz+b*math.sin(a)) for a in [a0+math.pi/2*i/bs for i in range(bs+1)]]
    sec = arc(o-b, zb+b, -math.pi/2) + arc(o-b, zf-b, 0) + [(-wrap+b*.5, zf), (-wrap, zf-lip*.6), (-wrap, d/2-.2), (-.3, d/2-.2), (-.3, -d/2+.2), (-wrap, -d/2+.2), (-wrap, zb+lip*.6), (-wrap+b*.5, zb)]
    path = [((w/2, h/2-r-lb), (1, 0))] + [((w/2-r+r*math.cos(a), h/2-r+r*math.sin(a)), (math.cos(a), math.sin(a))) for a in [math.pi/2*i/seg for i in range(seg+1)]] + [((w/2-r-la, h/2), (0, 1))]
    cz = 0; rings = []
    def ringat(p, n, q): return [(p[0]+n[0]*(u if u < 0 else u*q), p[1]+n[1]*(u if u < 0 else u*q), z if u < -.31 and abs(z) < d/2 else math.copysign(d/2-.2+(abs(z)-d/2+.2)*q, z) if abs(z) > d/2 else z) for u, z in sec]
    first, last = path[0], path[-1]; run = 1.6
    rings.append(ringat(first[0], first[1], .35)); rings.append(ringat((first[0][0], first[0][1]+run), first[1], 1))
    rings += [ringat(p, n, 1) for p, n in path[1:-1]]
    rings.append(ringat((last[0][0]+run, last[0][1]), last[1], 1)); rings.append(ringat(last[0], last[1], .35))
    return Mesh().loft(rings, mat).move(Matrix.Scale(sx, 4, (1, 0, 0)) @ Matrix.Scale(sy, 4, (0, 1, 0)))

# ---- the tablet ---------------------------------------------------------------------------------
SPEC = {
    # outside size with the rubber corners, screen, thickness, corner radius
    "tablet": dict(W=280, H=180, D=20, r=13, sw=240, sh=152, glass=3.5, key=(10, 17), pitch=25, guard=(26, 20), wrap=7.5, model="LT-12", what="TACTICAL TABLET", stand=(116, 0), seg=6, frame=(140, 90)),
    # worn on the left forearm: x runs along the arm to the hand, z away from the arm. W and H are what the frame picture shows.
    "handheld": dict(W=157.5, H=101.25, sw=108, sh=67.5, glass=2.5, key=(7.6, 13), pitch=17.5, frame=(140, 90), model="LW-5", what="WRIST TERMINAL"),
}
def hinge(name): H = SPEC[name]["H"]; hy = H*.11; return hy, (hy+H/2)*.965  # the stand folds flat into the back, over the battery
OUT = 2.0  # how far the rubber stands out from the housing
def device(name, hi):
    s = SPEC[name]; W, H, D, r = s["W"]-2*OUT, s["H"]-2*OUT, s["D"], s["r"]; gw, gh = s["sw"]+2*s["glass"], s["sh"]+2*s["glass"]; seg = 14 if hi else s["seg"]; bs = 5 if hi else 2; F, B = D/2, -D/2; parts = []
    add = lambda m, n="p": parts.append(m if isinstance(m, bpy.types.Object) else m.obj(n)) or parts[-1]
    z = lambda p, q: [(x, y, q) for x, y in p]; b = BEVEL
    # housing: rear shell and front bezel with the glass let in 0.5 mm
    back = [z(rr(W-2*b*(1-math.sin(a)), H-2*b*(1-math.sin(a)), r-b*(1-math.sin(a)), seg), B+b*(1-math.cos(a))) for a in [math.pi/2*i/bs for i in range(bs+1)]]
    groove = [z(rr(W, H, r, seg), 1.45), z(rr(W-1.2, H-1.2, r-.6, seg), 1.6), z(rr(W-1.2, H-1.2, r-.6, seg), 2.2), z(rr(W, H, r, seg), 2.35)] if hi else []
    front = [z(rr(W-2*b*(1-math.cos(a)), H-2*b*(1-math.cos(a)), r-b*(1-math.cos(a)), seg), F-b*(1-math.sin(a))) for a in [math.pi/2*i/bs for i in range(bs+1)]]
    well = [z(rr(gw+.8, gh+.8, 3.4, seg), F), z(rr(gw+.3, gh+.3, 3.15, seg), F-.25), z(rr(gw+.3, gh+.3, 3.15, seg), F-1.5)] if hi else [z(rr(gw, gh, 3, seg), F), z(rr(gw, gh, 3, seg), F-.5)]
    shell = add(Mesh().loft(back+groove+front+well, "polymer", (1, 1 if hi else 0)), "shell")
    zg = F-.5
    if hi: add(slab(gw, gh, 3, F-1.4, zg, "glass", seg, b=.3, back=False, bs=3), "glass"); add(slab(s["sw"], s["sh"], .6, zg-.2, zg+.004, "screen", 3, b=.001, back=False, front=False), "lit")
    else:
        # glass: a printed edge around the lit part
        a, c = z(rr(gw, gh, 3, seg), zg), z(rr(s["sw"], s["sh"], .01, seg), zg); add(Mesh().loft([a, c], "glass", (0, 0)), "glass"); hw, hh = s["sw"]/2, s["sh"]/2; M = Mesh(); M.v = [(-hw, -hh, zg), (hw, -hh, zg), (hw, hh, zg), (-hw, hh, zg)]; M.f = [(0, 1, 2, 3)]; M.m = ["screen"]; add(M, "lit")
    for sx in (-1, 1):
        for sy in (-1, 1): add(corner_guard(W, H, r, D, sx, sy, *s["guard"], OUT, s["wrap"], "rubber", seg, bs=bs), "guard")
    # three keys on the right: power, home, back
    kx = (gw/2+.4+W/2)/2+.2; kw, kh = s["key"]; holes = []
    for i, sign in enumerate(("power", "home", "back")):
        y = (1-i)*s["pitch"]
        if hi: holes.append(slab(kw+.7, kh+.7, 2.35, F-1.6, F+1, "gap", 8, kx, y, b=.01)); add(slab(kw+3, kh+3, 3.2, F-.3, F+.35, "polymer", 8, kx, y, b=.3, back=False, bs=3), "collar"); 
        if hi: cut(parts[-1], slab(kw+.7, kh+.7, 2.35, F-1.6, F+1, "gap", 8, kx, y, b=.01))
        add(slab(kw, kh, 2, F-1.5 if hi else F, F+.9, "key", 8 if hi else 3, kx, y, b=.6, back=False, bs=4 if hi else 1, caps=(1 if hi else 0, 1)), "key")
        if hi:
            q = kw*.27; zz = F+.9
            if sign == "power": add(stroke([(kx+q*math.sin(t), y+q*math.cos(t)) for t in np.linspace(.7, 2*math.pi-.7, 22)], q*.24, zz, "print")); add(stroke([(kx, y+q*.25), (kx, y+q*1.15)], q*.24, zz, "print"))
            if sign == "home": add(stroke([(kx-q, y+q*.1), (kx, y+q), (kx+q, y+q*.1)], q*.24, zz, "print")); add(stroke([(kx-q*.68, y), (kx-q*.68, y-q*.9), (kx+q*.68, y-q*.9), (kx+q*.68, y)], q*.24, zz, "print"))
            if sign == "back": add(stroke([(kx-q*.2, y+q*.85), (kx-q, y+q*.15), (kx-q*.2, y-q*.55)], q*.24, zz, "print")); add(stroke([(kx-q, y+q*.15), (kx+q*.9, y+q*.15), (kx+q*.9, y-q*.8)], q*.24, zz, "print"))
    # where it stands: a plate with a window, on a hinge halfway up the back
    stw = s["stand"][0]; hy, sth = hinge(name)
    if hi:
        for h in holes: cut(shell, h)
        # left: speaker slots. top: camera, light sensor and a small charge light
        for i in range(6): cut(shell, slab(s["key"][0]*.75, 1.3, .64, F-2.2, F+1, "gap", 6, -kx, (i-2.5)*2.9, b=.01))
        ty = (gh/2+.4+H/2)/2+.1; q = min(5, (H-gh)/2-3.4)
        for x, rad in ((0, q/2), (-9, q*.32), (9, .75)):
            cut(shell, turned([(rad+.35, F-1), (rad+.35, F+1)], "gap", 40).move(Matrix.Translation((x, ty, 0)))); add(turned([(rad+.2, F-1), (rad+.2, F-.35), (rad, F-.2)], "lens" if x <= 0 else "window", 40).move(Matrix.Translation((x, ty, 0))))
            if x == 0: add(turned([(rad*.42, F-.3), (rad*.42, F-.19), (rad*.3, F-.17)], "glass", 40).move(Matrix.Translation((x, ty, 0))))
        add(words("LODESTAR", q*.62, 0, -ty, F+.005, "print", "CENTER"))
        for sx in (-1, 1):
            for sy in (-1, 1):  # one screw through every rubber corner, front and back
                e = r*.62; X, Y = sx*(W/2-e*.72), sy*(H/2-e*.72)
                for bk in (False, True):
                    ho, sc = screw(1.35 if name == "tablet" else 1.1, F+.9, -X if bk else X, Y, False); mm = Matrix.Rotation(math.pi, 4, "Y") if bk else Matrix.Identity(4)
                    g = parts[[p.name.startswith("guard") for p in parts].index(True)+(0 if sx < 0 and sy < 0 else 1 if sx < 0 else 2 if sy < 0 else 3)]; cut(g, ho.move(mm)); add(sc.move(mm))
        # back: battery door with two latches, recess for the stand, camera with lamp, inserts for a mount, type plate
        def trench(w, h, rad, x, y, depth=.9, gap=.7, B=B):
            t = slab(w+2*gap, h+2*gap, rad+gap, B-1, B+depth, "gap", 8, x, y, b=.01).obj("t"); cut(t, slab(w, h, rad, B-3, B+depth+3, "polymer", 8, x, y, b=.01)); cut(shell, t)
        cut(shell, slab(stw+1.6, sth+1.6, 5.8, B-1, B+2.4, "polymer", 8, 0, hy-sth/2, b=.01)); R = B+2.4; big = name == "tablet"
        by, bw, bh = hy-sth*.56, stw-(18 if big else 12), sth*.62; trench(bw, bh, 3, 0, by, 1.2, .5, R)
        for sx in (-1, 1):
            x, y = sx*(bw/2-(15 if big else 10)), by+bh/2-(9 if big else 6.5); q = 1 if big else .72; cut(shell, slab(17*q, 8*q, 2*q, R-1, R+1.3, "gap", 6, x, y, b=.01)); add(slab(10*q, 6.6*q, 1.4*q, R+.1, R+1.4, "polymer_dark", 6, x+sx*2.4*q, y, b=.3), "latch")
            for i in range(4): add(slab(.7, 4.6*q, .34, R-.2, R+.3, "polymer_dark", 3, x+sx*2.4*q+(i-1.5)*1.6*q, y, b=.1))
        for t, sz, dy in (("BATTERY", 4, 0), ("11.4 V   98 Wh" if big else "7.6 V   38 Wh", 2.8, 6)): add(words(t, sz*(1 if big else .75), 0, by-dy*(1 if big else .75), R-.005, "print", "CENTER", dy == 0, True))
        for sx in (-1, 1):
            for yy in (hy-sth*.12, hy-sth*.82):
                X = sx*(stw/2+(25 if name == "tablet" else 16)); cut(shell, turned([(2.7, B-1), (2.7, B+1.8)], "gap", 32).move(Matrix.Translation((X, yy, 0)))); t = turned([(2.6, B+.15), (2.6, B+1.7)], "steel", 32).obj("insert"); cut(t, turned([(1.5, B-1), (1.5, B+1.3)], "gap", 32).move(Matrix.Translation((0, 0, 0)))); t.data.transform(Matrix.Translation((X, yy, 0))); add(t)
        cx, cy = -W/2+(34 if name == "tablet" else 24), H/2-(17 if name == "tablet" else 13); add(slab(21, 11.5, 5.7, B-.5, B+.5, "polymer_dark", 10, cx, cy, b=.4), "camera")
        for x, rad, m in ((-4.6, 3.6, "lens"), (5, 1.9, "window")): t = turned([(rad+.6, B-.75), (rad+.6, B+.3)], "alu", 40).obj("r"); cut(t, turned([(rad, B-2), (rad, B+2)], "alu", 40)); t.data.transform(Matrix.Translation((cx+x, cy, 0))); add(t); add(turned([(rad, B-.55), (rad, B+.3)], m, 40).move(Matrix.Translation((cx+x, cy, 0))))
        lw, lh = (74, 21) if name == "tablet" else (46, 14); lx, ly = W/2-lw/2-(26 if name == "tablet" else 17), H/2-lh/2-(8 if name == "tablet" else 6); add(slab(lw, lh, 1, B-.08, B+.2, "label", 5, lx, ly, b=.02), "label"); q = lh/21
        for i, (t, sz, bo) in enumerate(((f"LODESTAR  {s['model']}", 4.2, True), (s["what"], 2.6, False), ("12-32 V DC   IP67   MIL-STD-810", 2.6, False), (f"S/N {'0417-22086' if name == 'tablet' else '0733-10452'}", 2.6, False))): add(words(t, sz*q, lx+lw/2-2.4*q, ly+(6.6-(0, 5.2, 8.9, 12.6)[i])*q, B-.085, "ink", "LEFT", bo, True))
        # left edge: rubber cover over the connectors
        for y, ln in ((0, 44 if name == "tablet" else 30),):
            cut(shell, slab(ln+.8, D*.42+.8, 2.4, -1.2, 5, "gap", 8, b=.01).move(Matrix.Translation((-W/2, y, -2.6)) @ Matrix.Rotation(-math.pi/2, 4, "Y") @ Matrix.Rotation(math.pi/2, 4, "Z")))
            add(slab(ln, D*.42, 2, -1, .3, "rubber", 8, b=.4).move(Matrix.Translation((-W/2, y, -2.6)) @ Matrix.Rotation(-math.pi/2, 4, "Y") @ Matrix.Rotation(math.pi/2, 4, "Z")))
    # the stand itself, folded out
    tilt = math.radians(18); t = 2.2; M = Mesh(); y0, zz0 = hy, B-1.6; q = 3 if hi else 1; win = (stw-26, sth-40) if name == "tablet" else (stw-18, sth-26)
    zz = lambda p, k: [(x, y, k) for x, y in p]; seg2 = 8 if hi else 3; c2 = -sth/2; w2 = -sth/2+4; e = .5
    outer = lambda i, k: zz(rr(stw-2*i, sth-2*i, 5, seg2, 0, c2), k); inner = lambda i, k: zz(rr(win[0]+2*i, win[1]+2*i, 4, seg2, 0, c2), k)
    M.loft([inner(0, e), inner(e, 0), outer(e, 0), outer(0, e), outer(0, t-e), outer(e, t), inner(e, t), inner(0, t-e), inner(0, e)], "alu", (0, 0))
    for sx in (-1, 1): p = turned([(2.4, -9), (2.4, 9)], "black_steel", 24 if hi else 10); p.move(Matrix.Translation((sx*(stw/2-14), .6, t/2)) @ Matrix.Rotation(math.pi/2, 4, "Y")); M.join(p)
    foot = slab(stw-10, 5, 2, -.7, t+.7, "rubber", 6 if hi else 2, 0, -sth+3.4, b=.5, bs=2 if hi else 1); M.join(foot)
    M.move(Matrix.Translation((0, y0, zz0-t/2)) @ Matrix.Rotation(stand_angle(name), 4, "X") @ Matrix.Translation((0, 0, -t/2))); add(M, "stand")
    return parts
def stand_angle(name):
    """How far the stand opens, so that its foot reaches the ground while the screen leans back 18 degrees."""
    s = SPEC[name]; H, a = s["H"], math.radians(18); hy, L = hinge(name); hz = -s["D"]/2-1.6
    best = None
    for g in np.linspace(.05, 1.6, 3000):
        y, z = hy-L*math.cos(g), hz-L*math.sin(g)          # the foot, in the frame of the device
        up = (y+H/2)*math.cos(a)-(s["D"]/2+.9-z)*math.sin(a)+(s["D"]+1.8)*math.sin(a); best = min(best or (9e9, 0), (abs(up), g))
    if best[0] > 2: raise SystemExit(f"{name}: the stand misses the ground by {best[0]:.1f} mm")
    return best[1]

# ---- the wrist terminal ---------------------------------------------------------------------------------
ARM, AXIS, TOP = 44, 46.4, 109   # radius of the padded sleeve inside, height of the middle of the arm, height of the bezel
def arc(r0, r1, a0, a1, x0, x1, mat, n, b=0.):
    """a curved plate around the arm, from x0 to x1. Angles in degrees, 90 is under the screen. b rounds its long edges"""
    A = np.radians(np.linspace(a0, a1, n+1)); q = min(b, (r1-r0)/2.01); sec = [(x0+q, r0), (x1-q, r0), (x1, r0+q), (x1, r1-q), (x1-q, r1), (x0+q, r1), (x0, r1-q), (x0, r0+q)] if q else [(x0, r0), (x1, r0), (x1, r1), (x0, r1)]
    return Mesh().loft([[(x, r*math.cos(a), AXIS+r*math.sin(a)) for x, r in sec] for a in A], mat)
def wrist(hi):
    s = SPEC["handheld"]; gw, gh = s["sw"]+2*s["glass"], s["sh"]+2*s["glass"]; W, H = 136, 84; seg = 12 if hi else 7; bs = 5 if hi else 2; F = TOP; parts = []; n = 48 if hi else 12
    add = lambda m, k="p": parts.append(m if isinstance(m, bpy.types.Object) else m.obj(k)) or parts[-1]; z = lambda p, q: [(x, y, q) for x, y in p]; b = BEVEL
    # housing: a flat box with a sloped rim, so that a sleeve or a sling slides over it
    half = [math.pi/2*i/bs for i in range(bs+1)]; B = 93.5
    low = [z(rr(W-6-2*b*(1-math.sin(a)), H-6-2*b*(1-math.sin(a)), 9, seg), B+b*(1-math.cos(a))) for a in half]
    groove = [z(rr(W, H, 11, seg), 99), z(rr(W-1.2, H-1.2, 10.4, seg), 99.2), z(rr(W-1.2, H-1.2, 10.4, seg), 99.8), z(rr(W, H, 11, seg), 100)] if hi else []
    rim = [z(rr(W, H, 11, seg), 97), *groove, z(rr(W, H, 11, seg), 104.5)]+[z(rr(W-4.5-2*b*(1-math.cos(a)), H-4.5-2*b*(1-math.cos(a)), 9.5, seg), F-b*(1-math.sin(a))) for a in half]
    well = [z(rr(gw+.8, gh+.8, 3.2, seg), F), z(rr(gw+.3, gh+.3, 3, seg), F-.25), z(rr(gw+.3, gh+.3, 3, seg), F-1.5)] if hi else [z(rr(gw, gh, 3, seg), F), z(rr(gw, gh, 3, seg), F-.5)]
    shell = add(Mesh().loft(low+rim+well, "polymer", (1, 1 if hi else 0)), "shell"); zg = F-.5
    if hi: add(slab(gw, gh, 3, F-1.4, zg, "glass", seg, b=.3, back=False, bs=3), "glass"); add(slab(s["sw"], s["sh"], .6, zg-.2, zg+.004, "screen", 3, b=.001, back=False, front=False), "lit")
    else:
        add(Mesh().loft([z(rr(gw, gh, 3, seg), zg), z(rr(s["sw"], s["sh"], .01, seg), zg)], "glass", (0, 0)), "glass"); hw, hh = s["sw"]/2, s["sh"]/2; M = Mesh(); M.v = [(-hw, -hh, zg), (hw, -hh, zg), (hw, hh, zg), (-hw, hh, zg)]; M.f = [(0, 1, 2, 3)]; M.m = ["screen"]; add(M, "lit")
    # three keys at the hand side: power, home, back
    kx = (gw/2+.4+(W-4.5)/2)/2; kw, kh = s["key"]; holes = []
    for i, sign in enumerate(("power", "home", "back")):
        y = (1-i)*s["pitch"]
        if hi: holes.append(slab(kw+.7, kh+.7, 2.35, F-1.6, F+1, "gap", 8, kx, y, b=.01))
        add(slab(kw, kh, 2, F-1.5 if hi else F, F+.9, "key", 8 if hi else 3, kx, y, b=.6, back=False, bs=4 if hi else 1, caps=(1 if hi else 0, 1)), "key")
        if hi:
            q = kw*.27; zz = F+.9
            if sign == "power": add(stroke([(kx+q*math.sin(t), y+q*math.cos(t)) for t in np.linspace(.7, 2*math.pi-.7, 22)], q*.24, zz, "print")); add(stroke([(kx, y+q*.25), (kx, y+q*1.15)], q*.24, zz, "print"))
            if sign == "home": add(stroke([(kx-q, y+q*.1), (kx, y+q), (kx+q, y+q*.1)], q*.24, zz, "print")); add(stroke([(kx-q*.68, y), (kx-q*.68, y-q*.9), (kx+q*.68, y-q*.9), (kx+q*.68, y)], q*.24, zz, "print"))
            if sign == "back": add(stroke([(kx-q*.2, y+q*.85), (kx-q, y+q*.15), (kx-q*.2, y-q*.55)], q*.24, zz, "print")); add(stroke([(kx-q, y+q*.15), (kx+q*.9, y+q*.15), (kx+q*.9, y-q*.8)], q*.24, zz, "print"))
    if hi:
        for h in holes: cut(shell, h)
        # elbow side: speaker slots, camera above them, light sensor below
        for i in range(6): cut(shell, slab(5.4, 1.3, .64, F-2.2, F+1, "gap", 6, -kx, (i-2.5)*2.9, b=.01))
        for y, rad in ((21, 2.6), (-20, .9)):
            cut(shell, turned([(rad+.35, F-1), (rad+.35, F+1)], "gap", 40).move(Matrix.Translation((-kx, y, 0)))); add(turned([(rad+.2, F-1), (rad+.2, F-.35), (rad, F-.2)], "lens" if y > 0 else "window", 40).move(Matrix.Translation((-kx, y, 0))))
        for sx in (-1, 1):
            for sy in (-1, 1): ho, sc = screw(1.1, F, sx*(W/2-8), sy*(H/2-6.6)); cut(shell, ho); add(sc)
        ty = (gh/2+(H-4.5)/2)/2; add(words("LODESTAR", 2.1, 0, -ty, F+.005, "print", "CENTER")); add(words(s["model"], 1.8, -W/2+13, -ty, F+.005, "print"))
    # radio antenna: a short rubber stub that lies along the far edge, out of the way of the screen
    ay, az = H/2+4.6, 101
    ribs = [(4.3, x) for x in (0,)]+([(q, x0+d) for x0 in np.arange(4, 13, 1.8) for q, d in ((4.3, 0), (4.3, .9), (3.8, 1), (3.8, 1.7))] if hi else [])+[(4.3, 14), (3.5, 16), (3.1, 58), (2.4, 60)]
    add(turned(ribs, "rubber", 28 if hi else 10).move(Matrix.Translation((-W/2+20, ay, az)) @ Matrix.Rotation(math.pi/2, 4, "Y")), "antenna")
    add(slab(15, 13, 2, az-5.6, az+5.6, "polymer", seg if hi else 2, -W/2+14, H/2+2.4, b=.9, bs=3 if hi else 1), "antenna foot"); add(slab(5, 11.6, 1.5, az-4.9, az+4.9, "polymer", seg if hi else 1, -W/2+70, H/2+3, b=.8, bs=3 if hi else 1), "antenna clip")
    # cable socket with a screwed cap at the elbow side, for a headset or a battery on the vest
    cap = turned([(5.6, 0), (5.6, 1.2), (4.6, 1.8), (4.6, 3), (5.4, 3.4), (5.4, 7.4), (4.8, 8)], "alu", 40 if hi else 12); mv = Matrix.Translation((-W/2, -12, 101.2)) @ Matrix.Rotation(-math.pi/2, 4, "Y"); add(cap.move(mv), "socket")
    if hi:
        for k in range(20): p = slab(.8, 3.4, .25, 5.2, 5.75, "alu", 2, b=.15); p.move(mv @ Matrix.Rotation(2*math.pi*k/20, 4, "Z") @ Matrix.Translation((0, 0, 5.4)) @ Matrix.Rotation(math.pi/2, 4, "Y") @ Matrix.Rotation(math.pi/2, 4, "Z")); add(p)
    # the arm plate: a curved shell with a soft pad inside, and a saddle that carries the box
    add(arc(ARM+3, ARM+6, 24, 156, -62, 62, "polymer_dark", n, 1.2), "plate"); add(arc(ARM, ARM+3.1, 26, 154, -59, 59, "rubber", n, 1.2), "pad")
    add(slab(112, 58, 5, 84, 94.5, "polymer_dark", seg if hi else 2, b=.5, bs=2 if hi else 1), "saddle")
    # two straps of 25 mm webbing, each through a steel bar on both edges of the plate, closed with hook and loop on the near side
    for sx in (-1, 1):
        x0, x1 = sx*40-12.5, sx*40+12.5
        add(arc(ARM+.4, ARM+2.2, -204, 24, x0, x1, "webbing", n+8 if hi else 16, .5), "strap")
        add(arc(ARM+2.2, ARM+4, -200, -112, x0+.6, x1-.6, "webbing", n if hi else 8, .5), "strap end")
        for a in (20, 160):   # the bar, along the arm, and the strap folded around it
            r = math.radians(a); y, zz = (ARM+2.2)*math.cos(r), AXIS+(ARM+2.2)*math.sin(r)
            add(turned([(2.1, -16), (2.1, 16)], "black_steel", 20 if hi else 6).move(Matrix.Translation((sx*40, y, zz)) @ Matrix.Rotation(math.pi/2, 4, "Y")), "bar")
            for e in (-1, 1): add(arc(ARM+.4, ARM+5, a-3 if a < 90 else a-8, a+8 if a < 90 else a+3, sx*40+e*15-1.4, sx*40+e*15+1.4, "polymer_dark", 6 if hi else 2, .5), "ear")
            add(arc(ARM-.2, ARM+4.8, a-4, a+4, x0, x1, "webbing", 8 if hi else 2, 2.2), "fold")
        if hi:
            for e in (-1, 1):   # stitching at the end of the strap
                for k in range(8): add(arc(ARM+4, ARM+4.12, -198+k*2.2, -196.8+k*2.2, sx*40+e*9-.3, sx*40+e*9+.3, "polymer", 1), "stitch")
    return parts

# ---- motion sensor and recorder. These stand upright: here z is up ----------------------------------------
def sensor(hi):
    n = 96 if hi else 32; parts = []; add = lambda m, k="p": parts.append(m if isinstance(m, bpy.types.Object) else m.obj(k)) or parts[-1]
    base = [(48, 0), (50, 1.2), (50, 12), (49, 13.4)] if hi else [(48, 0), (50, 2), (50, 13.4)]
    add(turned(base+[(45.5, 14), (45.5, 36), (49, 36.6)]+([(50, 38), (50, 46), (49.65, 46.85), (48.8, 47.2)] if hi else [(50, 38), (50, 45.6), (48.4, 47.2)]), "olive", n), "body")
    # infrared windows all around, between three posts
    for k in range(3):
        a0, a1 = math.radians(120*k+9), math.radians(120*k+111); m = 40 if hi else 9; A = np.linspace(a0, a1, m); M = Mesh(); R = 47.2
        M.loft([[(R*math.cos(a), R*math.sin(a), 15.5) for a in A]+[(44*math.cos(a), 44*math.sin(a), 15.5) for a in A[::-1]], [(R*math.cos(a), R*math.sin(a), 34.8) for a in A]+[(44*math.cos(a), 44*math.sin(a), 34.8) for a in A[::-1]]], "window"); add(M, "window")
        c = math.radians(120*k); P = slab(11, 22, 1.5, 44, 49.4, "olive", 4 if hi else 1, b=.8, back=False, bs=3 if hi else 1); P.move(Matrix.Translation((0, 0, 25)) @ Matrix.Rotation(c, 4, "Z") @ Matrix.Rotation(math.pi/2, 4, "Y") @ Matrix.Rotation(math.pi/2, 4, "Z")); add(P, "post")
    # lid: antenna socket, arming switch with guard, label
    if hi:
        lid = parts[0]
        for k in range(6): a = math.radians(60*k+30); ho, sc = screw(1.7, 47.2, 43.5*math.cos(a), 43.5*math.sin(a)); cut(lid, ho); add(sc)
        g = turned([(39.4, 46.5), (39.4, 49)], "gap", 96).obj("g"); cut(g, turned([(38.8, 40), (38.8, 60)], "gap", 96)); cut(lid, g)
        add(slab(34, 13, 1, 47.1, 47.28, "label", 5, 0, -26, b=.02)); add(words("LODESTAR  MS-3", 3, -15, -23.2, 47.285, "ink")); add(words("GROUND SENSOR", 2, -15, -27, 47.285, "ink", bold=False)); add(words("S/N 0918-30127", 2, -15, -30, 47.285, "ink", bold=False))
        for i, tx in enumerate(("OFF", "ARM")): a = math.radians(140-100*i); add(words(tx, 3, -14+15.5*math.cos(a), 4+13.4*math.sin(a), 47.205, "print", "CENTER"))
    kb = turned([(9.6, 47.1), (9.6, 48.2), (9, 48.8), (7.6, 48.8), (7.6, 55), (6.8, 55.8)], "polymer_dark", 40 if hi else 14).move(Matrix.Translation((-14, 4, 0))); add(kb, "knob")
    add(slab(3.6, 15.4, 1.2, 55, 60, "polymer_dark", 5 if hi else 1, b=.6, bs=3 if hi else 1, back=False).move(Matrix.Translation((-14, 4, 0)) @ Matrix.Rotation(math.radians(50), 4, "Z")), "grip")
    add(turned([(6.2, 47.1), (6.2, 50), (4.8, 50.6), (4.8, 58), (4, 59)], "steel", 32 if hi else 12).move(Matrix.Translation((17, 10, 0))), "socket")
    add(turned([(3.9, 58), (3.9, 74), (2.2, 84), (1.7, 200), (2.3, 201), (2.3, 206), (1.5, 208)], "rubber", 20 if hi else 8).move(Matrix.Translation((17, 10, 0))), "antenna")
    return parts
def recorder(hi):
    parts = []; add = lambda m, k="p": parts.append(m if isinstance(m, bpy.types.Object) else m.obj(k)) or parts[-1]; seg = 10 if hi else 3; bs = 5 if hi else 2; W, D = 150, 96
    low = add(slab(W, D, 6, 4, 50, "orange", seg, b=BEVEL, front=False, bs=bs), "box"); add(slab(W+8, D+8, 8, 50, 55, "orange", seg, b=BEVEL, bs=bs), "flange"); lid = add(slab(W, D, 6, 54.9, 66, "orange", seg, b=BEVEL, back=False, bs=bs), "lid")
    for sx in (-1, 1):
        for sy in (-1, 1): add(turned([(6.5, 0), (7.5, 1), (7.5, 4.2)], "rubber", 24 if hi else 8).move(Matrix.Translation((sx*(W/2-13), sy*(D/2-13), 0))), "foot")
    if hi:
        fl = parts[1]; g = slab(W+9, D+9, 8, 52.2, 52.8, "gap", 10, b=.01).obj("g"); cut(g, slab(W+6.6, D+6.6, 7, 40, 60, "gap", 10, b=.01)); cut(fl, g)
        for x in (-W/2+12, 0, W/2-12):
            for sy in (-1, 1): ho, sc = screw(1.9, 66, x, sy*(D/2-7)); cut(lid, ho); add(sc)
        for sx in (-1, 1): # tape around the long sides
            for y in (-1, 1): add(slab(24, 34, .6, 0, .12, "reflect", 3, b=.03).move(Matrix.Translation((sx*50, y*D/2, 28)) @ Matrix.Rotation(-y*math.pi/2, 4, "X")))
        for y in (-1, 1):
            w1 = words("MISSION RECORDER", 6.2, 0, 0, 0, "print", "CENTER"); w2 = words("DO NOT OPEN", 4.4, 0, 0, 0, "print", "CENTER", False)
            for w, h in ((w1, 33), (w2, 24)): w.data.transform(Matrix.Translation((0, y*(D/2+.02), h)) @ Matrix.Rotation(0 if y < 0 else math.pi, 4, "Z") @ Matrix.Rotation(math.pi/2, 4, "X")); add(w)
        add(slab(52, 20, 1, 65.9, 66.08, "label", 5, 40, 0, b=.02)); [add(words(t, sz, 16.5, y, 66.085, "ink", bold=bo)) for t, sz, y, bo in (("LODESTAR  MR-1", 4, 5.2, True), ("SOLID STATE MEMORY  28 V DC", 2.4, -.6, False), ("S/N 0255-41873", 2.4, -5.4, False))]
    # carrying handle: a bent steel bar in two sockets
    n = 16 if hi else 10; R = 3.2; x0 = 34; top = 92; bend = 9; path = [((-x0, 66), (0, 1))]+[((-x0+bend-bend*math.cos(a), top-bend+bend*math.sin(a)), (math.sin(a), math.cos(a))) for a in np.linspace(0, math.pi/2, 8 if hi else 5)]; path += [((-x, zz), (tx, -tz)) for (x, zz), (tx, tz) in path[::-1]]
    rings = [[(p[0]+R*math.cos(a)*t[1], R*math.sin(a), p[1]-R*math.cos(a)*t[0]) for a in np.linspace(0, 2*math.pi, n+1)[:-1]] for p, t in path]; add(Mesh().loft(rings, "black_steel").move(Matrix.Translation((-30, 0, 0))), "handle")
    for sx in (-1, 1): add(turned([(7, 65.9), (7, 68.4), (6, 69.4), (3.4, 69.4)], "steel", 32 if hi else 10).move(Matrix.Translation((sx*x0-30, 0, 0))), "socket")
    # data connector with its cap, on the right side
    c = turned([(15, -.1), (15, 2.6), (14.2, 3.4), (11.6, 3.4), (11.6, 10), (13, 10.6), (13, 17), (12, 18)], "alu", 48 if hi else 14).move(Matrix.Translation((W/2, 0, 27)) @ Matrix.Rotation(math.pi/2, 4, "Y")); add(c, "connector")
    if hi:
        for k in range(28): a = 2*math.pi*k/28; p = slab(1.1, 5.4, .3, 12.7, 13.5, "alu", 2, b=.2); p.move(Matrix.Translation((W/2+13.8, 0, 27)) @ Matrix.Rotation(a, 4, "X") @ Matrix.Rotation(math.pi/2, 4, "Z")); add(p)
    return parts
def finish(parts, name, angle=36):
    """one object, smooth where it bends and sharp where it does not"""
    bpy.ops.object.select_all(action="DESELECT")
    for p in parts: p.select_set(True)
    bpy.context.view_layer.objects.active = parts[0]
    if len(parts) > 1: bpy.ops.object.join()
    o = bpy.context.view_layer.objects.active; o.name = name
    for p in o.data.polygons: p.use_smooth = True
    b = bmesh.new(); b.from_mesh(o.data); bmesh.ops.triangulate(b, faces=[f for f in b.faces if len(f.verts) > 4]); 
    for e in b.edges: e.smooth = len(e.link_faces) == 2 and e.calc_face_angle(0) < math.radians(angle) and e.link_faces[0].material_index == e.link_faces[1].material_index or (len(e.link_faces) == 2 and e.calc_face_angle(0) < .01)
    b.to_mesh(o.data); b.free(); m = o.modifiers.new("wn", "WEIGHTED_NORMAL"); m.keep_sharp = True; m.weight = 60; return o
def make(name, hi): return finish({"sensor": sensor, "recorder": recorder, "handheld": wrist}[name](hi) if name in ("sensor", "recorder", "handheld") else device(name, hi), f"{name}_{'hi' if hi else 'lo'}")

# ---- pictures -------------------------------------------------------------------------------------------
def studio(strength=1.0, world=.35, lights=None):
    """soft boxes in a grey room: the light a product is photographed in"""
    sc = bpy.context.scene; sc.render.engine = "CYCLES"; sc.cycles.samples = 64; sc.cycles.use_denoising = True; sc.view_settings.view_transform = "Standard"; sc.render.film_transparent = True; sc.cycles.max_bounces = 5
    w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (.8, .85, .9, 1); w.node_tree.nodes["Background"].inputs[1].default_value = world
    for loc, size, e in lights or (((-350, 420, 520), 420, 1.0), ((520, 120, 380), 260, .35), ((0, -500, 300), 500, .16), ((-200, 300, -500), 420, .8), ((420, -100, -420), 260, .3)):
        l = bpy.data.lights.new("l", "AREA"); l.shape = "RECTANGLE"; l.size = size; l.size_y = size*.6; l.energy = 4.2e6*e*strength; ob = bpy.data.objects.new("l", l); ob.location = loc; ob.rotation_euler = (Vector((0, 0, 0))-Vector(loc)).to_track_quat("-Z", "Y").to_euler(); sc.collection.objects.link(ob)
def camera(loc, look=(0, 0, 0), lens=85, ortho=None):
    c = bpy.data.cameras.new("c"); c.lens = lens; c.clip_end = 1e5; c.clip_start = 1; ob = bpy.data.objects.new("c", c); z = (Vector(loc)-Vector(look)).normalized(); x = Vector((0, 1, 0)).cross(z).normalized(); y = z.cross(x); m = Matrix((x, y, z)).transposed().to_4x4(); m.translation = loc; ob.matrix_world = m
    bpy.context.scene.collection.objects.link(ob); bpy.context.scene.camera = ob
    if ortho: c.type = "ORTHO"; c.ortho_scale = ortho
    return ob
def shot(path, w, h, samples=64):
    sc = bpy.context.scene; sc.render.resolution_x, sc.render.resolution_y, sc.cycles.samples = w, h, samples; sc.render.image_settings.file_format = "PNG"; sc.render.image_settings.color_mode = "RGBA"; sc.render.filepath = path; bpy.ops.render.render(write_still=True)
