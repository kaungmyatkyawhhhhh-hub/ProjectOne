"""test_windows.py (31 Dec 2026): which window is open (client/Windows), asking the server (client/Ask), the client's wait for the profile.
The real menu, Night Market, "to go" card, pump and MY CARS on the fake Roblox; Workshop, Customs, Driving and Main.client by cut-out pieces.
  python tools/ui_pack/test_windows.py      (about 15 s; needs lua 5.4 on the PATH, or LUA=path)"""
import glob, os, re, shutil, subprocess, sys, tempfile
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.normpath(os.path.join(HERE, "..", ".."))
sys.dont_write_bytecode = True; sys.path.insert(0, HERE)
sys.stdout.reconfigure(encoding="utf-8")
import luau

read = lambda n: open(f"{ROOT}/src/client/{n}.lua", encoding="utf-8").read().replace("\r\n", "\n")


def cut(text, a, b, last=False):  # from a up to b (last: with b)
    assert text.count(a) == 1, f"{text.count(a)} times: {a[:60]}"
    i = text.index(a)
    j = text.index(b, i + len(a))
    return text[i:j + (len(b) if last else 0)]


def pieces():
    d, c, w, m = read("Driving/init"), read("CustomsClient"), read("Workshop"), read("Main.client")
    yield "CutDriveKey", """return function(E)
	local UI, Driving, script = E.UI, E.Driving, E.script
	local state, carKey, Audio, UserInputService = {}, function() end, { nextStation = function() return "" end }, { IsKeyDown = function() return false end }
""" + cut(d, "\tlocal function driveKey(key: Enum.KeyCode)", "\tUI.onCarKey = driveKey") + "\treturn driveKey\nend\n"
    hold = cut(c, "\tDriving.inputEnabled = false\n", "\tlocal camera = workspace.CurrentCamera")
    yield "CutCustoms", """return function(E)
	local UI, Driving, Windows = E.UI, E.Driving, E.Windows
	local C = { car = { Parent = true } }
	local car, root, finish, finished = C.car, { Parent = true }, nil, false
	function C.open()
""" + hold + "\t\tfinish = function()\n\t\tif finished then return end finished = true\n" + cut(c, "\t\tDriving.inputEnabled = true\n\t\tDriving.cameraHold = false\n", "\t\tbringBack()") + """	end
	C.frame = function(dt)
		if finished then return end
""" + cut(c, "camConn = RunService.RenderStepped:Connect(function(dt)\n", "\t\trig.CFrame = ").split("\n", 1)[1] + "\tend\n\tend\n\treturn C\nend\n"
    yield "CutWorkshop", """return function(E)
	local UI, Driving, Windows = E.UI, E.Driving, E.Windows
	local Workshop, open, closing, letGo, savedHold = {}, false, false, nil, nil
	local Audio, Cars = { ui = function() end }, { ById = { nisun_gtr = {} } }
	function Workshop.close()
		if not open then return end
		open = false
""" + cut(w, "\tDriving.workshopOpen = false\n", "\tlocal character = ") + cut(w, "\tclosing = true\n", "function Workshop.open(") \
        + cut(w, "function Workshop.open(", "\tst = {\n") + cut(w, "\tsavedHold = { Driving", "\tsavedFov = ") + "\tend\n\treturn Workshop\nend\n"
    yield "CutData", """return function(E)
	local UI, Config, Shared = E.UI, E.Config, { WaitForChild = function(_, n) return n end }
	local dataAsked, dataIn = nil, false
	local function phase() end
	if E.arrive then task.delay(E.arrive, function() dataAsked = E.answer dataIn = true end) end
""" + cut(m, "-- (31 Dec) at most 90 s", "-- (2026-11-19) low-end mode") + "\treturn { settings = settings, data = function() return data end }\nend\n"


tmp = tempfile.mkdtemp()
try:
    for d in ("shared", "client", "client/Driving"):
        for f in glob.glob(f"{ROOT}/src/{d}/*.lua"):
            n = os.path.basename(f)[:-4]
            if "." not in n and os.path.getsize(f) <= 260000:
                open(f"{tmp}/{n}.lua", "w", encoding="utf-8").write(luau.convert(open(f, encoding="utf-8").read(), n)[0])
    for n, text in pieces():
        open(f"{tmp}/{n}.lua", "w", encoding="utf-8").write(luau.convert(text, n)[0])
    # nobody else writes the state
    others = [f"{os.path.basename(f)}: {l.strip()}" for f in glob.glob(f"{ROOT}/src/client/**/*.lua", recursive=True) for l in open(f, encoding="utf-8")
              if re.search(r"\bUI\.(modalOpen|overlayOpen)\s*=[^=]|\bUI\.modalOpen,.*=", l) and os.path.basename(f) != "UI.lua"]
    print(("FAIL  " if others else "ok    ") + f"only client/UI writes modalOpen and overlayOpen {others or ''}")
    lua = os.environ.get("LUA") or shutil.which("lua") or glob.glob(os.path.expanduser("~/OneDrive/Documents/lua-5.4*/lua.exe"))[0]
    env = dict(os.environ, W="667", H="375", INSET="58", PHONE="1", TAG="small", GAMELANG="en", NOART="1")
    r = subprocess.call([lua, f"{HERE}/test_windows.lua", tmp, f"{HERE}/preview.lua", tmp], env=env)
    print("ALL GOOD" if not (r or others) else "WRONG")
    sys.exit(1 if r or others else 0)
finally:
    shutil.rmtree(tmp, True)
