"""A small SQF interpreter with a pretend Arma engine, for checking Lodestar without the game.
It is strict: undefined variables, unknown commands and wrong types raise errors. It is NOT Arma: it proves
logic, permissions and layout, not how the real engine draws or behaves."""
import math, os, re, copy
class SqfError(Exception): pass
class Exit(Exception):
    def __init__(s, v): s.v = v
class Break(Exception): pass
class Continue(Exception): pass
class Nil:
    def __repr__(s): return "nil"
NIL = Nil()
class Code:
    def __init__(s, ast, src): s.ast, s.src = ast, src
    def __deepcopy__(s, m): return s
class Side(str):
    def __deepcopy__(s, m): return s
class Obj:
    def __init__(s, kind="obj", **k): s.kind = kind; s.vars = {}; s.__dict__.update(k)
    def __deepcopy__(s, m): return s
    def __repr__(s): return f"<{s.kind} {getattr(s,'name',getattr(s,'cls',''))}>"
class HM(dict): pass
class Text(str): attrs = None
def isnum(v): return isinstance(v, (int, float)) and not isinstance(v, bool)
def tname(v):
    if v is NIL: return "NIL"
    if isinstance(v, bool): return "BOOL"
    if isnum(v): return "SCALAR"
    if isinstance(v, Text): return "TEXT"
    if isinstance(v, Side): return "SIDE"
    if isinstance(v, str): return "STRING"
    if isinstance(v, HM): return "HASHMAP"
    if isinstance(v, list): return "ARRAY"
    if isinstance(v, Code): return "CODE"
    if isinstance(v, Obj): return {"null": "OBJECT", "unit": "OBJECT", "obj": "OBJECT", "logic": "OBJECT", "group": "GROUP", "gnull": "GROUP"}.get(v.kind, v.kind.upper())
    return type(v).__name__

# ---------------------------------------------------------------- preprocessor
def preprocess(path, root, defs=None):
    top = defs is None; defs = {} if top else defs; out = []
    src = open(path, encoding="utf-8").read()
    src = re.sub(r'\\\n', ' ', src)
    src = strip_comments(src)
    for line in src.split("\n"):
        m = re.match(r'\s*#include\s+"([^"]+)"', line)
        if m: preprocess(os.path.normpath(os.path.join(os.path.dirname(path), m[1].replace("\\", "/"))), root, defs); out.append(""); continue
        m = re.match(r'\s*#define\s+(\w+)(\(([^)]*)\))?\s*(.*)', line)
        if m: defs[m[1]] = ([a.strip() for a in m[3].split(",")] if m[2] else None, m[4].strip()); out.append(""); continue
        out.append(expand(line, defs) if top else "")
    return "\n".join(out)
def strip_comments(s):
    return re.sub(r'"(?:[^"]|"")*"|\'(?:[^\']|\'\')*\'|//[^\n]*|/\*.*?\*/', lambda m: m[0] if m[0][0] in "\"'" else "\n"*m[0].count("\n"), s, flags=re.S)
def expand(line, defs, depth=0):
    if depth > 10: return line
    out = ""; i = 0; changed = False
    while i < len(line):
        c = line[i]
        if c in "\"'":
            j = i+1
            while j < len(line) and line[j] != c: j += 1
            out += line[i:j+1]; i = j+1; continue
        m = re.match(r'[A-Za-z_]\w*', line[i:])
        if m:
            w = m[0]; i += len(w)
            if w in defs:
                params, body = defs[w]
                if params is None: out += body; changed = True; continue
                if i < len(line) and line[i] == "(":
                    d = 0; args = [""]
                    while True:
                        ch = line[i]; i += 1
                        if ch == "(":
                            d += 1
                            if d == 1: continue
                        if ch == ")":
                            d -= 1
                            if d == 0: break
                        if ch == "," and d == 1: args.append(""); continue
                        args[-1] += ch
                    b = body
                    for p, a in zip(params, args):
                        b = re.sub(rf'(?<!#)#{p}\b', lambda _: '"' + expand(a.strip(), defs) + '"', b)
                        b = re.sub(rf'(?<![A-Za-z0-9])(##)?{p}(##)?(?![A-Za-z0-9]|_(?!ca))', lambda _: a.strip(), b)
                    out += b; changed = True; continue
            out += w; continue
        m = re.match(r'\d[\w.]*', line[i:])
        if m: out += m[0]; i += len(m[0]); continue
        out += c; i += 1
    return expand(out, defs, depth+1) if changed else out

