"""Draws what the pretend engine's interface would look like. An approximation of the game, for checking layout."""
import os, numpy as np
from PIL import Image, ImageDraw, ImageFont
import engine as g
H = os.path.dirname(os.path.abspath(__file__)); OUT = os.path.join(H, "pictures"); ART = os.path.join(H, "..", "art", "png"); FONT = os.environ.get("SYN_FONT", "/tmp/RobotoCondensed%5Bwght%5D.ttf")
SX, SY = 1600, 1200; cache = {}   # 4:3 pixels per unit
def font(px, bold):
    k = (int(px), bold)
    if k not in cache and bold == "mono": cache[k] = ImageFont.truetype(os.path.join(H, "..", "art", "src", "B612Mono-Bold.ttf"), max(6, int(px*.78)))
    if k not in cache:
        f = ImageFont.truetype(FONT, max(6, int(px))); f.set_variation_by_axes([700 if bold else 400]); cache[k] = f
    return cache[k]
def art(p):
    n = p.split("\\")[-1].replace(".paa", ".png")
    if n not in cache: cache[n] = Image.open(f"{ART}/{n}").convert("RGBA")
    return cache[n]
def col(c, d=(233, 236, 234, 255)): return tuple(int(max(0, min(1, x))*255) for x in c) if c else d
def tint(im, c):
    a = np.asarray(im).astype(float); a = a*np.array([max(0, min(1, x)) for x in c]); return Image.fromarray(a.astype("uint8"))
def lightmap(a, c, w, h, k):
    # Roughly the game's own map: pale ground, brown height lines, blue sea.
    p = np.array(a); o = np.zeros_like(p); o[:] = (223, 224, 214, 255); o[(p[..., 0] == 14)] = (199, 214, 222, 255); o[(p[..., 0] == 58)] = (205, 180, 150, 255); o[(p[..., 0] == 96)] = (170, 130, 90, 255); return Image.fromarray(o)
def mapimg(c, w, h):
    k = c.scale*g.K*c.rect[3]; xs = c.centre[0]+np.linspace(-.5, .5, w)*k*w/h; ys = c.centre[1]-np.linspace(-.5, .5, h)*k; X, Y = np.meshgrid(xs, ys)
    z = np.maximum(-20, 60*np.sin(X/700)*np.cos(Y/900)+45*np.sin((X+Y)/420)+25*np.cos(X/260-Y/330)+20); im = np.zeros((h, w, 4), "uint8"); im[:] = (20, 23, 23, 255); im[z < 0] = (14, 21, 25, 255)
    for st, cl in ((10, (58, 62, 57)), (50, (96, 100, 92))):
        q = np.floor(z/st); e = np.zeros_like(q, bool); e[1:] |= q[1:] != q[:-1]; e[:, 1:] |= q[:, 1:] != q[:, :-1]; im[e] = cl+(255,)
    a = Image.fromarray(im); return (lightmap(a, c, w, h, k) if "arma" in c.cls else a), k/h
