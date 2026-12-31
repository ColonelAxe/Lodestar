"""Turns the hardware in hardware.py into game models with textures. Run: python3 art/build_model.py [tablet handheld sensor recorder]
(first tests/test_all.py --pictures, which draws what is on their screens). Needs bpy, and hemtt on the PATH or in HEMTT.
Model axes: x right, y up, z forward. The screen looks to -z, so towards whoever put it down.
A face is seen from outside when the cross product of its corners points inwards, and its stored normal points inwards too.
Textures: _co colour, _nohq normals (DirectX, green down), _as ambient shadow, _smdi specular and gloss."""
import os, struct, subprocess, sys
import numpy as np
from PIL import Image, ImageFilter
import bpy
from mathutils import Matrix
import hardware as H
HERE = os.path.dirname(os.path.abspath(__file__)); OUT = os.path.join(HERE, "..", "addons", "main", "model"); PIC = os.path.join(HERE, "..", "tests", "pictures"); TMP = os.environ.get("LODESTAR_TMP", "/tmp/lodestar_bake"); os.makedirs(TMP, exist_ok=True); PATH = "x\\lodestar\\addons\\main\\model\\"
SIZE = {"tablet": 2048, "handheld": 1024, "sensor": 1024, "recorder": 2048}   # 40 to 55 pixels per centimetre on all of them
MASS = {"tablet": 1.4, "handheld": .6, "sensor": .5, "recorder": 2.1}; SHOWS = {"tablet": "holocom", "handheld": "pad_order"}; UPRIGHT = ("sensor", "recorder", "handheld")