# ---------------------------------------------------------------- parser
TOK = re.compile(r'\s*(?:(?P<num>0x[0-9a-fA-F]+|(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?)|(?P<str>"(?:[^"]|"")*"|\'(?:[^\']|\'\')*\')|(?P<id>[A-Za-z_]\w*)|(?P<op>&&|\|\||==|!=|<=|>=|>>|[-+*/%^<>=!(){}\[\];,:#]))')
PREC = {"||": 1, "or": 1, "&&": 2, "and": 2, "==": 3, "!=": 3, "<": 3, ">": 3, "<=": 3, ">=": 3, ">>": 3, "else": 5, "+": 6, "-": 6, "min": 6, "max": 6, "*": 7, "/": 7, "%": 7, "mod": 7, "atan2": 7, "^": 8, "#": 9}
def lex(src):
    toks = []; p = 0; line = 1
    while True:
        m = TOK.match(src, p)
        if not m:
            if src[p:].strip(): raise SqfError(f"cannot read: {src[p:p+40]!r} line {src[:p].count(chr(10))+1}")
            break
        line += src.count("\n", p, m.end()); p = m.end(); k = m.lastgroup; v = m[k]
        toks.append((k, v, line))
    toks.append(("end", "", line)); return toks
class Parser:
    def __init__(s, src, eng, fname): s.t = lex(src); s.i = 0; s.e = eng; s.f = fname
    def peek(s): return s.t[s.i]
    def next(s): t = s.t[s.i]; s.i += 1; return t
    def err(s, m): t = s.peek(); raise SqfError(f"{s.f}:{t[2]}: {m} near {t[1]!r}")
    def want(s, v):
        if s.peek()[1] != v or s.peek()[0] == "str": s.err(f"expected {v}")
        s.next()
    def block(s, end):
        st = []
        while True:
            k, v, l = s.peek()
            if k == "op" and v in ";,": s.next(); continue
            if (k == "end" and end == "") or (k == "op" and v == end): return st
            if k == "end": s.err(f"missing {end}")
            st.append(s.statement()); k, v, l = s.peek()
            if not ((k == "op" and v in (";", ",", end)) or k == "end"): s.err("missing ;")
    def statement(s):
        k, v, l = s.peek()
        if k == "id":
            if v.lower() == "private" and s.t[s.i+1][0] == "id" and s.t[s.i+2][1] == "=": s.next(); n = s.next()[1]; s.next(); return ("priv", n.lower(), s.expr(0), l)
            if s.t[s.i+1][1] == "=" and s.t[s.i+1][0] == "op": n = s.next()[1]; s.next(); return ("set", n.lower(), s.expr(0), l)
        return ("ex", s.expr(0), l)
    def binop(s):
        k, v, l = s.peek()
        if k == "op" and v in PREC: return v, PREC[v]
        if k == "id":
            w = v.lower()
            if w in PREC: return w, PREC[w]
            if w in s.e.B or w == "call" or w in ("then", "do", "from", "to", "step", "exitwith", "foreach", "count", "select", "apply"): return w, 4
        return None, None
    def expr(s, lvl):
        a = s.unary()
        while True:
            op, p = s.binop()
            if op is None or p <= lvl: return a
            l = s.next()[2]; b = s.expr(p); a = ("bin", op, a, b, l)
    def unary(s):
        k, v, l = s.next()
        if k == "num": return ("lit", int(v, 16) if v.startswith("0x") else (float(v) if re.search(r'[.eE]', v) else int(v)))
        if k == "str": return ("lit", v[1:-1].replace(v[0]*2, v[0]))
        if k == "op":
            if v == "(":
                e = s.expr(0); s.want(")"); return e
            if v == "[":
                items = []
                while s.peek()[1] != "]" or s.peek()[0] == "str":
                    items.append(s.expr(0))
                    if s.peek()[1] == ",": s.next()
                    elif s.peek()[1] != "]": s.err("expected , or ]")
                s.next(); return ("arr", items, l)
            if v == "{":
                a = s.i; b = s.block("}"); s.next(); return ("lit", Code(b, (s.f, l)))
            if v in "!-+": return ("un", v, s.unary(), l)
            s.i -= 1; s.err("unexpected")
        if k == "id":
            w = v.lower()
            nk, nv, _ = s.peek(); starts = nk in ("num", "str") or (nk == "op" and nv in "([{!-+") or (nk == "id" and s.binop()[0] is None) or (nk == "id" and nv.lower() in s.e.N) or (nk == "id" and nv.lower() in ("count", "select") and w not in s.e.N)
            if w in s.e.U and not (w in s.e.N and not starts):
                if w in ("private",): return ("un", w, s.unary(), l)
                return ("un", w, s.unary(), l)
            if w in s.e.N: return ("nul", w, l)
            return ("var", w, l)
        s.i -= 1; s.err("unexpected end")

