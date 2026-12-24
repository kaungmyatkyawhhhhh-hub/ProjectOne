"""luau.py: a small Luau reader (no Roblox tools needed): checks a script's grammar and turns it into plain Lua 5.4.
  python tools/ui_pack/luau.py file.lua ...       check: syntax, a line that starts with "(", names nobody declared,
                                                  functions near the 200 locals limit
  convert(source, name) -> Lua 5.4 text (same line numbers), used by preview.py to run the real client modules."""
import re
import sys

TOK = re.compile(r"""
 (?P<ws>[ \t\r\f]+)|(?P<nl>\n)
|(?P<lcom>--\[(?P<le>=*)\[.*?\](?P=le)\])|(?P<com>--[^\n]*)
|(?P<lstr>\[(?P<se>=*)\[.*?\](?P=se)\])
|(?P<num>0[xX][0-9a-fA-F_]+|0[bB][01_]+|(?:\d[\d_]*\.?[\d_]*|\.\d[\d_]*)(?:[eE][+-]?\d+)?)
|(?P<name>[A-Za-z_]\w*)
|(?P<str>"(?:\\.|\\\n|[^"\\\n])*"|'(?:\\.|\\\n|[^'\\\n])*')
|(?P<istr>`)
|(?P<op>\.\.\.|\.\.=|//=|::|->|\.\.|==|~=|<=|>=|//|\+=|-=|\*=|/=|%=|\^=|[-+*/%^\#<>=(){}\[\];:,.?|&@])
""", re.X | re.S)
KEY = set("and break do else elseif end false for function if in local nil not or repeat return then true until while".split())
KNOWN = set("""game workspace script Instance Vector2 Vector3 Vector2int16 Vector3int16 UDim UDim2 Color3 CFrame Enum Font TweenInfo NumberRange
NumberSequence NumberSequenceKeypoint ColorSequence ColorSequenceKeypoint BrickColor Rect Region3 Ray RaycastParams OverlapParams Random DateTime
PhysicalProperties Content PathWaypoint math string table task os coroutine utf8 bit32 buffer debug pcall xpcall print warn error assert type typeof
tostring tonumber pairs ipairs next select unpack rawget rawset rawequal rawlen setmetatable getmetatable require tick time wait spawn delay shared _G newproxy vector settings UserSettings""".split())


class Err(Exception):
    pass


def lex(src, name, line=1):
    out, i = [], 0
    while i < len(src):
        m = TOK.match(src, i)
        if not m:
            raise Err("%s:%d: unexpected %r" % (name, line, src[i:i + 12]))
        k, s = m.lastgroup, m.group()
        if k in ("le", "se"):
            k = "lcom" if s.startswith("--") else "lstr"
        i = m.end()
        if k == "istr":
            parts, buf, start = [], "", line
            while True:
                if i >= len(src):
                    raise Err("%s:%d: open `string`" % (name, start))
                c = src[i]
                if c == "\\":
                    buf += src[i:i + 2]
                    i += 2
                elif c == "`":
                    i += 1
                    break
                elif c == "{":
                    depth, j = 1, i + 1
                    while depth:
                        if src[j] in "\"'":
                            q = src[j]
                            j += 1
                            while src[j] != q:
                                j += 2 if src[j] == "\\" else 1
                        depth += {"{": 1, "}": -1}.get(src[j], 0)
                        j += 1
                    parts.append((buf, src[i + 1:j - 1]))
                    buf, i = "", j
                else:
                    buf += c
                    i += 1
            out.append(("istr", (parts, buf), start))
            continue
        if k in ("num", "name", "str", "op", "lstr"):
            out.append((k, s, line))
        line += s.count("\n")
    out.append(("eof", "<end of file>", line))
    return out


BIN = {"or": 1, "and": 2, "<": 3, ">": 3, "<=": 3, ">=": 3, "~=": 3, "==": 3, "..": 5, "+": 6, "-": 6, "*": 7, "/": 7, "//": 7, "%": 7, "^": 10}
RIGHT = {"..", "^"}


