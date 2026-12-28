"""Offline test and pictures of src/client/CarScreens.lua (no Studio).
  python tools/moves/screens_test.py                    the test: all 58 cars, every page, under a minute
  python tools/moves/screens_test.py pics <folder> [car,car]   draws every page of every screen (Chrome) as sheets
Checks: 58 ids listed with a reason where nothing is; every number there; the plane inside the car, facing the driver
(under 60 degrees), no two panels in one place; every page is built, switches by itself and is cleaned up again."""
import glob, json, math, os, re, subprocess, sys
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.abspath(HERE + "/../.."); UI = ROOT + "/tools/ui_pack"
sys.path.insert(0, UI)
import luau
OUT = os.environ.get("OUT") or os.path.join(os.environ.get("TEMP", "."), "carscreens"); os.makedirs(OUT, exist_ok=True)
LUA = next(iter(glob.glob(os.path.expanduser("~/OneDrive/Documents/lua-5.4*/lua.exe"))), "lua")

def run(body):
    src = "ROBLOX=dofile(%s)\nSRC={}\n" % json.dumps(UI + '/roblox.lua')
    for n in ("CarScreens", "CarScreensData", "YangonMapArt"):
        lua = luau.convert(open(f"{ROOT}/src/client/{n}.lua", encoding="utf-8").read(), n)[0]
        src += "SRC.%s=[=====[\n%s]=====]\n" % (n, lua)
    mock = luau.convert(open(HERE + "/screens_mock.lua", encoding="utf-8").read(), "mock")[0]
    src += "local R=assert(load([=====[\n%s]=====],'@mock'))()\n" % mock + luau.convert(body, "test")[0]
    f = OUT + "/run.lua"; open(f, "w", encoding="utf-8").write(src)
    p = subprocess.run([LUA, f], capture_output=True, cwd=ROOT, timeout=300)
    return p.returncode, p.stdout.decode("utf-8", "replace"), p.stderr.decode("utf-8", "replace")

IDS = """bnw_m3_f80 bentz_cla45 bentz_cls63s bentz_g63 lexis_lx570 astin_dbx audy_r8 audy_r8_4s audy_r8_lw bentlee_bentayga bentlee_contgt bentz_gls bentz_s680 bentz_sl65bs bentz_sls bnw_330i_g20 bnw_m3_e92 bnw_m4_f82 bnw_m5_e60 bnw_m5_f90
bugotti_chiron bugotti_chiron_pursport bugotti_chiron_supersport bugotti_veyron bugotti_veyron_sport bugotti_veyron_top dearb_focus_rs ferrara_458speciale ferrara_458spider ferrara_599 ferrara_california
lambrini_countach lambrini_huracan lambrini_lp560 lambrini_lp570 lambrini_lp640 lambrini_lp670 lambrini_lp700 lambrini_lp750 lambrini_performante lambrini_revuelto lambrini_sterrato lambrini_sto lambrini_svj
lambrini_svj63 lambrini_urusp lexis_lfa lexis_lfa_circuit mclaran_12c nisun_350z nisun_gtr nisun_r34 pleiad_gc8 pleiad_gdb pleiad_zc6 porsha_gt3 ronin_cp9a ronin_cp9a_champ ronin_ct9a ronin_cz4a toyoka_ae86
toyoka_chaser toyoka_supra_mk4""".split()
M = json.load(open(HERE + "/screens_measured.json"))
if os.path.exists(HERE + "/screens_cabins.json"): # (cars with a new inside: the driver's eye from their new wheel)
    M["E"].update({k: v["eye"] for k, v in json.load(open(HERE + "/screens_cabins.json", encoding="utf-8")).items()})
MOUNT = (-1.1, 0.4, -1.0)
PRE = """
local W = R.world
local CS = R.mod("CarScreens")
local C = CS.C
CS.PIC.icons, CS.PIC.dials, CS.PIC.cars = "icons", "dials", "cars"
CS.WAIT = {}
local ids = %s
local eyes = %s
local function car(id) return R.car(id, {%s}, Vector3.new(0, 0, 0), true) end
local function state(m) return { model = m, root = m.PrimaryPart, gear = "D", steer = 0, throttle = 0, rpm = 0.12, engineOn = true, vel = Vector3.new(0, 0, 0) } end
local function go(s, t, mph, inside)
	for i = 1, math.floor(t / 0.05 + 0.5) do
		R.run(0.05)
		CS.update(0.05, s, mph or 0, inside ~= false)
	end
end
local function now() return CS.test.current() end
""" % (luau_list := "{" + ",".join('"%s"' % i for i in IDS) + "}", "{" + ",".join('%s={%s}' % (k, ",".join("%.4f" % x for x in v)) for k, v in M["E"].items()) + "}", ",".join(map(str, MOUNT)))