# ---------------------------------------------------------------- evaluator, one per machine
class Machine:
    N, U, B = {}, {}, {}
    def __init__(s, world, root, server, client, owner):
        s.w = world; s.root = root; s.server = server; s.client = client; s.owner = owner
        s.ns = {}; s.ui = {}; s.prof = {}; s.lv = {}; s.scopes = []; s.reo = 0; s.remote = False; s.funcs = {}
        s.next = []; s.later = []; s.pfh = []; s.meh = []; s.displays = {}; s.log = []; s.player = None; s.trace = ("", 0); s.drawn = []; s.keys = {}
        for d, _, fs in os.walk(os.path.join(root, "functions")):
            for f in fs:
                if f.endswith(".sqf"):
                    p = os.path.join(d, f); n = "lodestar_" + "fnc_" + f[3:-4].lower(); s.ns[n] = Code(Parser(preprocess(p, root), s, f).block(""), (f, 1))
    def lvars(s, o): return s.lv.setdefault(id(o), (o, {}))[1]
    def run(s, code, args=NIL, scope=None):
        if not isinstance(code, Code): raise SqfError(f"{s.trace}: not code: {code!r}")
        sc = dict(scope or {})
        if args is not NIL: sc["_this"] = args
        s.scopes.append(sc); r = NIL
        if len(s.scopes) > 300: raise SqfError("too deep")
        try:
            for st in code.ast: r = s.stmt(st, code.src[0])
        except Exit as e: r = e.v
        finally: s.scopes.pop()
        return r
    def stmt(s, st, f):
        s.trace = (f, st[-1])
        if st[0] == "ex": return s.ev(st[1])
        v = s.ev(st[2]); n = st[1]
        if st[0] == "priv": s.scopes[-1][n] = v
        elif n.startswith("_"):
            for sc in reversed(s.scopes):
                if n in sc: sc[n] = v; break
            else: s.scopes[-1][n] = v
        else: s.ns[n] = v
        return NIL
    def look(s, n):
        if n.startswith("_"):
            for sc in reversed(s.scopes):
                if n in sc: return sc[n]
            return NIL
        if n in s.ns: return s.ns[n]
        if n in s.w.bis: return s.w.bis[n]
        return NIL
    def ev(s, a):
        k = a[0]
        if k == "lit": return a[1]
        if k == "arr":
            r = [s.ev(x) for x in a[1]]; return r
        if k == "var":
            v = s.look(a[1])
            if v is NIL and a[1] not in s.w.maynil: raise SqfError(f"{s.trace[0]}:{a[2]}: undefined variable {a[1]}")
            return v
        try:
            if k == "nul": return s.N[a[1]](s)
            if k == "un":
                if a[1] == "isnil":
                    v = s.ev(a[2]); 
                    if isinstance(v, Code): return s.run(v) is NIL
                    return s.look(v.lower()) is NIL
                v = s.ev(a[2])
                if v is NIL: raise SqfError(f"{a[1]} got nothing")
                return s.U[a[1]](s, v)
            l = s.ev(a[2]); op = a[1]; r = s.ev(a[3])
            if l is NIL or r is NIL: raise SqfError(f"{op} got nothing")
            return s.B[op](s, l, r)
        except (Exit, Break, Continue): raise
        except SqfError as e:
            if re.search(r"\.sqf:\d+", str(e)): raise
            raise SqfError(f"{s.trace[0]}:{a[-1]}: {a[1]}: {e}") from None
        except Exception as e:
            raise SqfError(f"{s.trace[0]}:{a[-1]}: {a[1]}: {type(e).__name__} {e}") from e
