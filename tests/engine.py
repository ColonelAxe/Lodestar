"""The pretend engine behind sqf.py: objects, network, interface and maps. Terrain is a made-up island."""
import math, random, functools
from sqf import *
W, E, G, C, UNK = (Side(x) for x in ("WEST", "EAST", "GUER", "CIV", "UNKNOWN"))
OBJNULL = Obj("null"); GRPNULL = Obj("gnull"); CTRLNULL = Obj("control", null=True, name="null"); DISPNULL = Obj("display", null=True, name="null")
def height(x, y): return max(-20, 60*math.sin(x/700)*math.cos(y/900)+45*math.sin((x+y)/420)+25*math.cos(x/260-y/330)+20)
class World:
    def __init__(s):
        s.t = 0.0; s.frame = 0; s.machines = []; s.objects = []; s.groups = []; s.ids = 0; s.mp = True; s.pip = True
        s.classes = {"land_laptop_unfolded_f": ("Laptop", ["screen"], ["laptop.paa"]), "item_laptop_unfolded": ("Laptop", [], []), "land_tripodscreen_01_large_f": ("Tripod Screen", ["Screen_1", "Camo_1"], ["b.paa", "a.paa"]),
            "land_campingtable_f": ("Camping Table", [], []), "land_mapboard_f": ("Map Board", ["camo"], ["m.paa"]), "optre_console": ("Bridge Console", ["camo1", "camo2"], ["x\\screens\\hull_co.paa", "x\\console_screen_co.paa"]), "optre_holotable": ("Holo Table", ["camo1"], ["h.paa"]), "optre_holo_pelican": ("Pelican (Holo)", [], []), "optre_holo_warthog": ("Warthog (Holo)", [], []), "optre_fc_holo_spectre_aa": ("Spectre (Holo)", [], []), "crate": ("Crate", ["camo"], ["c.paa"]), "b_mrap_01_f": ("Hunter", [], []), "b_uav_02_f": ("MQ-4A", [], []), "man": ("Rifleman", [], []), "lodestar_moduletable": ("t", [], []), "logic": ("Logic", [], []), "b_heli": ("Ghost Hawk", [], [])}
        s.cfg = {("cfgvehicles", "b_uav_02_f", "uavcameragunnerpos"): "laserstart", ("cfgvehicles", "b_uav_02_f", "uavcameragunnerdir"): "laserend"}
        s.bis = {}; s.maynil = {"lodestar_seenposts"}; s.sounds = []
    def group(s, side, name): g = Obj("group", side=side, name=name, units=[], wps=[]); s.groups.append(g); return g
    def spawn(s, cls, pos, kind="obj", dir=0, **k):
        s.ids += 1; tex = list(s.classes.get(cls.lower(), ("", [], []))[2])
        o = Obj(kind, cls=cls, pos=list(pos), dir=dir, alive=True, damage=0, id=s.ids, tex={}, basetex=tex, sync=[], grp=GRPNULL, veh=None, crew=[], items=[], player=False, life="HEALTHY", beh="AWARE", speed=0, owner=2, uav=False, side=UNK, kinds=set(), actions={}, name=cls, rank="PRIVATE", simple=False); o.__dict__.update(k); s.objects.append(o); return o
    def man(s, grp, name, pos, **k): u = s.spawn("Man", pos, "unit", grp=grp, side=grp.side, name=name, kinds={"man", "camanbase"}, **k); u.name = name; grp.units.append(u); return u
    def step(s, n=1, dt=.05):
        for _ in range(n):
            s.t += dt; s.frame += 1
            for m in s.machines:
                todo, m.next = m.next, []
                for f, a in todo: m.run(f, a)
                due = [x for x in m.later if x[0] <= s.t]; m.later = [x for x in m.later if x[0] > s.t]
                for _, f, a in due: m.run(f, a)
                m.drawn = []
                for p in list(m.pfh):
                    if s.t >= p[2] and p in m.pfh: p[2] = s.t+p[1]; m.run(p[0], [p[3], p[4]])
                if m.client:
                    for ev, c in m.meh:
                        if ev.lower() == "draw3d": m.run(c, [])
                    for d in list(m.displays.values()):
                        for c in list(d.controls):
                            if c.cls in ("lodestar_map", "lodestar_maparma", "lodestar_mapround") and visible(c): c.icons = []; [m.run(h, [c]) for h in c.ev.get("draw", [])]
def visible(c): return c.show and not c.null
def deref(v): return v
U, B, N = Machine.U, Machine.B, Machine.N
def u(*names, t=None):
    def d(f):
        def g(m, v):
            if t and tname(v) not in t.split(): raise SqfError(f"wrong type {tname(v)}, wants {t}")
            return f(m, v)
        for n in names: U[n.lower()] = g
        return f
    return d
def b(*names, l=None, r=None):
    def d(f):
        def g(m, a, c):
            if l and tname(a) not in l.split(): raise SqfError(f"wrong left type {tname(a)}, wants {l}")
            if r and tname(c) not in r.split(): raise SqfError(f"wrong right type {tname(c)}, wants {r}")
            return f(m, a, c)
        for n in names: B[n.lower()] = g
        return f
    return d
def n(name): return lambda f: N.__setitem__(name.lower(), f)
def eq(a, c, cs=True):
    if tname(a) != tname(c): return False
    if isinstance(a, list): return len(a) == len(c) and all(eq(x, y) for x, y in zip(a, c))
    if isinstance(a, HM): return set(a) == set(c) and all(eq(a[k], c[k]) for k in a)
    if isinstance(a, Obj): return a is c or (isnull(a) and isnull(c))
    if isinstance(a, str) and not cs: return a.lower() == c.lower()
    return a == c
def isnull(o): return o.kind in ("null", "gnull") or getattr(o, "null", False) or getattr(o, "deleted", False)
# --- operators
def num(f): return b_num.append(f)
for op, f in {"-": lambda a, c: [x-y for x, y in zip(a, c)] if isinstance(a, list) and False else a-c, "*": lambda a, c: a*c, "/": lambda a, c: a/c, "%": lambda a, c: math.fmod(a, c), "mod": lambda a, c: math.fmod(a, c), "min": min, "max": max, "^": pow, "atan2": lambda a, c: math.degrees(math.atan2(a, c))}.items():
    if op != "-": b(op, l="SCALAR", r="SCALAR")(lambda m, a, c, f=f: f(a, c))
@b("-", l="SCALAR ARRAY", r="SCALAR ARRAY")
def _(m, a, c):
    if tname(a) != tname(c): raise SqfError("mixed -")
    return [x for x in a if not any(eq(x, y) for y in c)] if isinstance(a, list) else a-c
@b("+")
def _(m, a, c):
    if tname(a) != tname(c) or tname(a) not in ("SCALAR", "STRING", "ARRAY"): raise SqfError(f"{tname(a)} + {tname(c)}")
    return a+c
for op, f in {"<": lambda a, c: a < c, ">": lambda a, c: a > c, "<=": lambda a, c: a <= c, ">=": lambda a, c: a >= c}.items(): b(op, l="SCALAR", r="SCALAR")(lambda m, a, c, f=f: f(a, c))
def cmp(m, a, c):
    if tname(a) != tname(c) and not ({tname(a), tname(c)} <= {"OBJECT"}): raise SqfError(f"== between {tname(a)} and {tname(c)}")
    if tname(a) in ("ARRAY", "CODE"): raise SqfError(f"== on {tname(a)}")
    return eq(a, c, False)
b("==")(cmp); b("!=")(lambda m, a, c: not cmp(m, a, c))
b("isEqualTo")(lambda m, a, c: eq(a, c)); b("isNotEqualTo")(lambda m, a, c: not eq(a, c)); b("isEqualType")(lambda m, a, c: tname(a) == tname(c)); b("isEqualTypeAll", l="ARRAY")(lambda m, a, c: all(tname(x) == tname(c) for x in a))
def boolof(m, c):
    v = m.run(c) if isinstance(c, Code) else c
    if not isinstance(v, bool): raise SqfError(f"not a bool: {tname(v)}")
    return v
b("&&", "and", l="BOOL", r="BOOL CODE")(lambda m, a, c: a and boolof(m, c)); b("||", "or", l="BOOL", r="BOOL CODE")(lambda m, a, c: a or boolof(m, c))
u("!", "not", t="BOOL")(lambda m, v: not v); u("-", t="SCALAR")(lambda m, v: -v); u("+", t="SCALAR ARRAY HASHMAP")(lambda m, v: dcopy(v))
def dcopy(v): return [dcopy(x) for x in v] if isinstance(v, list) else HM({k: dcopy(x) for k, x in v.items()}) if isinstance(v, HM) else v
# --- control flow
class If(Obj): pass
u("if", t="BOOL")(lambda m, v: Obj("if", c=v)); b("else", l="CODE", r="CODE")(lambda m, a, c: [a, c])
@b("then", l="IF")
def _(m, i, c):
    if isinstance(c, list): return m.run(c[0] if i.c else c[1])
    return m.run(c) if i.c else NIL