def shot(w, name, m, disp=88100):
    wall = str(disp).startswith("lodestar_")
    os.makedirs(OUT, exist_ok=True); d = m.displays[disp]; sz = (1, 1) if wall else (g.N["safezonew"](m), g.N["safezoneh"](m)); x0, y0 = (0, 0) if wall else (g.N["safezonex"](m), g.N["safezoney"](m)); W, HH = (1600, 900) if wall else (int(sz[0]*SX*.75), int(sz[1]*SY*.75)); s = (W/sz[0], HH/sz[1])
    im = Image.new("RGBA", (W, HH), (92, 96, 90, 255)); warn = []
    for c in d.controls:
        if not c.show or (c.group and not c.group.show): continue
        gx, gy = (c.group.rect[0], c.group.rect[1]) if c.group else (x0*0, 0)
        x, y, cw, ch = c.rect; X, Y = int((x+gx-x0)*s[0]), int((y+gy-y0)*s[1]); w_, h_ = max(1, round(cw*s[0])), max(1, round(ch*s[1])); fd = 1-getattr(c, "fade", 0)
        if fd <= 0 or (not c.group and c.cls.startswith(("lodestar_text", "lodestar_hudtext", "lodestar_button")) and not c.text): continue
        if not c.group and c.cls == "lodestar_fill" or not c.group and "picture" in c.cls and c.text and "r2t" not in c.text and not getattr(c, "angle", 0):
            if c.cls == "lodestar_fill": q = Image.new("RGBA", (w_, h_), col(c.bg, (12, 14, 15, 255)))
            else:
                if "keep" in c.cls: k = min(w_, h_); X += (w_-k)//2; Y += (h_-k)//2; w_ = h_ = k
                q = tint(art(c.text).resize((w_, h_), Image.LANCZOS), c.color or [1, 1, 1, 1])
            if fd < 1: q = tint(q, [1, 1, 1, fd])
            cx, cy = max(0, -X), max(0, -Y)
            if cx < w_ and cy < h_ and X < W and Y < HH: im.alpha_composite(q.crop((cx, cy, min(w_, W-X), min(h_, HH-Y))), (max(0, X), max(0, Y)))
            continue
        lay = Image.new("RGBA", im.size, (0, 0, 0, 0)); dr = ImageDraw.Draw(lay); px = c.size*s[1]
        if c.cls == "lodestar_fill": dr.rectangle((X, Y, X+w_-1, Y+h_-1), fill=col(c.bg, (12, 14, 15, 255)))
        elif "picture" in c.cls:
            if "r2t" in c.text: dr.rectangle((X, Y, X+w_, Y+h_), fill=(70, 100, 120, 255)); dr.text((X+w_/2, Y+h_/2), "live picture", font=font(20, 0), anchor="mm")
            elif c.text:
                a = art(c.text)
                if "keep" in c.cls: q = min(w_, h_); X += (w_-q)//2; Y += (h_-q)//2; w_ = h_ = q
                a = a.resize((w_, h_), Image.LANCZOS); a = a.rotate(-getattr(c, "angle", 0), Image.BICUBIC); lay.paste(tint(a, c.color or [1, 1, 1, 1]), (X, Y))
        elif c.cls in ("lodestar_map", "lodestar_maparma", "lodestar_mapround"):
            a, mpp = mapimg(c, w_, h_); q = ImageDraw.Draw(a); P = lambda p: (w_/2+(p[0]-c.centre[0])/mpp, h_/2-(p[1]-c.centre[1])/mpp)
            for k, v in c.icons:
                if k == "tri":
                    for t in range(0, len(v[0]), 3): q.polygon([P(e) for e in v[0][t:t+3]], fill=col(v[1]))
                elif k == "ring": p = P(g.pos(v[0])); e = v[1]/mpp; q.ellipse((p[0]-e, p[1]-e, p[0]+e, p[1]+e), outline=col(v[4]), width=2)
                elif k == "line": q.line([P(g.pos(v[0])), P(g.pos(v[1]))], fill=col(v[2]), width=2)
                else:
                    p = P(g.pos(v[2])); z = max(4, int(v[3]*1.1)); ic = tint((art(v[0]) if "color(" not in v[0] else Image.new("RGBA", (8, 8))).resize((z, z), Image.LANCZOS), v[1]); ic = ic.rotate(-v[5]); a.alpha_composite(ic, (int(p[0]-z/2), int(p[1]-z/2))) if 0 < p[0]-z/2 < w_-z and 0 < p[1]-z/2 < h_-z else None
                    if len(v) > 6: q.text((p[0]+z*.6, p[1]), v[6], font=font(v[8]*s[1]*.55, 0), anchor="lm", fill=col(v[1]), stroke_width=2 if v[7] == 2 else 0, stroke_fill=(20, 20, 20, 255))
            lay.paste(a, (X, Y))
        elif c.cls == "lodestar_list":
            dr.rectangle((X, Y, X+w_, Y+h_), fill=(26, 30, 32, 200)); rh = px*1.35
            for i, r in enumerate(c.rows):
                t = Y+i*rh
                if t+rh > Y+h_: break
                sel = i == c.cur
                if sel: dr.rectangle((X, t, X+w_, t+rh), fill=(213, 218, 217, 255))
                k = (15, 18, 19, 255) if sel else col(r[3]); dr.text((X+6, t+rh/2), r[0], font=font(px, 0), anchor="lm", fill=k); dr.text((X+w_-6, t+rh/2), r[1], font=font(px, 0), anchor="rm", fill=k if sel else (154, 164, 166, 255))
                if dr.textlength(r[0]+r[1], font=font(px, 0)) > w_-16: warn.append("list row: "+r[0])
        elif c.cls == "lodestar_structured":
            t = Y
            for p, a in c.parts or []:
                if p == "\n": t += px*1.1; continue
                f = font(px, 0); line = ""
                for ch_ in p:
                    if dr.textlength(line+ch_, font=f) > w_: dr.text((X, t), line, font=f, fill=col(None)); line = ""; t += px*1.1
                    line += ch_
                dr.text((X, t), line, font=f, fill=(a[1] if a else col(None)))
            y1 = Y+int(c.group.rect[3]*s[1]); m_ = Image.new("L", im.size, 0); ImageDraw.Draw(m_).rectangle((0, Y, W, y1), fill=255); lay.putalpha(Image.fromarray(np.minimum(np.asarray(lay.split()[3]), np.asarray(m_))))
        elif c.text and (c.cls.startswith(("lodestar_text", "lodestar_hudtext")) or c.cls in ("lodestar_button", "lodestar_edit")):
            if c.bg and c.bg[3] > 0: dr.rectangle((X, Y, X+w_, Y+h_), fill=col(c.bg))
            f = font(px, "mono" if "Mono" in c.font else "Bold" in c.font); ink = col(c.color)
            if "multi" in c.cls:
                lines = []
                for para in c.text.split("\n"):
                    line = ""
                    for wd in para.split(" "):
                        if dr.textlength(line+" "+wd, font=f) > w_-8: lines.append(line); line = wd
                        else: line = (line+" "+wd).strip()
                    lines.append(line)
                if len(lines)*px*1.1 > h_+px*.4: warn.append("too many lines: "+c.text[:40])
                for i, l in enumerate(lines): dr.text((X+5, Y+i*px*1.1), l, font=f, fill=ink)
            else:
                if dr.textlength(c.text, font=f) > w_ and c.cls != "lodestar_edit": warn.append(f"too wide: {c.text!r}")
                al = "c" if "center" in c.cls or c.cls == "lodestar_button" else "r" if "right" in c.cls else "l"
                dr.text(({"l": X+5, "c": X+w_/2, "r": X+w_-5}[al], Y+h_/2), c.text, font=f, fill=ink, anchor={"l": "lm", "c": "mm", "r": "rm"}[al])
        if c.group and c.cls != "lodestar_structured":
            gr = c.group.rect; m_ = Image.new("L", im.size, 0); ImageDraw.Draw(m_).rectangle((int((gr[0]-x0)*s[0]), int((gr[1]-y0)*s[1]), int((gr[0]+gr[2]-x0)*s[0]), int((gr[1]+gr[3]-y0)*s[1])), fill=255); lay.putalpha(Image.fromarray(np.minimum(np.asarray(lay.split()[3]), np.asarray(m_))))
        im = Image.alpha_composite(im, lay)
    im.convert("RGB").save(f"{OUT}/{name}.png")
    if warn: print(name, "|", "; ".join(warn))
