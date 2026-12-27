"""strings_touch_test.py: runs the real src/shared/Strings.lua (as Lua 5.4) as a PC, a phone and the server, in English
and Burmese. A phone must never read a keyboard key; the PC's words and the server must stay as they were."""
import atexit, shutil, tempfile
def own_tmp(**k): # (27 Dec: the tests' folders had filled drive C with 30 GB) gone when the script ends
    d = tempfile.mkdtemp(**k); atexit.register(shutil.rmtree, d, True); return d
import os
import re
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "ui_pack"))
sys.stdout.reconfigure(encoding="utf-8")
import luau
from strings_check import KEYNAME, PC_ONLY, en_of, rows

STUB = r'''
local who, lang = arg[2], arg[3]
string.split = function(s, d) local o, p = {}, 1 while true do local a, b = s:find(d, p, true) if not a then o[#o + 1] = s:sub(p) return o end o[#o + 1] = s:sub(p, a - 1) p = b + 1 end end
function __cat(a, b) return tostring(a) .. tostring(b) end
function __iter(a, b, c) if type(a) == "table" then return pairs(a) end return a, b, c end
Instance = { new = function() return { Fire = function() end } end }
local phone = who == "phone"
local none = setmetatable({}, { __index = function(_, k) error("the server read UserInputService." .. k) end })
local services = {
	Players = { LocalPlayer = who ~= "server" and { LocaleId = "en-us" } or nil },
	UserInputService = who == "server" and none or { TouchEnabled = phone, KeyboardEnabled = not phone },
	RunService = { IsStudio = function() return false end },
}
game = { GetService = function(_, n) return services[n] end }
workspace = { GetAttribute = function() end }
script = { Parent = { WaitForChild = function(_, n) return n end } }
require = function() return dofile((arg[1]:gsub("S%.lua$", "More.lua"))) end
local S = dofile(arg[1])
S.setLang(lang)
local keys = {}
for k in pairs(S.T) do keys[#keys + 1] = k end
table.sort(keys)
for _, k in ipairs(keys) do
	print(k .. "\t" .. (S.get(k):gsub("\n", "\\n")) .. "\t" .. (S.tr(S.T[k][1]):gsub("\n", "\\n")))
end
'''


def run(tmp, who, lang):
    r = subprocess.run(["lua", tmp + "/run.lua", tmp + "/S.lua", who, lang], capture_output=True)
    assert r.returncode == 0, r.stderr.decode("utf-8", "replace")
    out = {}
    for line in r.stdout.decode("utf-8").splitlines():
        k, got, tr = line.split("\t")
        out[k] = (got, tr)
    return out


tmp = own_tmp().replace("\\", "/")
src = open(os.path.join(HERE, "..", "src", "shared", "Strings.lua"), encoding="utf-8").read()
more = open(os.path.join(HERE, "..", "src", "shared", "StringsMore.lua"), encoding="utf-8").read()
open(tmp + "/More.lua", "w", encoding="utf-8", newline="\n").write(luau.convert(more, "StringsMore")[0])
open(tmp + "/S.lua", "w", encoding="utf-8", newline="\n").write(luau.convert(src, "Strings")[0])
open(tmp + "/run.lua", "w", encoding="utf-8", newline="\n").write(STUB)
my_of = {k: my for k, en, my, rev in rows}
touch = [k for k in en_of if k.endswith(".touch")]
wrong = []
for lang, want in (("en", en_of), ("my", my_of)):
    pc, phone, server = run(tmp, "pc", lang), run(tmp, "phone", lang), run(tmp, "server", lang)
    for t in touch:
        k = t[:-6]
        for name, got, should in (("pc get", pc[k][0], want[k]), ("pc tr", pc[k][1], want[k]), ("server get", server[k][0], want[k]),
                                  ("phone get", phone[k][0], want[t]), ("phone tr", phone[k][1], want[t])):
            if got != should.replace('\\"', '"'):
                wrong.append("%s %s %s: %s" % (lang, name, k, got))
    for k, (got, tr) in phone.items():
        if not k.startswith("keys.") and k not in PC_ONLY and (KEYNAME.search(got) or KEYNAME.search(tr)):
            wrong.append("%s phone reads a key in %s: %s | %s" % (lang, k, got, tr))
        if k[:-6] not in my_of and k + ".touch" not in en_of and (got, tr) != pc[k]:
            wrong.append("%s phone and PC differ in %s" % (lang, k))
print("%d phone lines, %d texts, %d wrong" % (len(touch), len(rows), len(wrong)))
for w in wrong[:40]:
    print("  " + w)
sys.exit(1 if wrong else 0)