@b("exitWith", l="IF", r="CODE")
def _(m, i, c):
    if i.c: raise Exit(m.run(c))
    return NIL
def loop(m, items, code, var="_x"):
    r = NIL
    for i, (k, x) in enumerate(items):
        sc = {var: x} if var != "_x" else {"_x": x, "_foreachindex": i, **({"_x": k, "_y": x} if k is not None else {})}
        m.scopes.append(sc)
        try:
            for st in code.ast: r = m.stmt(st, code.src[0])
        except Exit as e: return e.v
        except Break: return NIL
        except Continue: pass
        finally: m.scopes.pop()
    return r
b("forEach", l="CODE", r="ARRAY HASHMAP")(lambda m, c, a: loop(m, [(None, x) for x in a] if isinstance(a, list) else list(a.items()), c))
u("for", t="STRING")(lambda m, v: Obj("for", v=v.lower(), step=1)); 
def setf(k): return lambda m, f, v: (setattr(f, k, v), f)[1]
b("from", l="FOR", r="SCALAR")(setf("a")); b("to", l="FOR", r="SCALAR")(setf("b")); b("step", l="FOR", r="SCALAR")(setf("step"))
u("while", t="CODE")(lambda m, v: Obj("while", c=v)); u("switch")(lambda m, v: Obj("switch", v=v, hit=False, done=None))
@b("do")
def _(m, f, c):
    if f.kind == "for":
        xs = []; x = f.a
        while (x <= f.b if f.step > 0 else x >= f.b): xs.append((None, x)); x += f.step
        return loop(m, xs, c, f.v)
    if f.kind == "while":
        k = 0
        while boolof(m, f.c):
            k += 1; loop(m, [(None, 0)], c, "_")
            if k > 9999: raise SqfError("endless loop")
        return NIL
    m.scopes.append({"@switch": f, })
    try:
        for st in c.ast: 
            m.stmt(st, c.src[0])
            if f.done is not None: break
    finally: m.scopes.pop()
    return m.run(f.done if f.done is not None else f.default) if (f.done or getattr(f, "default", None)) else NIL
def cur(m): return next(s["@switch"] for s in reversed(m.scopes) if "@switch" in s)
@u("case")
def _(m, v):
    f = cur(m); 
    if eq(v, f.v): f.hit = True
    return Obj("case", f=f)
@b(":", l="CASE", r="CODE")
def _(m, k, c):
    if k.f.hit and k.f.done is None: k.f.done = c
    return NIL
PREC[":"] = 4; N["true"] = lambda m: True; N["false"] = lambda m: False
@u("default", t="CODE")
def _(m, c): cur(m).default = c; return NIL
@n("continue")
def _(m): raise Continue()
@n("break")
def _(m): raise Break()
u("call", t="CODE")(lambda m, c: m.run(c)); 
def bcall(m, a, c):
    if callable(c): return c(m, a)
    if not isinstance(c, Code): raise SqfError(f"call on {tname(c)}")
    return m.run(c, a)
B["call"] = bcall; U["call"] = lambda m, c: c(m, []) if callable(c) else m.run(c)
def cond(m, c, x):
    m.scopes.append({"_x": x})
    try: return boolof(m, c)
    finally: m.scopes.pop()
@b("select", l="ARRAY STRING")
def _(m, a, i):
    if isinstance(a, str): return a[int(i[0]):int(i[0])+int(i[1])] if len(i) > 1 else a[int(i[0]):]
    if isinstance(i, bool): return a[int(i)]
    if isinstance(i, Code): return [x for x in list(a) if cond(m, i, x)]
    if isinstance(i, list): return a[int(i[0]):int(i[0])+int(i[1])]
    i = int(round(i))
    if i < 0: i += len(a)
    if i == len(a): return NIL
    if not 0 <= i < len(a): raise SqfError(f"zero divisor (index {i} of {len(a)})")
    return a[i]
b("apply", l="ARRAY", r="CODE")(lambda m, a, c: [m.run(c, NIL, {"_x": x}) for x in list(a)])
b("count", l="CODE", r="ARRAY")(lambda m, c, a: sum(cond(m, c, x) for x in list(a))); u("count", t="ARRAY STRING HASHMAP")(lambda m, v: len(v))
def params(m, a, spec):
    a = a if isinstance(a, list) else [a]; ok = True
    for i, p in enumerate(spec):
        v = a[i] if i < len(a) else NIL
        if isinstance(p, str): name, d, ty = p, NIL, None
        else: name, d, ty = p[0], p[1] if len(p) > 1 else NIL, p[2] if len(p) > 2 else None
        if v is NIL or (ty and tname(v) not in [tname(t) for t in ty]): v = d
        if name: m.scopes[-1][name.lower()] = v
    return ok
b("params")(params); u("params", t="ARRAY")(lambda m, sp: params(m, m.look("_this"), sp))
@b("param")
def _(m, a, p):
    p = p if isinstance(p, list) else [p]; i = int(p[0]); return a[i] if 0 <= i < len(a) and a[i] is not NIL else (p[1] if len(p) > 1 else NIL)
# --- arrays, strings, hashmaps
def push(m, a, x): a.append(x); return len(a)-1
b("pushBack", l="ARRAY")(push)
@b("pushBackUnique", l="ARRAY")
def _(m, a, x): return -1 if any(eq(x, y) for y in a) else push(m, a, x)
b("append", l="ARRAY", r="ARRAY")(lambda m, a, c: a.extend(c) or NIL)
@b("set")
def _(m, a, kv):
    if isinstance(a, HM): a[kv[0]] = kv[1]; return False
    while len(a) <= kv[0]: a.append(NIL)
    a[int(kv[0])] = kv[1]; return NIL
b("get", l="HASHMAP")(lambda m, a, k: a.get(k, NIL))
@b("getOrDefault", l="HASHMAP", r="ARRAY")
def _(m, a, p):
    if p[0] not in a and len(p) > 2 and p[2]: a[p[0]] = p[1]
    return a.get(p[0], p[1])
b("deleteAt", l="ARRAY HASHMAP")(lambda m, a, k: a.pop(k, NIL) if isinstance(a, HM) else (a.pop(int(k)) if 0 <= k < len(a) else NIL))
b("merge", l="HASHMAP", r="ARRAY")(lambda m, a, p: a.update({k: v for k, v in p[0].items() if (len(p) > 1 and p[1]) or k not in a}) or NIL)
u("keys", t="HASHMAP")(lambda m, v: list(v)); u("values", t="HASHMAP")(lambda m, v: list(v.values())); n("createHashMap")(lambda m: HM()); u("createHashMapFromArray", t="ARRAY")(lambda m, v: HM({k: x for k, x in v}))
b("in")(lambda m, x, a: (x in a) if isinstance(a, (HM, str)) else any(eq(x, y) for y in a)); b("find", l="ARRAY STRING")(lambda m, a, x: a.find(x) if isinstance(a, str) else next((i for i, y in enumerate(a) if eq(x, y)), -1))
b("findIf", l="ARRAY", r="CODE")(lambda m, a, c: next((i for i, x in enumerate(list(a)) if cond(m, c, x)), -1))
b("arrayIntersect", l="ARRAY", r="ARRAY")(lambda m, a, c: [x for i, x in enumerate(a) if any(eq(x, y) for y in c) and not any(eq(x, y) for y in a[:i])])
def key(v): return [key(x) for x in v if isinstance(x, (str, int, float, list))] if isinstance(v, list) else v
b("sort", l="ARRAY", r="BOOL")(lambda m, a, up: a.sort(key=lambda v: v if not isinstance(v, list) else v[0], reverse=not up) or NIL)
u("reverse", t="ARRAY")(lambda m, a: a.reverse() or NIL); b("resize", l="ARRAY", r="SCALAR")(lambda m, a, k: a.__delitem__(slice(int(k), None)) or NIL); u("selectMin", t="ARRAY")(lambda m, a: min(a) if a else NIL)
def fmt(v, top=False):
    if isinstance(v, bool): return "true" if v else "false"
    if isnum(v): return str(int(v)) if v == int(v) else f"{v:.6g}"
    if isinstance(v, list): return "["+",".join(fmt(x) for x in v)+"]"
    if isinstance(v, str) and not isinstance(v, (Side, Text)): return v if top else '"'+v+'"'
    return str(v)
@u("format", t="ARRAY")
def _(m, a):
    if any(x is NIL for x in a[1:]): raise SqfError("format got nothing")
    return re.sub(r"%(\d+)", lambda k: fmt(a[int(k[1])], True) if int(k[1]) < len(a) else "", a[0])