# ---- textures --------------------------------------------------------------------------------------------
def paa(png, out, swizzle=None):
    if os.path.exists(out): os.remove(out)
    subprocess.run([os.environ.get("HEMTT", "hemtt"), "utils", "paa", "convert", png, out], check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    if swizzle:  # tells the game how the channels are stored, as TexView does. Goes before the table of offsets, which moves with it
        b = open(out, "rb").read(); i = b.index(b"GGATSFFO"); n = struct.unpack("<I", b[i+8:i+12])[0]; off = [o+16 if o else 0 for o in struct.unpack(f"<{n//4}I", b[i+12:i+12+n])]
        open(out, "wb").write(b[:i] + b"GGATZIWS" + struct.pack("<I", 4) + swizzle + b"GGATSFFO" + struct.pack("<I", n) + struct.pack(f"<{n//4}I", *off) + b[i+12+n:])
def bake(name):
    """the detailed device onto the game model. Returns the game model and the baked pictures"""
    H.reset(); hi, lo = H.make(name, True), H.make(name, False); sc = bpy.context.scene; sc.render.engine = "CYCLES"; sc.cycles.use_denoising = False
    bpy.ops.object.select_all(action="DESELECT"); lo.select_set(True); bpy.context.view_layer.objects.active = lo; lo.modifiers.clear()
    m = lo.modifiers.new("wn", "WEIGHTED_NORMAL"); m.keep_sharp = True; m.weight = 60; bpy.ops.object.modifier_apply(modifier="wn")
    screen = [i for i, k in enumerate(lo.data.materials) if k.name == "screen"]; lit = [p.index for p in lo.data.polygons if p.material_index in screen]
    bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT"); bpy.ops.uv.smart_project(angle_limit=np.radians(50), island_margin=.004); bpy.ops.object.mode_set(mode="OBJECT"); uv = lo.data.uv_layers.active.data
    # the lit part has its own picture: take it out of this texture and pack the rest closer
    for p in lo.data.polygons: p.select = p.index not in lit
    if lit:
        sel = {i: (not lo.data.polygons[i].select) for i in lit}; bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.uv.select_all(action="SELECT"); bpy.ops.uv.pack_islands(margin=.004, rotate=True, scale=True); bpy.ops.object.mode_set(mode="OBJECT"); uv = lo.data.uv_layers.active.data
        s = H.SPEC[name]
        for i in lit:
            for l, v in zip(lo.data.polygons[i].loop_indices, lo.data.polygons[i].vertices): c = lo.data.vertices[v].co; uv[l].uv = (c.x/s["sw"]+.5, c.y/s["sh"]+.5)
    n = SIZE[name]; got = {}; mats = [k for k in bpy.data.materials]; target = bpy.data.materials.new("target"); target.use_nodes = True; node = target.node_tree.nodes.new("ShaderNodeTexImage"); target.node_tree.nodes.active = node
    empty = bpy.data.materials.new("empty"); empty.use_nodes = True; spare = empty.node_tree.nodes.new("ShaderNodeTexImage"); spare.image = bpy.data.images.new("spare", 8, 8); empty.node_tree.nodes.active = spare
    names = [k.name for k in lo.data.materials]
    for i in range(len(names)): lo.data.materials[i] = empty if i in screen else target
    bpy.ops.object.select_all(action="DESELECT"); hi.select_set(True); lo.select_set(True); bpy.context.view_layer.objects.active = lo
    w = bpy.data.worlds.new("w"); sc.world = w; w.light_settings.distance = 14
    def run(key, kind, samples, linear=True, **kw):
        im = bpy.data.images.new(key, n, n, alpha=True, float_buffer=True); im.generated_color = (0, 0, 0, 0); node.image = im; sc.cycles.samples = samples
        bpy.ops.object.bake(type=kind, use_selected_to_active=True, cage_extrusion=1.3, margin=8, margin_type="EXTEND", use_clear=True, **kw); a = np.empty(n*n*4, "f"); im.pixels.foreach_get(a); got[key] = a.reshape(n, n, 4)[::-1].copy()
    run("normal", "NORMAL", 8, normal_space="TANGENT", normal_g="NEG_Y"); run("ao", "AO", 48)
    for key, sock in (("colour", "Base Color"), ("rough", "Roughness"), ("metal", "Metallic")):
        for k in mats:
            t = k.node_tree; b = t.nodes["bsdf"]; e = t.nodes.get("bake") or t.nodes.new("ShaderNodeEmission"); e.name = "bake"; s = b.inputs[sock]
            for l in list(e.inputs[0].links): t.links.remove(l)
            if s.is_linked: t.links.new(s.links[0].from_socket, e.inputs[0])
            else: v = s.default_value; e.inputs[0].default_value = (v, v, v, 1) if isinstance(v, float) else tuple(v)
            t.links.new(e.outputs[0], next(o for o in t.nodes if o.type == "OUTPUT_MATERIAL").inputs[0])
        run(key, "EMIT", 6)
    for i, k in enumerate(names): lo.data.materials[i] = bpy.data.materials[k]
    return lo, got
def textures(name, g):
    enc = lambda x: np.where(x <= .0031308, x*12.92, 1.055*np.clip(x, 1e-6, 1)**(1/2.4)-.055); u8 = lambda x: (np.clip(x, 0, 1)*255+.5).astype("uint8"); n = SIZE[name]
    metal, rough, ao = g["metal"][..., :1], g["rough"][..., :1], g["ao"][..., :1]; ao = np.clip(ao*1.15, 0, 1)
    # the game knows no metalness: metal gets a darker colour and a stronger reflection
    co = u8(enc(g["colour"][..., :3]*(1-.72*metal))); spec = np.clip(.13+.30*(1-rough)**2+.62*metal, 0, 1); gloss = np.clip((1-rough)*1.15, .05, 1); one = np.ones((n, n, 1)); nm = np.clip(g["normal"][..., :3], 0, 1)
    nm[(g["normal"][..., 3] < .5) | (nm.sum(-1) < .1)] = (.5, .5, 1)
    save = lambda a, k: Image.fromarray(a).save(f"{TMP}/{name}_{k}.png"); save(co, "co"); save(u8(np.concatenate([one, ao, one], -1)), "as"); save(u8(np.concatenate([one, spec, gloss], -1)), "smdi"); save(u8(nm), "normal"); save(u8(np.concatenate([one*0, nm[..., 1:2], nm[..., 2:3], 1-nm[..., :1]], -1)), "nohq")
    paa(f"{TMP}/{name}_co.png", f"{OUT}/{name}_co.paa"); paa(f"{TMP}/{name}_nohq.png", f"{OUT}/{name}_nohq.paa", bytes((5, 4, 2, 3))); paa(f"{TMP}/{name}_as.png", f"{OUT}/{name}_as.paa", bytes((8, 8, 2, 8))); paa(f"{TMP}/{name}_smdi.png", f"{OUT}/{name}_smdi.paa", bytes((8, 8, 2, 3)))
    stage = lambda i, t, tex=True: f'class Stage{i} {{\n    texture = "{t}";\n    uvSource = "{"tex" if tex else "none"}";\n' + ("    class uvTransform {\n        aside[] = {1, 0, 0};\n        up[] = {0, 1, 0};\n        dir[] = {0, 0, 1};\n        pos[] = {0, 0, 0};\n    };\n" if tex else "") + "};\n"
    open(f"{OUT}/{name}.rvmat", "w").write('class StageTI {\n    texture = "a3\\data_f\\default_ti_ca.paa";\n};\nambient[] = {1, 1, 1, 1};\ndiffuse[] = {1, 1, 1, 1};\nforcedDiffuse[] = {0, 0, 0, 0};\nemmisive[] = {0, 0, 0, 1};\nspecular[] = {0.7, 0.7, 0.7, 1};\nspecularPower = 220;\nPixelShaderID = "Super";\nVertexShaderID = "Super";\n'
        + stage(1, f"{PATH}{name}_nohq.paa") + stage(2, "#(argb,8,8,3)color(0.5,0.5,0.5,1,dt)") + stage(3, "#(argb,8,8,3)color(0,0,0,0,mc)") + stage(4, f"{PATH}{name}_as.paa") + stage(5, f"{PATH}{name}_smdi.paa") + stage(6, "#(ai,64,64,1)fresnel(1.45,0.5)", False) + stage(7, "a3\\data_f\\env_land_co.paa", False))
def picture(name):
    """what the screen shows while the device stands there"""
    s = H.SPEC[name]; im = Image.open(f"{PIC}/{SHOWS[name]}.png").convert("RGB"); w, h = im.size; k = screen_part(name)
    im.crop([round(a*b) for a, b in zip(k, (w, h, w, h))]).resize((1024, 1024), Image.LANCZOS).save(f"{TMP}/{name}_screen.png"); paa(f"{TMP}/{name}_screen.png", f"{OUT}/{name}_screen_co.paa")
def screen_part(name):
    """where the lit part is in a picture of the whole game window (see fn_openDevice.sqf), 16 by 9"""
    w, h, u = ((120, 76, .0105), (96, 60, .0105))[name == "handheld"]; sh = h*u; sw = w*u*.75*4/3*9/16; return (.5-sw/2, .5-sh/2, .5+sw/2, .5+sh/2)

# ---- models ----------------------------------------------------------------------------------------------
def to_game(name):
    if name in UPRIGHT: M = np.array([[1, 0, 0], [0, 0, 1], [0, 1, 0.]]); return lambda p: (np.asarray(p, float) @ M.T)*.001, lambda n: np.asarray(n, float) @ M.T
    s = H.SPEC[name]; a = np.radians(18); up, back = np.array([0, np.cos(a), np.sin(a)]), np.array([0, -np.sin(a), np.cos(a)]); R = np.stack([[1., 0, 0], up, -back]); lift = (s["D"]+1.8)*np.sin(a)
    return lambda p: (((np.asarray(p, float)+[0, s["H"]/2, -s["D"]/2-.9]) @ R)+[0, lift, 0])*.001, lambda n: np.asarray(n, float) @ R
class Lod:
    def __init__(s, res): s.res, s.pts, s.nor, s.faces, s.sharp, s.sel, s.props, s.mass = res, [], [], [], [], {}, [], 0
    def mesh(s, o, pos, dire, tex):
        me = o.data; s.pts = [pos(v.co) for v in me.vertices]; uv = me.uv_layers.active.data; names = [m.name for m in me.materials]; seen = {}
        for p in me.polygons:
            c = [(v, dire(me.corner_normals[l].vector), uv[l].uv) for v, l in zip(p.vertices, p.loop_indices)]; q = [s.pts[k[0]] for k in c]
            if np.dot(np.cross(q[1]-q[0], q[2]-q[0]), dire(p.normal)) > 0: c = c[::-1]
            out = []
            for v, n, t in c:
                n = tuple(np.round(-n/np.linalg.norm(n), 4)); 
                if n not in seen: seen[n] = len(s.nor); s.nor.append(n)
                out.append((v, seen[n], t[0], 1-t[1]))
            s.faces.append((out, *tex(names[p.material_index])))
        s.sharp = [tuple(e.vertices) for e in me.edges if e.use_edge_sharp]; return s
    def prism(s, low, high, name):  # a closed shape with shared points, for collision and shadow
        i, n, f0 = len(s.pts), len(low), len(s.faces); P = [np.asarray(p, float) for p in list(low)+list(high)]; s.pts += P; mid = sum(P)/len(P)
        tri = [(a, (a+1) % n, n+(a+1) % n) for a in range(n)] + [(a, n+(a+1) % n, n+a) for a in range(n)] + [(0, a, a+1) for a in range(1, n-1)] + [(n, n+a, n+a+1) for a in range(1, n-1)]
        for q in tri:
            m = np.cross(P[q[1]]-P[q[0]], P[q[2]]-P[q[0]]); q = q[::-1] if np.dot(m, sum(P[k] for k in q)/3-mid) > 0 else q; m = np.cross(P[q[1]]-P[q[0]], P[q[2]]-P[q[0]]); s.nor.append(tuple(m/np.linalg.norm(m))); s.faces.append(([(i+k, len(s.nor)-1, 0, 0) for k in q], "", "")); s.sharp += [(i+q[k], i+q[(k+1) % 3]) for k in range(3)]
        s.sel[name] = (range(i, i+2*n), range(f0, len(s.faces)))
    def bytes(s):
        z = lambda t: t.encode() + b"\0"; tag = lambda n, d: b"\1" + z(n) + struct.pack("<I", len(d)) + d
        b = struct.pack("<4sIIIIII", b"P3DM", 28, 256, len(s.pts), len(s.nor), len(s.faces), 0) + b"".join(struct.pack("<fffI", *p, 0) for p in s.pts) + b"".join(struct.pack("<fff", *n) for n in s.nor); uvs = b""
        for c, tex, mat in s.faces: b += struct.pack("<I", len(c)) + b"".join(struct.pack("<IIff", *k) for k in c) + bytes(16*(4-len(c))) + struct.pack("<I", 0) + z(tex) + z(mat); uvs += b"".join(struct.pack("<ff", *k[2:]) for k in c)
        b += b"TAGG" + tag("#SharpEdges#", b"".join(struct.pack("<II", *e) for e in s.sharp)) + tag("#UVSet#", struct.pack("<I", 0) + uvs)
        for a, v in s.props: b += tag("#Property#", a.encode().ljust(64, b"\0") + v.encode().ljust(64, b"\0"))
        if s.mass: b += tag("#Mass#", struct.pack("<f", s.mass/len(s.pts))*len(s.pts))
        for n, (p, f) in s.sel.items(): b += tag(n, bytes(1 if i in p else 0 for i in range(len(s.pts))) + bytes(1 if i in f else 0 for i in range(len(s.faces))))
        return b + tag("#EndOfFile#", b"") + struct.pack("<f", s.res)
def solids(name, inset=0):
    """simple closed shapes around the device, in millimetres"""
    flat = lambda pts, z: [(x, y, z) for x, y in pts]; e = inset
    if name == "sensor": return [(flat(H.ring(50-e, 10), 0), flat(H.ring(50-e, 10), 47-e))]
    if name == "recorder": q = H.rr(158-2*e, 104-2*e, 8, 1); return [(flat(q, 0), flat(q, 66-e))]
    if name == "handheld": loop = lambda x: [(x, y, max(e, z+H.AXIS)) for y, z in H.ring(H.ARM+4-e, 8)]; q = H.rr(136-2*e, 84-2*e, 11, 1); return [(flat(q, 94+e), flat(q, H.TOP-e)), (loop(-58+e), loop(58-e))]
    s = H.SPEC[name]; q = H.rr(s["W"]-2*e, s["H"]-2*e, s["r"], 1); w = s["stand"][0]/2-e; hy, L = H.hinge(name); g = H.stand_angle(name); m = Matrix.Translation((0, hy, -s["D"]/2-1.6)) @ Matrix.Rotation(g, 4, "X"); t = lambda z: [tuple(m @ __import__("mathutils").Vector(p)) for p in ((-w, 0, z), (w, 0, z), (w, -L+e, z), (-w, -L+e, z))]
    return [(flat(q, -s["D"]/2-.9+e), flat(q, s["D"]/2+.9-e)), (t(-1.6), t(1.6))]
def model(name, lo):
    pos, dire = to_game(name); tex = lambda m: (PATH+name+"_screen_co.paa", PATH+"screen.rvmat") if m == "screen" else (PATH+name+"_co.paa", PATH+name+".rvmat"); lods = []
    for res, ratio in ((1., 1), (2., .45), (4., .15)):
        o = lo.copy(); o.data = lo.data.copy(); bpy.context.scene.collection.objects.link(o)
        if ratio < 1: m = o.modifiers.new("d", "DECIMATE"); m.ratio = ratio; bpy.context.view_layer.objects.active = o; bpy.ops.object.select_all(action="DESELECT"); o.select_set(True); bpy.ops.object.modifier_apply(modifier="d")
        L = Lod(res).mesh(o, pos, dire, tex); L.props = [("autocenter", "0"), ("lodnoshadow", "1")]; lods.append(L)
    for res, mass, inset in ((1e4, 0, 1.5), (1e13, MASS[name], 0), (6e15, 0, 0), (7e15, 0, 0)):
        G = Lod(res)
        for i, (a, b) in enumerate(solids(name, inset)): G.prism([pos(p) for p in a], [pos(p) for p in b], f"component{i+1:02d}")
        G.mass = mass; G.props = [("autocenter", "0"), ("class", "thing"), ("map", "hide")] if mass else []; lods.append(G)
    if name == "handheld":
        # The one on an arm: its middle is the middle of the arm. Next to nothing to hit, so it stops no bullets and no aiming.
        up = np.array([0, H.AXIS*.001, 0]); worn = []
        for L in lods[:4]: W = Lod(L.res); W.__dict__.update(L.__dict__); W.pts = [p-up for p in L.pts]; worn.append(W)
        G = Lod(1e13); G.prism(*[[(x, y, z) for x, y in ((-.001, -.001), (.001, -.001), (.001, .001), (-.001, .001))] for z in (-.001, .001)], "component01"); G.mass = .01; G.props = [("autocenter", "0")]; worn.append(G)
        open(f"{OUT}/{name}_worn.p3d", "wb").write(struct.pack("<4sII", b"MLOD", 257, len(worn)) + b"".join(l.bytes() for l in worn))
    open(f"{OUT}/{name}.p3d", "wb").write(struct.pack("<4sII", b"MLOD", 257, len(lods)) + b"".join(l.bytes() for l in lods)); print(name, "triangles", [len(l.faces) for l in lods], "lowest point", round(min(p[1] for p in lods[0].pts)*1000, 2), "mm")
if __name__ == "__main__":
    # the lit screen: shines by itself, no more than a real one
    open(f"{OUT}/screen.rvmat", "w").write('ambient[] = {0.5, 0.5, 0.5, 1};\ndiffuse[] = {0.35, 0.35, 0.35, 1};\nforcedDiffuse[] = {0, 0, 0, 0};\nemmisive[] = {0.6, 0.6, 0.6, 1};\nspecular[] = {0.25, 0.26, 0.27, 1};\nspecularPower = 220;\nPixelShaderID = "Normal";\nVertexShaderID = "Basic";\n')
    for name in sys.argv[1:] or SIZE:
        lo, got = bake(name); textures(name, got); model(name, lo)
        if name in H.SPEC and os.path.exists(f"{PIC}/{SHOWS[name]}.png"): picture(name)
        bpy.ops.wm.save_as_mainfile(filepath=f"{TMP}/{name}.blend")