class P:
    def __init__(self, src, name, line=1, parent=None):
        self.t, self.i, self.name = lex(src, name, line), 0, name
        self.scopes = parent.scopes if parent else [{}]
        self.unknown = parent.unknown if parent else {}
        self.fn = parent.fn if parent else [[0, "main", 0]]
        self.warns = parent.warns if parent else []
        self.lab = parent.lab if parent else [0]
        self.loops = parent.loops if parent else []

    # tokens
    @property
    def k(self):
        return self.t[self.i][0]

    @property
    def v(self):
        return self.t[self.i][1]

    @property
    def ln(self):
        return self.t[self.i][2]

    def fail(self, m):
        raise Err("%s:%d: %s, got %r" % (self.name, self.ln, m, self.v))

    def at(self, s):
        return self.k in ("op", "name") and self.v == s

    def take(self, s=None):
        if s is not None and not self.at(s):
            self.fail("expected %r" % s)
        t = self.t[self.i]
        self.i += 1
        return (t[2], t[1])

    def ident(self):
        if self.k != "name" or self.v in KEY:
            self.fail("expected a name")
        return self.take()

    # names
    def declare(self, n):
        self.scopes[-1][n] = True
        f = self.fn[-1]
        f[0] += 1
        f[2] = max(f[2], f[0])

    def push(self):
        self.scopes.append({})

    def pop(self):
        self.fn[-1][0] -= len(self.scopes.pop())

    def use(self, n, line):
        if n in KNOWN or any(n in s for s in self.scopes):
            return
        self.unknown.setdefault(n, line)

    # types: read and dropped
    def typ(self):
        while self.at("|") or self.at("&"):
            self.take()
        self.type1()
        while True:
            if self.at("?"):
                self.take()
            elif self.at("|") or self.at("&"):
                self.take()
                self.type1()
            else:
                return

    def type1(self):
        if self.at("..."):
            self.take()
            return self.type1()
        if self.k == "str" or self.at("nil") or self.at("true") or self.at("false"):
            self.take()
        elif self.at("{"):
            self.take()
            while not self.at("}"):
                if self.at("["):
                    self.take()
                    self.typ()
                    self.take("]")
                    self.take(":")
                    self.typ()
                elif self.k == "name" and self.t[self.i + 1][1] == ":":
                    self.take()
                    self.take(":")
                    self.typ()
                else:
                    self.typ()
                if self.at(",") or self.at(";"):
                    self.take()
            self.take("}")
        elif self.at("<") or self.at("("):
            self.generics()
            self.take("(")
            while not self.at(")"):
                if self.k == "name" and self.t[self.i + 1][1] == ":":
                    self.take()
                    self.take(":")
                self.typ()
                if self.at(","):
                    self.take()
            self.take(")")
            if self.at("->"):
                self.take()
                self.typ()
        elif self.at("typeof"):
            self.take()
            self.take("(")
            self.expr()
            self.take(")")
        else:
            self.ident()
            while self.at("."):
                self.take()
                self.ident()
            if self.at("<"):
                self.take()
                depth = 1
                while depth:
                    if self.k == "eof":
                        self.fail("open type list")
                    depth += {"<": 1, ">": -1}.get(self.v, 0) if self.k == "op" else 0
                    self.take()

    def generics(self):
        if self.at("<"):
            while not self.at(">"):
                self.take()
            self.take(">")

    def annot(self):
        if self.at(":"):
            self.take()
            self.typ()

    # expressions: lists of (line, text)
    def exprs(self):
        out = self.expr()
        while self.at(","):
            out.append(self.take())
            out += self.expr()
        return out

    def expr(self, lim=0):
        if self.at("not") or self.at("-") or self.at("#"):
            op = self.take()
            left = [(op[0], "("), op, *self.expr(8), (op[0], ")")] if op[1] != "#" else [(op[0], "(#"), *self.expr(8), (op[0], ")")]
        else:
            left = self.simple()
        while self.k in ("op", "name") and self.v in BIN and BIN[self.v] > lim:
            p = BIN[self.v]
            op = self.take()
            right = self.expr(p - 1 if op[1] in RIGHT else p)
            if op[1] == "..":
                left = [(op[0], "__cat("), *left, (op[0], ","), *right, (op[0], ")")]
            else:
                left = [(left[0][0], "("), *left, op, *right, (op[0], ")")]
        return left

    def simple(self):
        k, v, ln = self.t[self.i]
        if k == "num":
            self.i += 1
            v = v.replace("_", "")
            out = [(ln, str(int(v, 2)) if v[:2] in ("0b", "0B") else v)]
        elif k in ("str", "lstr"):
            self.i += 1
            out = [(ln, v)]
        elif k == "istr":
            self.i += 1
            parts, tail = v
            out = [(ln, "__fmt(")]
            for lit, code in parts:
                sub = P(code, self.name, ln, self)
                out += [(ln, '"' + lit.replace('"', '\\"').replace("\n", "\\n") + '",')] + sub.expr() + [(ln, ",")]
                if sub.k != "eof":
                    sub.fail("in `string`")
            out.append((ln, '"' + tail.replace('"', '\\"').replace("\n", "\\n") + '")'))
        elif v in ("nil", "true", "false", "..."):
            out = [self.take()]
        elif v == "{":
            out = self.tab()
        elif v == "function":
            self.take()
            out = [(ln, "function")] + self.body("function:%d" % ln)
        elif v == "if":
            self.take()
            out = [(ln, "(function() if")] + self.expr() + [self.take("then"), (ln, "return")] + self.expr()
            while self.at("elseif"):
                out += [self.take()] + self.expr() + [self.take("then"), (self.ln, "return")] + self.expr()
            out += [self.take("else"), (self.ln, "return")] + self.expr() + [(self.ln, "end end)()")]
        else:
            return self.casts(self.suffixed()[0])
        return self.casts(out)

    def casts(self, out):
        while self.at("::"):
            self.take()
            self.typ()
        return out

    def tab(self):
        out = [self.take("{")]
        while not self.at("}"):
            if self.at("["):
                out += [self.take()] + self.expr() + [self.take("]"), self.take("=")] + self.expr()
            elif self.k == "name" and self.t[self.i + 1][1] == "=" and self.v not in KEY:
                out += [self.take(), self.take("=")] + self.expr()
            else:
                out += self.expr()
            if self.at(",") or self.at(";"):
                out.append(self.take())
            elif not self.at("}"):
                self.fail("expected ',' or '}'")
        return out + [self.take("}")]

    def suffixed(self):
        call = False
        if self.at("("):
            out = [self.take()] + self.expr() + [self.take(")")]
        else:
            ln, n = self.ident()
            self.use(n, ln)
            out = [(ln, n)]
        while True:
            if self.at("."):
                out += [self.take(), (self.ln, self.ident()[1])]
                call = False
            elif self.at("["):
                out += [self.take()] + self.expr() + [self.take("]")]
                call = False
            elif self.at(":") and self.t[self.i + 1][0] == "name" and (self.t[self.i + 2][1] in ("(", "{") or self.t[self.i + 2][0] in ("str", "lstr")):
                out += [self.take(), self.ident()] + self.args()
                call = True
            elif self.at("("):
                if self.ln != self.t[self.i - 1][2]:
                    self.warns.append("%s:%d: a line starts with '(' after another statement" % (self.name, self.ln))
                out += self.args()
                call = True
            elif self.at("{") or self.k in ("str", "lstr"):
                out += self.args()
                call = True
            else:
                return out, call

    def args(self):
        if self.k in ("str", "lstr"):
            return [self.take()]
        if self.at("{"):
            return [(self.ln, "(")] + self.tab() + [(self.ln, ")")]
        out = [self.take("(")]
        if not self.at(")"):
            out += self.exprs()
        return out + [self.take(")")]

    def body(self, name, self_=False):
        self.generics()
        out = [self.take("(")]
        self.push()
        self.fn.append([0, name, 0])
        keep, self.loops = self.loops, []
        if self_:
            self.declare("self")
        while not self.at(")"):
            if self.at("..."):
                out.append(self.take())
            else:
                n = self.ident()
                self.declare(n[1])
                out.append(n)
            self.annot()
            if self.at(","):
                out.append(self.take())
            elif not self.at(")"):
                self.fail("expected ',' or ')'")
        out.append(self.take(")"))
        self.annot()
        out += self.block() + [self.take("end")]
        self.pop()
        self.loops = keep
        f = self.fn.pop()
        if f[2] > 180:
            self.warns.append("%s: %s has %d locals (200 is the limit)" % (self.name, f[1], f[2]))
        return out

    def block(self):
        out = []
        self.push()
        while not (self.k == "eof" or self.k == "name" and self.v in ("end", "else", "elseif", "until")):
            s = self.stat()
            out += s
            if s and s[0][1] == "return" and not (self.k == "eof" or self.v in ("end", "else", "elseif", "until")):
                self.fail("return is not the last line of its block")
        self.pop()
        return out

    def loop(self):
        self.lab[0] += 1
        self.loops.append([self.lab[0], False])
        b = self.block()
        n, used = self.loops.pop()
        return ([(b[0][0], "do")] + b + [(self.ln, "end ::cont%d::" % n)]) if used else b

    def stat(self):
        k, v, ln = self.t[self.i]
        if v == ";" and k == "op":
            return [self.take()]
        if k == "name":
            if v == "local":
                self.take()
                if self.at("function"):
                    self.take()
                    n = self.ident()
                    self.declare(n[1])
                    return [(ln, "local function"), n] + self.body(n[1])
                names = [self.ident()]
                self.annot()
                out = [(ln, "local"), names[0]]
                while self.at(","):
                    out.append(self.take())
                    names.append(self.ident())
                    out.append(names[-1])
                    self.annot()
                if self.at("="):
                    out.append(self.take())
                    out += self.exprs()
                for n in names:
                    self.declare(n[1])
                return out
            if v == "function":
                self.take()
                n = self.ident()
                self.use(n[1], n[0])
                out, full, meth = [(ln, "function"), n], n[1], False
                while self.at(".") or self.at(":"):
                    meth = self.at(":")
                    out.append(self.take())
                    n = self.ident()
                    full += "." + n[1]
                    out.append((n[0], n[1]))
                return out + self.body(full, meth)
            if v == "if":
                out = [self.take()] + self.expr() + [self.take("then")] + self.block()
                while self.at("elseif"):
                    out += [self.take()] + self.expr() + [self.take("then")] + self.block()
                if self.at("else"):
                    out += [self.take()] + self.block()
                return out + [self.take("end")]
            if v == "while":
                return [self.take()] + self.expr() + [self.take("do")] + self.loop() + [self.take("end")]
            if v == "do":
                return [self.take()] + self.block() + [self.take("end")]
            if v == "repeat":
                self.take()
                self.lab[0] += 1
                self.loops.append([self.lab[0], False])
                self.push()
                b = []
                while not self.at("until"):
                    b += self.stat()
                self.take("until")
                c = self.expr()
                self.pop()
                n, used = self.loops.pop()
                if used:
                    b = [(ln, "do")] + b + [(self.ln, "end ::cont%d::" % n)]
                return [(ln, "repeat")] + b + [(self.ln, "until")] + c
            if v == "for":
                self.take()
                names = [self.ident()]
                self.annot()
                if self.at("="):
                    out = [(ln, "for"), names[0], self.take()] + self.exprs()
                else:
                    out = [(ln, "for"), names[0]]
                    while self.at(","):
                        out.append(self.take())
                        names.append(self.ident())
                        out.append(names[-1])
                        self.annot()
                    out += [self.take("in"), (self.ln, "__iter(")] + self.exprs() + [(self.ln, ")")]
                out.append(self.take("do"))
                self.push()
                for n in names:
                    self.declare(n[1])
                out += self.loop() + [self.take("end")]
                self.pop()
                return out
            if v == "return":
                out = [self.take()]
                if not (self.k == "eof" or self.at(";") or self.k == "name" and self.v in ("end", "else", "elseif", "until")):
                    out += self.exprs()
                if self.at(";"):
                    self.take()
                return out
            if v == "break":
                if not self.loops:
                    self.fail("break outside a loop")
                return [self.take()]
            nx = self.t[self.i + 1]
            if v == "continue" and not (nx[0] == "op" and nx[1] in ("=", ".", "(", "[", ":", ",", "+=", "-=")):
                if not self.loops:
                    self.fail("continue outside a loop")
                self.take()
                self.loops[-1][1] = True
                return [(ln, "goto cont%d" % self.loops[-1][0])]
            if v in ("type", "export") and nx[0] == "name" and nx[1] not in KEY:
                self.take()
                if v == "export":
                    self.take("type")
                self.ident()
                self.generics()
                self.take("=")
                self.typ()
                return []
        out, call = self.suffixed()
        if self.at("=") or self.at(","):
            while self.at(","):
                out.append(self.take())
                out += self.suffixed()[0]
            out.append(self.take("="))
            return out + self.exprs()
        if self.k == "op" and self.v in ("+=", "-=", "*=", "/=", "//=", "%=", "^=", "..="):
            op = self.take()
            e = self.expr()
            if op[1] == "..=":
                return out + [(op[0], "="), (op[0], "__cat(")] + out + [(op[0], ",")] + e + [(op[0], ")")]
            return out + [(op[0], "=")] + out + [(op[0], op[1][:-1] + " (")] + e + [(op[0], ")")]
        if not call:
            self.fail("this line does nothing (a value, not a call)")
        return out + [(ln, ";")]


def convert(src, name="?"):
    if src.startswith("--!"):
        src = "--" + src[3:]
    p = P(src, name)
    out = p.block()
    if p.k != "eof":
        p.fail("expected the end of the file")
    text, line = [], 1
    for ln, s in out:
        if ln > line:
            text.append("\n" * (ln - line))
            line = ln
        text.append(s + " ")
        line += s.count("\n")
    p.main = p.fn[0][2]
    return "".join(text), p


if __name__ == "__main__":
    bad = 0
    for f in sys.argv[1:]:
        src = open(f, encoding="utf-8").read()
        try:
            _, p = convert(src, f)
        except Err as e:
            print("SYNTAX " + str(e))
            bad += 1
            continue
        for w in p.warns:
            print("WARN " + w)
        for n, l in sorted(p.unknown.items(), key=lambda x: x[1]):
            print("UNKNOWN %s:%d: %s" % (f, l, n))
        bad += len(p.unknown) + len(p.warns)
        print("%s: %d chars, main chunk %d locals, %d to look at" % (f, len(src), p.main, len(p.unknown) + len(p.warns)))
    sys.exit(1 if bad else 0)