b("joinString", l="ARRAY", r="STRING")(lambda m, a, s: s.join(fmt(x, True) for x in a)); u("str")(lambda m, v: fmt(v)); u("toLowerANSI", "toLower", t="STRING")(lambda m, v: v.lower())
b("trim", l="STRING", r="ARRAY")(lambda m, s, p: s.strip(p[0])); n("endl")(lambda m: "\n"); u("parseNumber", t="STRING BOOL")(lambda m, v: float(v or 0))
u("text", t="STRING LOCATION")(lambda m, v: Text(v) if isinstance(v, str) else v.name); n("lineBreak")(lambda m: Text("\n")); u("composeText", t="ARRAY")(lambda m, a: Obj("text", parts=[(str(x), getattr(x, "attrs", None)) for x in a]))
def seta(m, t, a): t.attrs = a; return NIL
b("setAttributes", l="TEXT", r="ARRAY")(seta)
# --- numbers
for k, f in dict(floor=math.floor, ceil=math.ceil, round=lambda v: math.floor(v+.5), abs=abs, sqrt=math.sqrt, sin=lambda v: math.sin(math.radians(v)), cos=lambda v: math.cos(math.radians(v)), finite=math.isfinite).items(): u(k, t="SCALAR")(lambda m, v, f=f: f(v))
def vec(f): return lambda m, a, c: f(a, c)
add = lambda a, c: [x+y for x, y in zip(a, c)]; sub = lambda a, c: [x-y for x, y in zip(a, c)]; mag = lambda a: math.sqrt(sum(x*x for x in a)); norm = lambda a: [x/(mag(a) or 1) for x in a]
b("vectorAdd", l="ARRAY", r="ARRAY")(vec(add)); b("vectorMultiply", l="ARRAY", r="SCALAR")(lambda m, a, k: [x*k for x in a]); b("vectorDistance")(lambda m, a, c: mag(sub(a, c))); b("vectorFromTo")(lambda m, a, c: norm(sub(c, a)))
b("vectorCrossProduct")(lambda m, a, c: [a[1]*c[2]-a[2]*c[1], a[2]*c[0]-a[0]*c[2], a[0]*c[1]-a[1]*c[0]]); u("vectorMagnitude")(lambda m, a: mag(a)); u("vectorNormalized")(lambda m, a: norm(a))
# --- variables
def space(m, o):
    if o is MNS: return m.ns
    if o is UNS: return m.ui
    if o is PNS: return m.prof
    return m.lvars(o)
MNS, UNS, PNS = Obj("namespace", name="m"), Obj("namespace", name="ui"), Obj("namespace", name="p")
n("missionNamespace")(lambda m: MNS); n("uiNamespace")(lambda m: UNS); n("profileNamespace")(lambda m: PNS)
@b("getVariable")
def _(m, o, p):
    if isnull(o): return p[1] if isinstance(p, list) else NIL
    k, d = (p[0], p[1]) if isinstance(p, list) else (p, NIL); return space(m, o).get(k.lower(), d)
@b("setVariable")
def _(m, o, p):
    if isnull(o): raise SqfError("setVariable on null")
    space(m, o)[p[0].lower()] = p[1]
    if len(p) > 2 and p[2]:
        m.w.jip.append((o, p[0].lower(), dcopy(p[1])))
        for k in m.w.machines:
            if k is not m: k.lvars(o)[p[0].lower()] = dcopy(p[1])
    return NIL
@u("publicVariable", t="STRING")
def _(m, v):
    m.w.jip = [j for j in m.w.jip if not (j[0] is MNS and j[1] == v.lower())]+[(MNS, v.lower(), dcopy(m.ns[v.lower()]))]
    for k in m.w.machines:
        if k is not m: k.ns[v.lower()] = dcopy(m.ns[v.lower()])
    return NIL
World.jip = []
@b("remoteExecCall", r="ARRAY")
def _(m, a, p):
    f, t = p[0].lower(), p[1]; t = t if isinstance(t, list) else [t]; own = {x if isnum(x) else x.owner for x in t}
    for k in m.w.machines:
        if k.owner in own or 0 in own:
            k.w.net = getattr(k.w, "net", 0)+1; old = (k.reo, k.remote); k.reo, k.remote = m.owner, True
            try: k.run(k.ns[f], dcopy(a) if k is not m else a) if f in k.ns else k.B[f](k, *a)  # a command of the game itself
            finally: k.reo, k.remote = old
    return NIL
n("isRemoteExecuted")(lambda m: m.remote); n("remoteExecutedOwner")(lambda m: m.reo); n("isServer")(lambda m: m.server); n("hasInterface")(lambda m: m.client); n("isMultiplayer")(lambda m: m.w.mp)
# --- objects
n("player")(lambda m: m.player or OBJNULL); n("objNull")(lambda m: OBJNULL); n("grpNull")(lambda m: GRPNULL); n("controlNull")(lambda m: CTRLNULL); n("displayNull")(lambda m: DISPNULL); n("curatorCamera")(lambda m: getattr(m, "zeus", None) or OBJNULL)
for k, v in dict(west=W, east=E, independent=G, resistance=G, civilian=C, sideUnknown=UNK).items(): N[k.lower()] = lambda m, v=v: v
u("isNull")(lambda m, o: isnull(o)); u("alive", t="OBJECT")(lambda m, o: not isnull(o) and o.alive); u("typeOf", t="OBJECT")(lambda m, o: getattr(o, "cls", "")); u("name", t="OBJECT")(lambda m, o: getattr(o, "name", "Error: No unit"))
u("group", t="OBJECT")(lambda m, o: getattr(o, "grp", GRPNULL)); u("units", t="GROUP OBJECT")(lambda m, g: list(getattr(g if g.kind in ("group", "gnull") else g.grp, "units", []))); u("leader", t="GROUP")(lambda m, g: g.units[0] if g.kind == "group" and g.units else OBJNULL)
u("side", t="OBJECT GROUP")(lambda m, o: getattr(o, "side", UNK)); u("groupId", t="GROUP")(lambda m, g: getattr(g, "name", "")); n("allGroups")(lambda m: list(m.w.groups)); n("allUnits")(lambda m: [o for o in m.w.objects if o.kind == "unit" and o.alive]); n("allPlayers")(lambda m: [o for o in m.w.objects if o.player])
n("allUnitsUAV")(lambda m: [o for o in m.w.objects if o.uav]); u("unitIsUAV", t="OBJECT")(lambda m, o: getattr(o, "uav", False)); u("isPlayer")(lambda m, o: o.player); u("owner", t="OBJECT")(lambda m, o: o.owner)
u("vehicle", t="OBJECT")(lambda m, o: getattr(o, "veh", None) or o); u("objectParent", t="OBJECT")(lambda m, o: getattr(o, "veh", None) or OBJNULL)
for k in ("driver", "gunner", "commander"): u(k, t="OBJECT")(lambda m, o, k=k: o.crew[1] if k == "gunner" and len(o.crew) > 1 else o.crew[0] if o.crew else OBJNULL)
u("items", "assignedItems", t="OBJECT")(lambda m, o: list(o.items)); U["assigneditems"] = lambda m, o: []; u("lifeState", t="OBJECT")(lambda m, o: o.life); u("damage", t="OBJECT")(lambda m, o: o.damage); u("behaviour", t="OBJECT")(lambda m, o: o.beh); u("speed", t="OBJECT")(lambda m, o: o.speed); u("rank", t="OBJECT")(lambda m, o: o.rank)
b("isKindOf", l="OBJECT STRING", r="STRING")(lambda m, o, k: False if isinstance(o, str) or isnull(o) else k.lower() in o.kinds or k.lower() == o.cls.lower()); u("isSimpleObject", t="OBJECT")(lambda m, o: o.simple); u("synchronizedObjects", t="OBJECT")(lambda m, o: list(o.sync)); u("entities", "allMissionObjects")(lambda m, k: [o for o in m.w.objects if k.lower() in o.kinds or o.cls.lower() == k.lower()])
def pos(o):
    if isinstance(o, list): return (o+[0])[:3]
    if isnull(o): return [0, 0, 0]
    return list((o.veh or o).pos)
