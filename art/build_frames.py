"""Photographs the detailed 3D devices: the frame around the screen (straight from the front) and the pictures of the items.
Run: python3 art/build_frames.py [tablet handheld items], then art/convert.sh. Needs bpy."""
import os, sys
import numpy as np, bpy
from PIL import Image
from mathutils import Matrix
import hardware as H
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "png"); TMP = "/tmp/lodestar_frames"; os.makedirs(TMP, exist_ok=True); LIGHT = (((-420, 560, 300), 300, 1.9), ((160, 260, 900), 500, .55), ((520, -420, 240), 200, .25))   # low from the top left, so that every edge and the grain show
GLASS = (12, 14, 15)   # SCREEN in theme.hpp
def frame(name):
    s = H.SPEC[name]; H.reset(); H.make(name, True); fw, fh = s["frame"]; H.studio(1, .12, LIGHT); H.camera((0, 0, 900), ortho=s["W"]); f = f"{TMP}/{name}.png"; h = 1024 if "-small" in sys.argv else 2048 if name == "tablet" else 1536; H.shot(f, round(h*fw/fh), h, 20 if "-small" in sys.argv else 40)
    # a picture for the game: 2 to 1, with the lit part in the plain colour of the screen
    im = Image.open(f).convert("RGBA").resize((4096, 2048), Image.LANCZOS); a = np.asarray(im).copy(); x, y = 4096*s["sw"]/s["W"]/2, 2048*s["sh"]/s["H"]/2; a[round(1024-y):round(1024+y), round(2048-x):round(2048+x)] = GLASS+(255,); Image.fromarray(a).save(f"{OUT}/frame_{name}_ca.png")
def item(name):
    H.reset(); o = H.make(name, True); H.studio(.75, .3); up = name == "sensor"
    if up: o.data.transform(Matrix.Rotation(-np.pi/2, 4, "X"))
    P = np.array([v.co for v in o.data.vertices]); c = (P.max(0)+P.min(0))/2; r = np.ptp(P, 0).max(); H.camera([c[k]+((-1.3, -2.1, 2.7) if name == "handheld" else (-.55, .55, 2.6))[k]*r for k in range(3)], c, 80 if not up else 72); H.shot(f"{TMP}/item_{name}.png", 512, 512, 32); im = Image.open(f"{TMP}/item_{name}.png"); b = im.getbbox(); q = max(b[2]-b[0], b[3]-b[1])*1.04; m = ((b[0]+b[2])/2, (b[1]+b[3])/2)
    im.crop([round(v) for v in (m[0]-q/2, m[1]-q/2, m[0]+q/2, m[1]+q/2)]).resize((512, 512), Image.LANCZOS).save(f"{OUT}/item_{name}_ca.png")
if __name__ == "__main__":
    for n in [a for a in sys.argv[1:] if a[0] != "-"] or ("tablet", "handheld", "items"): [item(k) for k in ("tablet", "handheld", "sensor")] if n == "items" else frame(n)
