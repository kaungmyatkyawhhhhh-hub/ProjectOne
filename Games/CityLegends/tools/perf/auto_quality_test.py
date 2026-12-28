"""AutoQuality on made-up devices: python tools/perf/auto_quality_test.py  (needs Lua 5.4; about a second). Last line PASS."""
import os, re, subprocess, tempfile
H = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
s = open(os.path.join(H, "src/shared/AutoQuality.lua"), encoding="utf-8").read()
s = re.sub(r"export type.*\n", "", s); s = re.sub(r"function A\.new\(.*\n", "function A.new(phone)\n", s); s = re.sub(r"function A\.step\(.*\n", "function A.step(s, phone, fps, mem, gpu, calm)\n", s)
s = re.sub(r"(\w+(?:\.\w+)?) \+= (\S+)", r"\1 = \1 + \2", s)
s = re.sub(r"= if (.+?) then (.+?) else (.+?)(,? *(?:--.*)?)$", r"= (function() if \1 then return \2 else return \3 end end)()\4", s, flags=re.M)
T = r'''
-- name, phone, ms per frame at each level, MB at each level, screen's fps cap, level it must settle on, at least this share of windows at 60
local D = {
 {"weak phone, 2 GB free", true, {15.5,24,34,45}, {1050,1350,1800,2300}, 60, 1, .95},
 {"very weak phone", true, {24,34,50,70}, {1000,1300,1700,2200}, 60, 0, 0},
 {"weak phone that just misses on Low", true, {19,26,37,48}, {1000,1300,1700,2200}, 60, 0, .85},
 {"middle phone", true, {9,14.5,24,33}, {1000,1150,1500,1900}, 60, 2, .85},
 {"good phone, enough memory", true, {5,8,13,22}, {900,1000,1150,1500}, 60, 3, .9},
 {"fast phone, little memory", true, {5,8,12,20}, {1100,1650,1900,2400}, 60, 1, .9},
 {"old laptop", false, {15,22,33,48}, {1500,1900,2400,3000}, 60, 1, .9},
 {"average PC", false, {8,12,19,30}, {1500,1900,2400,3000}, 60, 2, .9},
 {"owner's PC, 100 fps on the highest", false, {4,5.5,7.5,10}, {2000,2500,3000,3600}, 100, 4, .95},
 {"strong PC, 60 Hz screen", false, {4,5,7,9.5}, {2000,2500,3000,3600}, 60, 4, .95},
 {"PC that just misses on the highest", false, {5,7,11,18.5}, {2000,2500,3000,3600}, 60, 3, .9},
}
local bad = 0
for _, d in ipairs(D) do
  math.randomseed(7)
  local s = A.new(d[2]); local changes, at60, last = 0, 0, 0; local N = 360 -- half an hour
  for i = 1, N do
    local ms = (s.level == 0 and d[3][1] * .8 or d[3][s.level]) * (1 + (math.random() - .5) * .06); if i % 41 == 0 then ms = ms * 1.5 end -- a busy street now and then
    local fps = math.min(d[5], 1000 / ms); if fps >= 57 then at60 = at60 + 1 end
    local r = A.step(s, d[2], fps, d[4][math.max(s.level, 1)], ms * .8 / 1000, i % 3 ~= 0)
    if r then changes = changes + 1; last = i end
  end
  local ok = s.level == d[6] and at60 / N >= d[7] and changes <= 14
  if not ok then bad = bad + 1 end
  print(string.format("%-4s %-38s ends on %-6s 60 fps %3d%% of the time, %d changes, last after %d s", ok and "ok" or "BAD", d[1], A.Levels[s.level], (100 * at60) // N, changes, last * A.Window))
end
local s = A.new(true); for i = 1, 100 do A.step(s, true, 30, 900, .004, true) end
print("battery saver at 30: stays on " .. A.Levels[s.level])
print(bad == 0 and "PASS" or "FAIL " .. bad)
'''
f = os.path.join(tempfile.mkdtemp(), "t.lua"); open(f, "w", encoding="utf-8").write("local A = (function()\n" + s + "\nend)()\n" + T)
lua = os.path.expanduser("~/OneDrive/Documents/lua-5.4.2_Win64_bin/lua")
r = subprocess.run([lua, f], capture_output=True, text=True, timeout=50); print(r.stdout, r.stderr)