for k in ("getPosWorld", "getPosASL", "getPosASLVisual", "getPosWorldVisual", "getPosVisual", "getPosATLVisual", "getPos", "eyePos"): u(k, t="OBJECT")(lambda m, o: pos(o))
b("distance", l="OBJECT ARRAY", r="OBJECT ARRAY")(lambda m, a, c: 1e10 if any(isinstance(x, Obj) and isnull(x) for x in (a, c)) else mag(sub(pos(a), pos(c)))); b("distance2D", l="OBJECT ARRAY", r="OBJECT ARRAY")(lambda m, a, c: mag(sub(pos(a)[:2], pos(c)[:2])))
u("getDir", "getDirVisual", t="OBJECT")(lambda m, o: (o.veh or o).dir); vd = lambda o: [math.sin(math.radians(o.dir)), math.cos(math.radians(o.dir)), 0]
u("vectorDir", "vectorDirVisual", "eyeDirection", "getCameraViewDirection", t="OBJECT")(lambda m, o: vd(o)); u("vectorUp")(lambda m, o: [0, 0, 1]); u("ASLToAGL", "AGLToASL", t="ARRAY")(lambda m, p: list(p)); u("getTerrainHeightASL", t="ARRAY")(lambda m, p: height(p[0], p[1])); n("worldSize")(lambda m: 8192)
b("modelToWorldVisualWorld", "modelToWorldWorld", "modelToWorldVisual", l="OBJECT", r="ARRAY")(lambda m, o, p: add(o.pos, p)); b("selectionPosition", l="OBJECT", r="STRING")(lambda m, o, s: {"laserstart": [0, 0, -1], "laserend": [0, .5, -2], "head": [0, 0, 1.7]}.get(s.lower(), [0, 0, 0])); u("boundingBoxReal")(lambda m, o: [[-.2, -.2, -.1], [.2, .2, .1], 1])
def w2s(m, p):
    e, o = pos(m.player), m.player.veh or m.player; a = math.radians(o.dir); x, y, z = [p[i]-e[i] for i in range(3)]; fw, rt = x*math.sin(a)+y*math.cos(a), x*math.cos(a)-y*math.sin(a)
    if fw <= 0: return []
    ro = math.radians(getattr(o, "roll", 0)); sx, sy = rt/fw, z/fw; sx, sy = sx*math.cos(ro)-sy*math.sin(ro), sx*math.sin(ro)+sy*math.cos(ro)
    return [.5+sx*.975, .5-sy*1.3]