TEST = PRE + """
local bad, n, pages, most, binds = 0, 0, 0, 0, 0
local function check(ok, what) n += 1 if not ok then bad += 1 print("FAIL " .. what) end end
local Data = R.mod("CarScreensData")
local count = 0
for _ in Data.CARS do count += 1 end
check(count == 63, "63 cars in the table, not " .. count)
local by = { screen = 0, clock = 0, both = 0, small = 0, none = 0 }
for _, id in ids do
	local row = Data.CARS[id]
	check(row ~= nil, id .. " is in the table")
	check(by[row.has] ~= nil, id .. " says what it has")
	by[row.has] += 1
	check(row.panels ~= nil or row.why ~= nil, id .. " has a reason for nothing")
	local eye = eyes[id]
	local right = row.mirrors.L.at.X < -0.95
	local places = {}
	for _, p in row.panels or {} do
		check(p.w > 0.01 and p.w < 0.4 and p.h > 0.006 and p.h < 0.27, id .. " size")
		check(math.abs(p.face.Magnitude - 1) < 0.01, id .. " face is a direction")
		check(Data.LOOKS[p.look] ~= nil, id .. " look " .. tostring(p.look))
		local side = if right then -p.at.X else p.at.X -- (four Japanese ones have the wheel on the right)
		check(side > -0.15 and side < 1.05 and p.at.Y > -0.5 and p.at.Y < 0.3 and p.at.Z > -0.6 and p.at.Z < 0.25, id .. " " .. p.look .. " lies on the dashboard: " .. p.at.X .. " " .. p.at.Y .. " " .. p.at.Z)
		local to = (Vector3.new(eye[1], eye[2], eye[3]) - p.at).Unit
		local a = math.deg(math.acos(math.clamp(to:Dot(p.face), -1, 1)))
		check(a < 60, id .. " " .. p.look .. " looks at the driver: " .. math.floor(a))
		for _, q in places do
			check((q.at - p.at).Magnitude > (math.min(q.w, q.h) + math.min(p.w, p.h)) * 0.42, id .. ": two panels in one place, " .. p.look .. " and " .. q.look)
		end
		table.insert(places, p)
	end
	for side, m in row.mirrors do
		check(#m.o == 48 and m.w > 0.08 and m.h > 0.03 and m.face.Z > 0, id .. " mirror " .. side)
	end
	local l, r, i = row.mirrors.L.at.X, row.mirrors.R.at.X, row.mirrors.I
	check(r - l > 1.6 and r - l < 2.3 and (not i or math.abs(i.at.X - (l + r) / 2) < 0.12), id .. " mirrors left, middle, right")
	check(row.mirrors.L and row.mirrors.R and (row.mirrors.I or id == "nisun_r34"), id .. " has its mirrors")
end
-- cars on the same body have their screen and inside mirror in the same place (27 Dec: two of them were 9 and 11 cm off)
for _, two in { { "lambrini_lp640", "lambrini_lp670" }, { "lambrini_huracan", "lambrini_sto" }, { "lambrini_huracan", "lambrini_sterrato" }, { "lambrini_lp560", "lambrini_lp570" } } do
	local a, b = Data.CARS[two[1]], Data.CARS[two[2]]
	check((a.panels[1].at - b.panels[1].at).Magnitude < 0.02, two[2] .. " screen sits where " .. two[1] .. " has it")
	if two[1] ~= "lambrini_lp560" then check((a.mirrors.I.at - b.mirrors.I.at).Magnitude < 0.015, two[2] .. " inside mirror sits where " .. two[1] .. " has it") end
end
-- drive every car: wake up, home, map, radio, reverse, hard, stop
W.known = true
for _, id in ids do
	local m = car(id)
	local s = state(m)
	W.station, W.hour, W.night = "LO-FI CITY", 12, 0
	W.sounds = {}
	go(s, 1)
	local cur = now()
	local S = nil
	for _, p in cur.panels do if p.kind == "screen" then S = p end end
	local seen = {}
	local function at(want, why)
		if S then check(S.cur == want, id .. ": " .. why .. " shows " .. S.cur .. ", not " .. want) seen[S.cur] = true end
	end
	at("boot", "getting in")
	go(s, 3) at("home", "after the wake-up")
	s.throttle, s.rpm, s.gear, s.vel = 0.4, 0.4, "3", Vector3.new(0, 0, -40)
	go(s, 8, 28)
	if S then check(S.cur == "map" or S.cur == "gauges" or S.look.nomap or ({ deck = 1, tube = 1, lounge = 1 })[S.look.home], id .. ": driving shows " .. S.cur) end
	W.station = "DRIFT PHONK"
	go(s, 2, 28) at("list", "a new station")
	go(s, 6, 28)
	s.throttle, s.rpm = 1, 0.9
	go(s, 3, 60)
	if S and S.look.gauge then at("gauges", "flat out") end
	s.throttle, s.rpm = 0, 0.12
	s.gear, s.steer = "R", 0.6
	W.near = {}
	go(s, 1, 3) at("park", "reverse")
	s.gear, s.steer, s.vel = "N", 0, Vector3.new(0, 0, 0)
	W.near = { { pos = m.PrimaryPart.CFrame * Vector3.new(1, 0, 30), fwd = m.PrimaryPart.CFrame.LookVector } }
	W.night, W.hour = 1, 21.5
	go(s, 14, 0) at("home", "standing")
	-- the lamps of the car behind are in the inside mirror
	for _, M in cur.mirrors do
		if M.lamps then check(M.lamps[1].on or M.lamps[2].on, id .. ": the car behind shines in the mirror") end
	end
	check(#cur.mirrors == 3, id .. " mirrors built")
	for _, M in cur.mirrors do -- the car behind never hangs over the mirror's rim
		if M.side == "I" then
			for z = 11, 100, 6 do for x = -14, 14, 2 do
				local px, py, k = CS.lampAt(M, x, z)
				local wide = math.floor(k * 5.93 + 0.5)
				local high = math.floor(py - k * 0.3 - wide / 2 + 0.5)
				local mid, tall = math.floor(px + 0.5), CS.bodyCut(M, math.floor(px + 0.5), high, wide, py)
				for _, r in M.o do
					local y = (r[1] + r[2]) / 2 * M.H
					if tall > 0 and y > py and y < high + tall then check(mid - wide * 0.45 >= r[3] * M.W - 1 and mid + wide * 0.45 <= r[4] * M.W + 1, id .. ": a car past the mirror's rim at " .. x .. ", " .. z) end
				end
			end end
		end
	end
	local parts = 0
	for _, o in m:FindFirstChild("CarScreens", true):GetDescendants() do if o:IsA("GuiObject") then parts += 1 end end
	most = math.max(most, parts)
	for _, p in cur.panels do for _ in p.pages do pages += 1 end end
	-- far away nothing is drawn, the printed screens are back
	go(s, 0.2, 0, false)
	W.cam = nil
	local folder = m:FindFirstChild("CarScreens", true)
	R.run(2) -- (out of the car: no calls any more)
	check(now() == nil and m:FindFirstChild("CarScreens", true) == nil, id .. " is cleaned up")
	for _, p in m.Skin:GetChildren() do check(not p:IsA("Part") or (p.p.LocalTransparencyModifier or 0) == 0, id .. " " .. p.Name .. " is back") end
	m:Destroy()
end
print(("cars 63, checks %d, bad %d; pages built %d, most gui objects on one car %d; screen %d, clock %d, both %d, small %d, none %d"):format(n, bad, pages, most, by.screen, by.clock, by.both, by.small, by.none))
os.exit(if bad == 0 then 0 else 1)
"""

if __name__ == "__main__":
    if len(sys.argv) > 1 and sys.argv[1] == "pics":
        import screens_pics
        screens_pics.main(run, PRE, sys.argv[2], sys.argv[3].split(",") if len(sys.argv) > 3 else IDS)
    else:
        code, out, err = run(TEST)
        print(out[-6000:]); print(err[-3000:])
        sys.exit(code)
