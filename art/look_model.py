"""Reads a finished .p3d back and renders it with its own textures, to check what the game gets.
Run: python3 art/look_model.py name out.png [front|back|close|far] [lod]"""
import struct, sys, os
import numpy as np, bpy
import hardware as H, build_model as B
name, out, side = sys.argv[1:4]; lod = int(sys.argv[4]) if len(sys.argv) > 4 else 0
b = open(f"{B.OUT}/{name}.p3d", "rb").read(); i = 12; H.reset()
def text(i): j = b.index(b"\0", i); return b[i:j].decode(), j+1
for k in range(lod+1):
    np_, nn, nf = struct.unpack("<III", b[i+12:i+24]); i += 28; pts = [struct.unpack("<fff", b[i+16*q:i+16*q+12]) for q in range(np_)]; i += 16*np_; nor = [struct.unpack("<fff", b[i+12*q:i+12*q+12]) for q in range(nn)]; i += 12*nn; faces = []
    for _ in range(nf):
        n = struct.unpack("<I", b[i:i+4])[0]; c = [struct.unpack("<IIff", b[i+4+16*q:i+20+16*q]) for q in range(n)]; t, j = text(i+72); m, i = text(j); faces.append((c, t, m))
    i += 4
    while True:
        t, j = text(i+1); n = struct.unpack("<I", b[j:j+4])[0]; i = j+4+n
        if t == "#EndOfFile#": break
    i += 4
# game axes to Blender: mirror z, which also turns the faces the right way round (their order points inwards in the game)
me = bpy.data.meshes.new("m"); P = [(p[0]*1000, p[1]*1000, -p[2]*1000) for p in pts]; me.from_pydata(P, [], [[q[0] for q in f[0]] for f in faces]); uv = me.uv_layers.new(); mats = sorted({f[2] for f in faces})
for q, (p, f) in enumerate(zip(me.polygons, faces)):
    p.material_index = mats.index(f[2]); p.use_smooth = True
    for l, c in zip(p.loop_indices, f[0]): uv.data[l].uv = (c[2], 1-c[3])
me.normals_split_custom_set([(-nor[c[1]][0], -nor[c[1]][1], nor[c[1]][2]) for f in faces for c in f[0]]); wrong = sum(1 for p, f in zip(me.polygons, faces) if p.normal.dot((-nor[f[0][0][1]][0], -nor[f[0][0][1]][1], nor[f[0][0][1]][2])) < 0); print("faces inside out:", wrong, "of", len(faces))
for m in mats:
    k = bpy.data.materials.new(m); k.use_nodes = True; n, l = k.node_tree.nodes, k.node_tree.links; p = n["Principled BSDF"]
    def tex(kind, data=True):
        t = n.new("ShaderNodeTexImage"); t.image = bpy.data.images.load(f"{B.TMP}/{name}_{kind}.png"); t.image.colorspace_settings.name = "Non-Color" if data else "sRGB"; return t
    if m.endswith("screen.rvmat"):
        if os.path.exists(f"{B.TMP}/{name}_screen.png"): t = tex("screen", False); l.new(t.outputs[0], p.inputs["Emission Color"]); p.inputs["Emission Strength"].default_value = .8
        p.inputs["Base Color"].default_value = (.01, .01, .01, 1); p.inputs["Roughness"].default_value = .1
    else:
        s = n.new("ShaderNodeSeparateColor"); l.new(tex("smdi").outputs[0], s.inputs[0]); inv = n.new("ShaderNodeMath"); inv.operation = "SUBTRACT"; inv.inputs[0].default_value = 1; l.new(s.outputs[2], inv.inputs[1]); l.new(inv.outputs[0], p.inputs["Roughness"])
        a = n.new("ShaderNodeSeparateColor"); l.new(tex("as").outputs[0], a.inputs[0]); mu = n.new("ShaderNodeVectorMath"); mu.operation = "SCALE"; l.new(tex("co", False).outputs[0], mu.inputs[0]); l.new(a.outputs[1], mu.inputs["Scale"]); l.new(mu.outputs[0], p.inputs["Base Color"]); l.new(s.outputs[1], p.inputs["Metallic"]) if 0 else None
        nm = n.new("ShaderNodeNormalMap"); sp = n.new("ShaderNodeSeparateColor"); co = n.new("ShaderNodeCombineColor"); g = n.new("ShaderNodeMath"); g.operation = "SUBTRACT"; g.inputs[0].default_value = 1; l.new(tex("normal").outputs[0], sp.inputs[0]); l.new(sp.outputs[0], co.inputs[0]); l.new(sp.outputs[1], g.inputs[1]); l.new(g.outputs[0], co.inputs[1]); l.new(sp.outputs[2], co.inputs[2]); l.new(co.outputs[0], nm.inputs["Color"]); l.new(nm.outputs[0], p.inputs["Normal"])
    me.materials.append(k)
o = bpy.data.objects.new("m", me); bpy.context.scene.collection.objects.link(o); H.studio(); c = [(max(x[k] for x in P)+min(x[k] for x in P))/2 for k in range(3)]; r = max(max(x[k] for x in P)-min(x[k] for x in P) for k in range(3))
d = {"front": (-.9, .75, 2.4), "back": (1.1, .7, -2.3), "close": (-.35, .5, 1.1), "far": (-1.1, 1.2, 3.1)}[side]; H.camera([c[k]+d[k]*r for k in range(3)], c, 70); H.shot(out, 1000, 700, 24)