u("mapGridPosition", t="OBJECT ARRAY")(lambda m, o: "%03d%03d" % (pos(o)[0]//100, pos(o)[1]//100)); u("worldToScreen")(w2s); u("positionCameraToWorld")(lambda m, p: ATL(m.player, p) if hasattr(m.player, "look") else add(pos(m.player), [vd(m.player.veh or m.player)[i]*p[2] for i in range(3)])); u("nearestObjects")(lambda m, a: sorted([o for o in m.w.objects if mag(sub(pos(o), pos(a[0]))) <= a[2]], key=lambda o: mag(sub(pos(o), pos(a[0])))) if len(a[1]) != 1 or a[1][0].lower() not in ("landvehicle", "air", "house", "strategic", "nonstrategic") else [o for o in m.w.objects if a[1][0].lower() in o.kinds and mag(sub(pos(o)[:2], pos(a[0])[:2])) <= a[2]])
@u("createVehicle", t="ARRAY")
def _(m, a):
    o = m.w.spawn(a[0], a[1])
    if a[0].startswith("LODESTAR_Prop"): o.kinds = {"lodestar_proptablet", a[0].lower()}; [k.run(k.ns["lodestar_fnc_propinit"], [o]) for k in m.w.machines]
    return o
u("velocity", t="OBJECT")(lambda m, o: [x*(o.veh or o).speed/3.6 for x in vd(o.veh or o)])
u("fullCrew", t="OBJECT")(lambda m, o: [[c, "driver" if i == 0 else "gunner" if i == 1 else "cargo", -1, [] if i == 0 else [0] if i == 1 else [], False, OBJNULL, ""] for i, c in enumerate(o.crew)])
u("nearestLocations", t="ARRAY")(lambda m, a: [Obj("location", null=False, name="Agia Marina", at=[2600, 2700, 0])] if "NameCity" in a[1] else []); u("locationPosition")(lambda m, l: list(l.at))
b("ctrlMapWorldToScreen")(lambda m, c, p: [c.rect[0]+c.rect[2]/2+(p[0]-c.centre[0])/(c.scale*K*4/3), c.rect[1]+c.rect[3]/2-(p[1]-c.centre[1])/(c.scale*K)])
b("displayAddEventHandler")(lambda m, d, a: d.__dict__.setdefault("ev", {}).setdefault(a[0].lower(), []).append(a[1]) or 0)
u("effectiveCommander", t="OBJECT")(lambda m, o: o.crew[0] if o.crew else o)
u("configProperties", t="ARRAY")(lambda m, a: [1] if a[0][-1].lower() == "mfd" and any("pelican" in str(x).lower() for x in a[0]) else [])
u("configSourceAddonList")(lambda m, c: ["OPTRE_Hud"])
u("allVariables")(lambda m, x: list(m.ui)); u("ctrlFontHeight", t="CONTROL")(lambda m, c: c.size); u("ctrlClassName", t="CONTROL")(lambda m, c: ""); u("allControls")(lambda m, d: d.controls); u("ctrlFade")(lambda m, c: getattr(c, "fade", 0))
u("ASLToATL", t="ARRAY")(lambda m, p: [p[0], p[1], p[2]-height(p[0], p[1])]); u("getPosATL")(lambda m, o: [o.pos[0], o.pos[1], 0]); b("enableSimulationGlobal")(lambda m, o, v: NIL); b("setDir")(lambda m, o, d: setattr(o, "dir", d % 360) or NIL)
b("setUserActionText", l="OBJECT", r="ARRAY")(lambda m, o, a: o.actions[m.owner][int(a[0])].__setitem__(0, a[1]) or NIL)
u("getAssignedCuratorLogic")(lambda m, o: getattr(o, "curator", None) or OBJNULL); b("addCuratorEditableObjects")(lambda m, c, a: c.__dict__.setdefault("edit", []).extend(a[0]) or NIL); n("allCurators")(lambda m: [o.curator for o in m.w.objects if getattr(o, "curator", None)])
u("local")(lambda m, o: o.owner == m.owner); b("removeItem", l="OBJECT", r="STRING")(lambda m, o, i: i in o.items and o.items.remove(i) or NIL); b("addItem", l="OBJECT", r="STRING")(lambda m, o, i: o.items.append(i) or NIL); b("canAdd", l="OBJECT", r="STRING")(lambda m, o, i: not getattr(o, "full", False)); b("addItemCargoGlobal")(lambda m, o, a: o.items.append(a[0]) or NIL)
b("isEqualTypeArray", l="ARRAY", r="ARRAY")(lambda m, a, k: len(a) == len(k) and all(isinstance(x, str) == isinstance(y, str) for x, y in zip(a, k)))
b("nearEntities")(lambda m, p, a: [o for o in m.w.objects if o.kinds & {k.lower() for k in a[0]} and not (o.veh and o.veh is not o) and mag(sub(pos(o), pos(p))) <= a[1]])
u("isObjectHidden")(lambda m, o: m.owner in getattr(o, "hiddenon", ())); b("checkVisibility")(lambda m, i, a: 1); u("primaryWeapon")(lambda m, o: "arifle_MX_F"); u("getObjectFOV")(lambda m, o: .75); u("currentVisionMode")(lambda m, o: 0); b("drawArrow")(lambda m, c, a: NIL); n("dialog")(lambda m: 88100 in m.displays and not m.displays[88100].null)
u("trim", t="STRING")(lambda m, a: a.strip())
n("getMousePosition")(lambda m: list(getattr(m, "mouse", [.5, .5])))
b("setVectorDirAndUp")(lambda m, o, v: NIL); b("setPosWorld", "setPosASL")(lambda m, o, p: setattr(o, "pos", list(p)) or NIL)
@u("deleteVehicle")
def _(m, o): o.deleted = True; o.alive = False; m.w.objects.remove(o); return NIL
u("getObjectTextures", t="OBJECT")(lambda m, o: [o.tex.get((m.owner, i), t) for i, t in enumerate(o.basetex)])
@b("setObjectTexture", l="OBJECT", r="ARRAY")
def _(m, o, p):
    o.tex[(m.owner, p[0])] = p[1]; k = re.match(r'#\(rgb,\d+,\d+,1\)ui\("(\w+)","(\w+)"\)$', p[1])
    if k and k[2] not in m.displays: m.displays[k[2]] = screen_display(k[2])
    return NIL
b("addAction", l="OBJECT", r="ARRAY")(lambda m, o, a: o.actions.setdefault(m.owner, []).append(a) or len(o.actions[m.owner])-1)
u("waypoints")(lambda m, g: [[g, i] for i in range(len(g.wps))]); u("deleteWaypoint")(lambda m, w: w[0].wps.pop(w[1]) and NIL); b("addWaypoint")(lambda m, g, p: g.wps.append([p[0], ""]) or [g, len(g.wps)-1]); b("setWaypointType")(lambda m, w, t: w[0].wps[w[1]].__setitem__(1, t) or NIL)
# --- config
class Cfg(tuple): pass
n("configFile")(lambda m: Cfg()); b(">>")(lambda m, c, k: Cfg(c+(k.lower(),))); u("configOf", t="OBJECT")(lambda m, o: Cfg(("cfgvehicles", o.cls.lower())))
u("getText")(lambda m, c: "uiNamespace setVariable ['OPTRE_eye', _this select 0]" if c[-1].lower() == "onload" else ({"name": MK[c[1]][0], "markerclass": MK[c[1]][1], "icon": "x\\mark_rally_ca.paa"}.get(c[-1], "")) if c[0] == "cfgmarkers" and c[1] in MK else m.w.classes.get(c[1], ("",))[0] if c[-1] == "displayname" else m.w.cfg.get(tuple(c), "")); u("getArray")(lambda m, c: list(m.w.classes.get(c[1], ("", []))[1]) if c[-1] == "hiddenselections" else []); u("isClass")(lambda m, c: (any("cfgmoves" in str(x).lower() for x in c) and "nonwnon" in str(c[-1]).lower()) or c[1] in (MK if c[0] == "cfgmarkers" else CO if c[0] == "cfgmarkercolors" else m.w.classes))
# --- time, messages
n("CBA_missionTime")(lambda m: m.w.t); n("diag_tickTime")(lambda m: m.w.t); n("dayTime")(lambda m: 12.5); n("visibleMap")(lambda m: False); n("cameraOn")(lambda m: m.steer.veh or m.steer if getattr(m, "steer", None) else m.player.veh or m.player); n("isPiPEnabled")(lambda m: m.w.pip)
for k in ("hint", "systemChat"): u(k, t="STRING")(lambda m, v, k=k: m.log.append((k, v)) or NIL)
u("diag_log")(lambda m, v: m.log.append(("log", str(v))) or NIL); u("playSound", t="STRING")(lambda m, v: m.log.append(("sound", v)) or NIL); u("keyName")(lambda m, v: '"K"'); u("addMissionEventHandler")(lambda m, a: m.meh.append(a) or 0)
b("ctrlMapSetPosition", l="CONTROL", r="ARRAY")(lambda m, c, r: setattr(c, "synced", True) or NIL); n("visibleGPS")(lambda m: getattr(m, "gps", False)); u("infoPanel")(lambda m, s: ["EmptyDisplay", "EmptyDisplayComponent"]); u("selectMax")(lambda m, a: max(a)); u("selectMin")(lambda m, a: min(a)); b("worldToModel", l="OBJECT", r="ARRAY")(lambda m, o, p: sub(p, o.pos))
n("shownHUD")(lambda m: list(getattr(m, "hudmask", [True]*11))); u("showHUD")(lambda m, a: setattr(m, "hudmask", list(a)) or NIL); u("isBleeding")(lambda m, o: False); u("currentZeroing")(lambda m, o: 200); u("stance")(lambda m, o: getattr(o, "stand", "CROUCH")); u("currentThrowable")(lambda m, o: ["HandGrenade", "HandGrenadeMuzzle", [1, 0]])
u("weaponState")(lambda m, o: list(getattr(o, "gun", ["arifle_MX_F", "arifle_MX_F", "Single", "30Rnd_mag", 30, 0, 0]))); u("magazines")(lambda m, o: ["HandGrenade", "HandGrenade", "30Rnd_mag"]); u("magazinesAmmo")(lambda m, o: [["30Rnd_mag", 30], ["30Rnd_mag", 12], ["HandGrenade", 1]]); u("compatibleMagazines")(lambda m, a: ["30Rnd_mag"])
@u("lineIntersectsSurfaces")
def _(m, a):
    for o in m.w.objects:
        if "holotable" in o.cls.lower():
            x, y = a[0][0]-o.pos[0], a[0][1]-o.pos[1]
            if -.9 <= x <= 1.1 and -.6 <= y <= .7: return [[[a[0][0], a[0][1], o.pos[2]+.4], [0, 0, 1], o, o]]
            if abs(x) <= 1.1 and abs(y) <= .7: return [[[a[0][0], a[0][1], o.pos[2]-.4], [0, 0, 1], o, o]]
    if a[1][2] < a[0][2]-1: return [[[a[0][0], a[0][1], height(a[0][0], a[0][1])], [0, 0, 1], OBJNULL, OBJNULL]]
    return []
u("toString", t="ARRAY")(lambda m, a: "".join(chr(int(x)) for x in a)); b("toFixed")(lambda m, v, d: "%.*f" % (int(d), v)); b("setGroupIdGlobal", l="GROUP", r="ARRAY")(lambda m, g, a: setattr(g, "name", a[0]) or NIL)
b("insert", l="ARRAY", r="ARRAY")(lambda m, a, p: a.__setitem__(slice(int(p[0]), int(p[0])), p[1]) or NIL)
for k in ("drawIcon3D", "drawLine3D"): u(k, t="ARRAY")(lambda m, a, k=k: m.drawn.append((k, a)) or NIL)
# --- vehicles, wind, landing
u("crew", t="OBJECT")(lambda m, o: list(o.crew) if o.kind != "unit" else [o]); n("vehicles")(lambda m: [o for o in m.w.objects if o.kinds & {"landvehicle", "air", "ship"}]); u("fuel", t="OBJECT")(lambda m, o: getattr(o, "fuel", 1)); u("canMove", t="OBJECT")(lambda m, o: getattr(o, "canmove", True))
b("getFriend", l="SIDE", r="SIDE")(lambda m, a, c: 1 if a is c or C in (a, c) else 0); n("wind")(lambda m: list(getattr(m.w, "wind", [0, 0, 0]))); u("surfaceIsWater", t="ARRAY")(lambda m, p: height(p[0], p[1]) < 0); u("isTouchingGround")(lambda m, o: getattr(o, "ground", False)); u("sizeOf", t="STRING")(lambda m, s: 12)
u("getAllHitPointsDamage", t="OBJECT")(lambda m, o: [list(getattr(o, "hits", {})), [], list(getattr(o, "hits", {}).values())]); u("magazinesAllTurrets", t="OBJECT")(lambda m, o: [[k, [0], v, 1, 2] for k, v in getattr(o, "mags", [])])
u("nearestTerrainObjects", t="ARRAY")(lambda m, a: [o for o in getattr(m.w, "trees", []) if o.type in a[1] and mag(sub(pos(o)[:2], pos(a[0])[:2])) <= a[2]])
b("drawEllipse", l="CONTROL", r="ARRAY")(lambda m, c, a: c.icons.append(("ring", a)) or NIL)
# --- calls and version check
def bare(what): return lambda m, o: o.__dict__.setdefault("off", set()).add(what) or NIL
for k_ in ("removeAllWeapons", "removeAllAssignedItems", "removeHeadgear", "removeGoggles", "removeVest", "removeBackpack"): u(k_, t="OBJECT")(bare(k_))
u("uniform", t="OBJECT")(lambda m, o: "U_Test"); b("forceAddUniform", l="OBJECT", r="STRING")(lambda m, o, v: setattr(o, "suit", v) or NIL)
n("is3DEN")(lambda m: False); n("getLoadedModsInfo")(lambda m: getattr(m.w, "mods", [["Lodestar", "@Lodestar_Test", False, False]])); b("spawn", r="CODE")(lambda m, a, c: m.log.append(("spawn", a)) or NIL)
u("uiSleep")(lambda m, v: NIL); u("getLoadedMods")(lambda m, v: [])
# --- drones
def rc(m, who, u_):
    if isnull(who): u_.pilot = None; m.steer = None
    elif isnull(u_): m.steer = None; [setattr(o, "pilot", None) for o in m.w.objects if getattr(o, "pilot", None) is who]
    else: u_.pilot = who; m.steer = u_
    return NIL
b("remoteControl", l="OBJECT", r="OBJECT")(rc); b("switchCamera", l="OBJECT", r="STRING")(lambda m, o, v: setattr(m, "view", (o, v)) or NIL); n("cameraView")(lambda m: getattr(m, "view", (0, "INTERNAL"))[1])
u("UAVControl", t="OBJECT")(lambda m, o: [x for i, c in enumerate(o.crew[:2]) if getattr(c, "pilot", None) for x in (c.pilot, ("DRIVER", "GUNNER")[i])] or [OBJNULL, ""]); b("removeAction", l="OBJECT", r="SCALAR")(lambda m, o, i: o.__dict__.setdefault("removed", []).append(i) or NIL)
u("currentWaypoint", t="GROUP")(lambda m, g: 0); u("waypointPosition", t="ARRAY")(lambda m, w: [*w[0].wps[w[1]][0][:2], 0]); u("waypointType", t="ARRAY")(lambda m, w: w[0].wps[w[1]][1]); b("setWaypointLoiterAltitude", l="ARRAY", r="SCALAR")(lambda m, w, v: setattr(w[0], "loiter", v) or NIL); b("setWaypointLoiterRadius", l="ARRAY", r="SCALAR")(lambda m, w, v: NIL)
b("weaponsTurret", l="OBJECT", r="ARRAY")(lambda m, o, t: list(getattr(o, "guns", []))); b("flyInHeight", l="OBJECT", r="SCALAR ARRAY")(lambda m, o, v: setattr(o, "wanted", v) or NIL); b("setAutonomous", l="OBJECT", r="BOOL")(lambda m, o, v: True)
# --- mission maker kit
u("triggerActivated", t="OBJECT")(lambda m, o: getattr(o, "fired", False)); u("compile", t="STRING")(lambda m, x: Code(Parser(x, m, "compile").block(""), ("compile", 1))); b("hideObjectGlobal", l="OBJECT", r="BOOL")(lambda m, o, v: setattr(o, "hiddenall", v) or NIL)
# --- campaign
n("systemTime")(lambda m: [2026, 12, 30, 20, 0, 0, 0]); n("briefingName")(lambda m: getattr(m.w, "mission", "Harvest One")); n("missionName")(lambda m: "harvest"); n("saveProfileNamespace")(lambda m: setattr(m, "saved", getattr(m, "saved", 0)+1) or NIL)
b("inAreaArray", l="ARRAY", r="ARRAY")(lambda m, a, r: [o for o in a if mag(sub(pos(o)[:2], pos(r[0])[:2])) <= r[1]])
# --- squads
def ATL(o, p): q = [o.pos[i]+o.eye[i]+o.look[i]*p[2] for i in range(3)]; return q
b("setCurrentWaypoint", "doFollow", "setWaypointBehaviour", "setWaypointCombatMode", "setWaypointSpeed")(lambda m, a, c: NIL)
def kill(w, o, by=None):
    o.alive = False; o.damage = 1
    for m in w.machines:
        for ev, c in m.meh:
            if ev.lower() == "entitykilled": m.run(c, [o, by or OBJNULL, by or OBJNULL, True])
# --- hologram calls
def cvl(m, c, p):
    o = m.w.spawn(c, p); o.owner = m.owner; o.localto = m.owner
    if c == "Man": o.kinds = {"man", "camanbase"}
    return o
b("createVehicleLocal", l="STRING", r="ARRAY")(cvl); n("diag_deltaTime")(lambda m: .05); u("random")(lambda m, x: x/2); u("playSound3D", t="ARRAY")(lambda m, a: m.log.append(("sound3d", a[0].split("\\")[-1])) or NIL)
def hid(m, o, v): s = o.__dict__.setdefault("hiddenon", set()); (s.add if v else s.discard)(m.owner); return NIL
b("hideObject", l="OBJECT", r="BOOL")(hid); u("animationState", t="OBJECT")(lambda m, o: getattr(o, "anim", "amovpercmstpsraswrfldnon"))
def swm(m, o, a):
    if o.owner != m.owner: raise SqfError("switchMove needs a local unit")
    o.anim = a; return NIL
b("switchMove", l="OBJECT", r="STRING")(swm); u("getUnitLoadout", t="OBJECT")(lambda m, o: ["loadout", o.id]); b("setUnitLoadout", l="OBJECT", r="ARRAY")(lambda m, o, v: setattr(o, "loadout", v) or NIL)
b("attachTo", l="OBJECT", r="ARRAY")(lambda m, o, a: setattr(o, "attached", a[0]) or NIL); u("backpackContainer", t="OBJECT")(lambda m, o: OBJNULL)
b("allowDamage", "disableCollisionWith", "setLightColor", "setLightAmbient", "setLightIntensity", "setLightAttenuation", "setLightDayLight")(lambda m, a, c: NIL); b("setObjectMaterial", l="OBJECT", r="ARRAY")(lambda m, o, a: setattr(o, "mat", a[1]) or NIL)
# --- cameras
b("camCreate")(lambda m, c, p: m.w.spawn("camera", p, "camera")); b("cameraEffect", "camSetFov", "camCommit", "setPiPEffect")(lambda m, a, c: NIL)
def camd(m, c): m.w.objects.remove(c); return NIL
u("camDestroy")(camd)
# --- interface
class Ctl(Obj): pass
def control(d, cls, group=None): 
    c = Obj("control", cls=cls.lower(), disp=d, group=group, rect=[0, 0, 0, 0], text="", color=None, bg=None, show=True, null=False, ev={}, rows=[], cur=-1, size=.04, font="", scale=.1, centre=[0, 0], enabled=True, icons=[], sel=None, parts=None, name=cls, idc=-1); d.controls.append(c); return c
def screen_display(name):
    d = Obj("display", null=False, controls=[], name=name, cls="LODESTAR_Screen")
    for i, (cl, r) in {3: ("lodestar_map", [.013, .12, .974, .757]), 9: ("lodestar_picture", [0, 0, 1, 1]), 8: ("lodestar_textright", [.485, .016, .5, .076]), 10: ("lodestar_fill", [0, 0, 1, .014]), 11: ("lodestar_fill", [0, .986, 1, .014]), 12: ("lodestar_fill", [0, 0, .008, 1]), 13: ("lodestar_fill", [.992, 0, .008, 1]), 1: ("lodestar_text", [.012, .005, .42, .085]), 6: ("lodestar_text", [.012, .91, .5, .085]), 2: ("lodestar_textright", [.59, .91, .4, .085]), 4: ("lodestar_picturekeep", [.35, .2, .3, .42]), 5: ("lodestar_textcenter", [.05, .68, .9, .12]), 7: ("lodestar_textmulti", [.04, .15, .92, .7]), **{k+i: (cl, [.013, .12, .4, .3] if k == 30 else [0, 0, 0, 0]) for k, cl in ((20, "lodestar_picture"), (30, "lodestar_map"), (40, "lodestar_textmulti"), (50, "lodestar_text")) for i in range(4)}}.items():
        c = control(d, cl); c.idc = i; c.rect = r; c.size = .06; c.text = {4: "emblem_ca.paa", 9: "wall_ca.paa"}.get(i, "")
    for i, (cl, r) in {60: ("lodestar_fill", [.013, .12, .974, .757]), 61: ("lodestar_picturekeep", [.33, .14, .34, .4]), 62: ("lodestar_textcenter", [.03, .55, .94, .1]), 63: ("lodestar_textcenter", [.03, .66, .94, .1]), 64: ("lodestar_fill", [.05, .835, 0, .018]), **{70+k: ("lodestar_text", [.03, .135+.056*k, .6, .055]) for k in range(12)}, **{90+k: ("lodestar_textright", [.5, .135+.056*k, .47, .055]) for k in range(12)}}.items():
        c = control(d, cl); c.idc = i; c.rect = r; c.size = {62: .07, 63: .055}.get(i, .042); c.font = "EtelkaMono"; c.show = False
    return d
n("safeZoneX")(lambda m: -.3889); n("safeZoneY")(lambda m: -.3333); n("safeZoneW")(lambda m: 1.7778); n("safeZoneH")(lambda m: 1.3333*1.25)
n("pixelW")(lambda m: 1/1600); n("pixelH")(lambda m: 1/1200)
N["safezonex"] = lambda m: .5-N["safezonew"](m)/2; N["safezoney"] = lambda m: .5-N["safezoneh"](m)/2; N["safezonew"] = lambda m: N["safezoneh"](m)*4/3
def mk(m, name, cls): d = Obj("display", null=False, controls=[], name=name, cls=cls); m.displays[name] = d; return d
u("createDialog", t="STRING")(lambda m, c: bool(mk(m, 88100, c)))
u("findDisplay")(lambda m, i: m.displays.get(i, DISPNULL))
@b("closeDisplay")
def _(m, d, c):
    [m.run(h, [d, c]) for h in getattr(d, "ev", {}).get("unload", [])]
    d.null = True; [setattr(x, "null", True) for x in d.controls]; m.displays.pop(d.name, None); return NIL
vv = lambda f: (lambda m, a, c: [f(p, q) for p, q in zip(a, c)])
b("vectorDiff", l="ARRAY", r="ARRAY")(vv(lambda p, q: p-q)); b("vectorDotProduct", l="ARRAY", r="ARRAY")(lambda m, a, c: sum(p*q for p, q in zip(a, c))); n("nil")(lambda m: None); u("selectionNames", t="OBJECT")(lambda m, o: [])
b("getDir", l="OBJECT ARRAY", r="OBJECT ARRAY")(lambda m, a, c: math.degrees(math.atan2(pos(c)[0]-pos(a)[0], pos(c)[1]-pos(a)[1])) % 360); b("getPos", l="ARRAY OBJECT", r="ARRAY")(lambda m, o, a: [pos(o)[0]+a[0]*math.sin(math.radians(a[1])), pos(o)[1]+a[0]*math.cos(math.radians(a[1])), 0])
@u("createSimpleObject", t="ARRAY")
def _(m, a): o = m.w.spawn(a[0], a[1], kind="obj"); o.simple = True; return o
b("setObjectScale", l="OBJECT")(lambda m, o, v: setattr(o, "scale", v) or NIL)
u("getPlayerUID", t="OBJECT")(lambda m, o: "uid%d" % o.owner if getattr(o, "player", False) else ""); n("pixelH")(lambda m: 1/1080); u("ctrlSetFocus", t="CONTROL")(lambda m, c: NIL); b("ctrlSetTooltip", l="CONTROL", r="STRING")(lambda m, c, t: setattr(c, "tip", t) or NIL); u("ctrlScrollValues", t="CONTROL")(lambda m, c: [0, 0]); b("drawTriangle", l="CONTROL", r="ARRAY")(lambda m, c, a: c.icons.append(("tri", a)) or NIL)
b("splitString")(lambda m, a, x: [t for t in __import__("re").split("["+__import__("re").escape(x)+"]", a) if t]); b("boundingBoxReal")(lambda m, k, o: [[-1.2, -.8, -.5], [1.2, .8, .6], 1])
u("configName")(lambda m, c: c[-1])
u("getNumber")(lambda m, c: 30 if c[-1] == "count" else 2); MK = {"b_inf": ("Infantry", "NATO"), "hd_flag": ("Flag", "Military"), "mil_arrow": ("Arrow", "Military"), "hd_warning": ("Warning", "Military")}; CO = ["colorred", "colorblue", "colorgreen", "coloryellow", "colorblack", "colorwhite", "colororange", "colorpink", "colorbrown", "colorkhaki"]
b("configClasses")(lambda m, q, c: ([c+("OPTRE_Visor",)] if getattr(m.w, "optre", 0) else []) if c[-1].lower() in ("rsctitles", "cfgpatches") else [Cfg(c+(k,)) for k in (MK if c[-1] == "cfgmarkers" else CO if c[-1] == "cfgmarkercolors" else m.w.classes)])
def cc(m, d, p):
    if isnull(d): raise SqfError("ctrlCreate on null display")
    return control(d, p[0], p[2] if len(p) > 2 else None)
b("ctrlCreate", l="DISPLAY", r="ARRAY")(cc); b("displayCtrl")(lambda m, d, i: CTRLNULL if isnull(d) else next((c for c in d.controls if c.idc == i), CTRLNULL)); u("ctrlParent")(lambda m, c: c.disp if not c.null else DISPNULL)
@u("ctrlDelete", t="CONTROL")
def _(m, c):
    if not c.null: c.null = True; c.disp.controls.remove(c); [k.__setattr__("null", True) or c.disp.controls.remove(k) for k in list(c.disp.controls) if k.group is c]
    return NIL
def setp(m, c, p):
    if any(not math.isfinite(x) for x in p): raise SqfError("bad position")
    c.rect[:len(p)] = p; return NIL
b("ctrlSetPosition", l="CONTROL", r="ARRAY")(lambda m, c, v: (setattr(c, "moved", m.w.t), setp(m, c, v))[1]); b("ctrlSetAngle")(lambda m, c, v: setattr(c, "angle", v[0]) or NIL); u("ctrlShown", t="CONTROL")(lambda m, c: bool(c.show)); b("ctrlCommit", "ctrlSetScrollValues")(lambda m, c, v: NIL); u("ctrlPosition", t="CONTROL")(lambda m, c: list(c.rect))
def st(k, t): return lambda m, c, v: (None if isnull(c) else setattr(c, k, v)) or NIL
for nme, k, t in [("ctrlSetText", "text", "STRING"), ("ctrlSetTextColor", "color", "ARRAY"), ("ctrlSetBackgroundColor", "bg", "ARRAY"), ("ctrlSetFontHeight", "size", "SCALAR"), ("ctrlSetFont", "font", "STRING"), ("ctrlShow", "show", "BOOL"), ("ctrlEnable", "enabled", "BOOL"), ("ctrlSetTooltip", "tip", "STRING")]: b(nme, l="CONTROL", r=t)(st(k, t))
@b("ctrlSetStructuredText", l="CONTROL", r="TEXT")
def _(m, c, v): c.parts = v.parts; return NIL
u("ctrlText", t="CONTROL")(lambda m, c: c.text); u("ctrlTextHeight")(lambda m, c: c.size*1.1*sum((1+int(len(q)*.44*c.size*1200/(c.rect[2]*1600))) for q in "".join(p for p, _ in c.parts or []).split("\n"))); b("ctrlAddEventHandler", l="CONTROL", r="ARRAY")(lambda m, c, e: c.ev.setdefault(e[0].lower(), []).append(e[1]) or 0)
u("lbClear")(lambda m, c: c.rows.clear() or NIL); b("lbAdd", r="STRING")(lambda m, c, t: c.rows.append([t, "", "", None]) or len(c.rows)-1)
for nme, k in [("lbSetTextRight", 1), ("lbSetData", 2), ("lbSetColor", 3)]: b(nme, r="ARRAY")(lambda m, c, p, k=k: c.rows[p[0]].__setitem__(k, p[1]) or NIL)
b("lbData")(lambda m, c, i: c.rows[i][2])
@b("lbSetCurSel")
def _(m, c, i): 
    c.cur = i; [m.run(h, [c, i]) for h in c.ev.get("lbselchanged", [])]; return NIL
u("displayUpdate")(lambda m, d: setattr(d, "updated", m.w.t) or NIL)
# maps: scale 1 shows a height of 20 km per screen height
K = 20000
def s2w(m, c, p):
    x, y, w, h = c.rect; k = c.scale*K
    if getattr(c, "moved", -1) == m.w.t: return [7000+(p[0]-x-w/2)*k*4/3, 7000-(p[1]-y-h/2)*k]  # as in the game: no true answer in the frame a map is made or resized
    return [c.centre[0]+(p[0]-x-w/2)*k*4/3*1, c.centre[1]-(p[1]-y-h/2)*k]
b("ctrlMapScreenToWorld", l="CONTROL")(s2w); u("ctrlMapScale")(lambda m, c: c.scale); u("ctrlMapAnimClear", "ctrlMapAnimCommit")(lambda m, c: NIL)
@b("ctrlMapAnimAdd")
def _(m, c, p): c.scale = p[1]; c.centre = pos(p[2])[:2]; return NIL
b("drawIcon", l="CONTROL", r="ARRAY")(lambda m, c, a: c.icons.append(("icon", a)) or NIL); b("drawLine", l="CONTROL", r="ARRAY")(lambda m, c, a: c.icons.append(("line", a)) or NIL)
# HUD layer
b("cutRsc")(lambda m, l, a: m.run(m.ns["lodestar_fnc_"+a[0].split("_")[1].lower()+"create"], [mk(m, a[0].split("_")[1].lower(), a[0])]) or NIL)
def cut(m, l, a): 
    d = m.displays.pop({7: "hud", 8: "cockpit", 9: "drone"}[l], None)
    if d: d.null = True
    return NIL
b("cutText")(cut)
# library functions
def lib(w):
    F = {}
    def addp(m, a): m.pfn = getattr(m, "pfn", 0)+1; m.pfh.append([a[0], a[1], 0, a[2] if len(a) > 2 else [], m.pfn]); return m.pfn
    F["cba_fnc_addperframehandler"] = addp
    F["cba_fnc_removeperframehandler"] = lambda m, a: setattr(m, "pfh", [p for p in m.pfh if p[4] != a[0]]) or True
    F["cba_fnc_execnextframe"] = lambda m, a: m.next.append((a[0], a[1] if len(a) > 1 else [])) or NIL
    F["cba_fnc_waitandexecute"] = lambda m, a: m.later.append((m.w.t+a[2], a[0], a[1])) or NIL
    F["cba_fnc_addsetting"] = lambda m, a: m.ns.setdefault(a[0].lower(), a[4] if a[1] not in ("SLIDER", "LIST") else a[4][2] if a[1] == "SLIDER" else a[4][0][a[4][2]]) and NIL
    F["cba_fnc_addkeybind"] = lambda m, a: m.keys.__setitem__(a[1], a) or NIL
    F["cba_fnc_getkeybind"] = lambda m, a: [0, 1, 2, 3, 4, m.keys[a[1]][5]]
    F["bis_fnc_colorconfigtorgba"] = lambda m, a: [.8, .3, .2, 1]
    F["cba_fnc_localevent"] = lambda m, a: m.log.append(("event", a)) or NIL; F["bis_fnc_holdactionadd"] = lambda m, a: a[0].actions.setdefault(m.owner, []).append(a) or 1; F["bis_fnc_endmissionserver"] = lambda m, a: m.log.append(("end", a)) or True
    F["bis_fnc_sortby"] = lambda m, a: sorted(a[0], key=lambda x: m.run(a[2], NIL, {"_x": x}))
    F["bis_fnc_timetostring"] = lambda m, a: "%02d:%02d" % (a[0], a[0]*60 % 60)
    F["bis_fnc_admin"] = lambda m, a: 0; F["bis_fnc_rsclayer"] = lambda m, a: 8 if "cockpit" in str(a).lower() else 9 if "drone" in str(a).lower() else 7
    F["bis_fnc_rankparams"] = lambda m, a: a[0].title()
    w.bis = F
def join(w, root, server=False, client=True, owner=2):
    m = Machine(w, root, server, client, owner); w.machines.append(m); lib(w); w.maynil |= {"_entry"}
    for o, k, v in w.jip: space(m, o)[k] = dcopy(v)
    return m
def boot(m, quiet=False):
    m.run(m.ns["lodestar_fnc_preinit"]); m.run(m.ns["lodestar_fnc_postinit"])
    m.ns["lodestar_booton"] = False  # the start-up has its own checks
    if not quiet:  # most checks look at the full visor in the panel style, as a player could set it
        sqf(m, '''["lines", false] call LODESTAR_fnc_setPref; private _shown = createHashMapFromArray (["compass", "health", "weapon", "squad", "grenades"] apply {[_x, [-1, -1, 1, false]]});
        ["layoutFOOT", _shown] call LODESTAR_fnc_setPref; ["layoutDRIVE", createHashMapFromArray [["compass", [-1, -1, 1, false]], ["health", [-1, -1, 1, false]]]] call LODESTAR_fnc_setPref; ["layoutFLY", createHashMapFromArray [["health", [-1, -1, 1, false]]]] call LODESTAR_fnc_setPref;''')
def sqf(m, src): return m.run(Code(Parser(src, m, "test").block(""), ("test", 1)))
def click(m, text, d=88100):
    dd = m.displays[d]; b = [c for c in dd.controls if c.cls == "lodestar_button" and c.show]; c = [c for c in b if c.text.strip() == text] or [c for c in b if getattr(c, "tip", "") == text]
    if not c: raise AssertionError(f"no button {text!r}: {[c.text for c in dd.controls if c.cls=='lodestar_button']}")
    assert c[-1].enabled, f"{text} is off"
    for h in c[-1].ev["buttonclick"]: m.run(h, [c[-1]])
def rows(m, li): return [r[:3] for r in m.lvars(li)["lodestar_rows"][0]]
def choose(m, li, text):
    i = [r[0] for r in rows(m, li)].index(text); bt = m.lvars(li)["lodestar_plates"][i][-1][0]
    for h in bt.ev["buttonclick"]: m.run(h, [bt])
def lists(m): return [c for c in ctrls(m, "lodestar_scroll") if "lodestar_rows" in m.lvars(c)]
def mapclick(m, c, wpos):
    x, y, w, h = c.rect; k = c.scale*K; sx = x+w/2+(wpos[0]-c.centre[0])/(k*4/3); sy = y+h/2-(wpos[1]-c.centre[1])/k
    for e in c.ev.get("mousebuttonclick", []): m.run(e, [c, 0, sx, sy, False, False, False])
def ctrls(m, cls, d=88100): return [c for c in m.displays[d].controls if c.cls == cls and c.show and (c.text or getattr(c, "tip", "") not in ("Close", "All apps", "Back"))]
def key(m, tip): [m.run(h, [c]) for c in [c for c in m.displays[88100].controls if getattr(c, "tip", "") == tip][:1] for h in c.ev["buttonclick"]]  # a key on the casing
u("flatten", t="ARRAY")(lambda m, a: [y for x in a for y in (U["flatten"][0][1](m, x) if isinstance(x, list) else [x])]) if 0 else None
def flat(a): return [y for x in a for y in (flat(x) if isinstance(x, list) else [x])]
u("flatten", t="ARRAY")(lambda m, a: flat(a)); b("ctrlSetFade", l="CONTROL", r="SCALAR")(lambda m, c, v: setattr(c, "fade", v) or NIL)
u("ctrlType", t="CONTROL")(lambda m, c: 101 if "map" in c.cls else 15 if "scroll" in c.cls else 1 if "button" in c.cls else 0)
u("toUpperANSI", t="STRING")(lambda m, x: x.upper()); u("toArray", t="STRING")(lambda m, x: [ord(q) for q in x]); u("toString", t="ARRAY")(lambda m, x: "".join(chr(int(q)) for q in x))
n("worldName")(lambda m: "Stratis"); u("fileExists", t="STRING")(lambda m, f: f in getattr(m.w, "files", ())); u("roleDescription", t="OBJECT")(lambda m, o: getattr(o, "role", "")); u("faction", t="OBJECT")(lambda m, o: "BLU_F")
b("say3D", l="OBJECT")(lambda m, o, a: m.log.append(("sound3d", a[0] if isinstance(a, list) else a)) or NIL)
_isc = U["isclass"]
def _font(m, c): return True if c[0] == "cfgfontfamilies" else (_isc(m, c) if callable(_isc) else _isc[0][1](m, c))
U["isclass"] = _font if callable(_isc) else [(t_[0], _font) + tuple(t_[2:]) for t_ in _isc[:1]]
U["isnil"] = None
# --- things that hang on a bone. A man can have bones: {name: place in his own space} and a frame: how his forearm bone is turned (right, dir, up)
def cross(a, c): return [a[1]*c[2]-a[2]*c[1], a[2]*c[0]-a[0]*c[2], a[0]*c[1]-a[1]*c[0]]
def bone(o): return o.parent.frame if getattr(o, "parent", None) is not None and hasattr(o.parent, "frame") else [[1, 0, 0], [0, 1, 0], [0, 0, 1]]
def turned(o, v): F = bone(o); return [sum(v[k]*F[k][i] for k in range(3)) for i in range(3)]
def hung(o): p = o.parent; return add(add(p.pos, p.bones["leftforearm"]), turned(o, o.offset))
_at = B.get("attachto")
@b("attachTo", l="OBJECT", r="ARRAY")
def _(m, o, a):
    if _at: _at(m, o, a)
    o.parent, o.offset, o.look = a[0], list(a[1]), [[0, 1, 0], [0, 0, 1]]; o.size = 1; return NIL
u("attachedTo", t="OBJECT")(lambda m, o: getattr(o, "parent", None) or OBJNULL)
_mw, _vd, _vu, _sp, _del = B["modeltoworldvisualworld"], U["vectordirvisual"], U["vectorup"], B["selectionposition"], U["deletevehicle"]
B["modeltoworldvisualworld"] = lambda m, o, p: add(hung(o), p) if getattr(o, "parent", None) else _mw(m, o, p)
U["vectordirvisual"] = lambda m, o: turned(o, o.look[0]) if getattr(o, "parent", None) else _vd(m, o)
U["vectorupvisual"] = lambda m, o: turned(o, o.look[1]) if getattr(o, "parent", None) else _vu(m, o)
B["selectionposition"] = lambda m, o, k: list(o.bones.get(k.lower(), [0, 0, 0])) if hasattr(o, "bones") else _sp(m, o, k)
U["deletevehicle"] = lambda m, o: NIL if isnull(o) else _del(m, o)
b("setVectorDirAndUp", r="ARRAY")(lambda m, o, v: setattr(o, "look", [list(v[0]), list(v[1])]) or setattr(o, "size", 1) or NIL); b("setObjectScale", l="OBJECT", r="SCALAR")(lambda m, o, k: setattr(o, "size", k) or setattr(o, "scale", k) or NIL)
u("uniform", t="OBJECT")(lambda m, o: getattr(o, "suit", "U_B_CombatUniform_mcam"))
# --- classes of other mods, only when a check fills them: w.parents = {class: what it is built on}, w.kindof = {class: {"air", ...}}, w.patches = [addon names] ---
def par(m): return getattr(m.w, "parents", {})
_isc2, _kin, _ccl, _ = U["isclass"], B["iskindof"], B["configclasses"], U["getnumber"]
U["isclass"] = lambda m, c: len(c) > 1 and (c[1] in par(m) if len(c) == 2 and c[1] in par(m) else _isc2(m, c))
u("inheritsFrom")(lambda m, c: Cfg((c[0], par(m)[c[1]].lower())) if len(c) == 2 and par(m).get(c[1]) else Cfg())
B["iskindof"] = lambda m, o, k: k.lower() in getattr(m.w, "kindof", {}).get(o.lower(), ()) if isinstance(o, str) else _kin(m, o, k)
B["configclasses"] = lambda m, q, c: [Cfg(c+(k,)) for k in m.w.patches] + _ccl(m, q, c) if c[-1] == "cfgpatches" and hasattr(m.w, "patches") else _ccl(m, q, c)
u("vest", t="OBJECT")(lambda m, o: getattr(o, "vest", "")); u("headgear", t="OBJECT")(lambda m, o: getattr(o, "headgear", ""))
u("createVehicleCrew", t="OBJECT")(lambda m, o: NIL); u("createGroup", t="ARRAY SIDE")(lambda m, a: m.w.group(a[0] if isinstance(a, list) else a, "")); b("joinSilent", l="ARRAY", r="GROUP")(lambda m, a, g: NIL); b("setGroupIdGlobal", l="GROUP", r="ARRAY")(lambda m, g, a: setattr(g, "name", a[0]) or NIL)
