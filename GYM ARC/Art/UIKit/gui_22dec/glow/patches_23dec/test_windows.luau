-- Offline: lune run test_windows.luau <place folder> <this folder>. Runs the real patch 3 on the saved scripts, then the game's own changed lines.
local fs, luau, process = require("@lune/fs"), require("@lune/luau"), require("@lune/process")
local D, HERE = process.args[1] .. "/", process.args[2] .. "/"
local function script(n, name) return { Name = name, Source = fs.readFile(D .. "src/" .. n .. ".luau") } end
local lb, ug, gs = script(132, "LeaderboardClient"), script(140, "UnlockGateClient"), script(412, "GlowStore")
local old = { lb.Source, ug.Source, gs.Source }
local env = { game = { StarterPlayer = { StarterPlayerScripts = { LeaderboardClient = lb, UnlockGateClient = ug } }, ReplicatedStorage = { Shared = { UI = { GlowStore = gs } } } },
	loadstring = function(s) local ok, f = pcall(luau.compile, s) return if ok then f else nil, f end }
print(luau.load(fs.readFile(HERE .. "3_top_lifters_store_title_unlock_box.luau"), { environment = env })())
assert(pcall(luau.compile, fs.readFile(HERE .. "check_windows.luau")))
assert(not pcall(function() luau.load(fs.readFile(HERE .. "3_top_lifters_store_title_unlock_box.luau"), { environment = env })() end), "a second run must stop")
local bad = 0
local function say(what, before, after) print(what, "before " .. (if before then "PASS" else "FAIL"), "after " .. (if after then "PASS" else "FAIL")) if before or not after then bad += 1 end end
local function part(src, from, to) local a = src:find(from, 1, true) local _, b = src:find(to, a, true) return src:sub(a, b) end

-- the real setOpen, with and without a window open
local function board(src, windowOpen)
	local e = { gui = { Enabled = false }, player = { GetAttribute = function() return windowOpen end }, pill = { SetActive = function() end }, pcall = function() end, refresh = function() end,
		scaleNow = function() return 1 end, pop = {}, task = { defer = function() end }, TweenInfo = { new = function() end }, Enum = { EasingStyle = {}, EasingDirection = {} }, selectRow = function() end,
		TweenService = { Create = function() return { Completed = { Once = function() end }, Play = function() end } end } }
	luau.load("open, popping = false, false\n" .. part(src, "local function setOpen(on)", "\t\tselectRow(nil)\n\tend\nend"):gsub("local function setOpen", "function setOpen") .. "\nsetOpen(true)", { environment = e })()
	return e.gui.Enabled
end
assert(board(old[1], nil) and board(lb.Source, nil), "it must still open with no window up")
say("Top Lifters can't open over a window", not board(old[1], true), not board(lb.Source, true))

-- the real position line on phones with a notch (left inset, screen width, right inset) and on a PC
local function right(src, screen, inset)
	local line = src:match("panel%.Position = (UDim2%.fromOffset%b())")
	return luau.load("return " .. line, { environment = { math = math, UDim2 = { fromOffset = function(x) return x end }, top = 60, right = screen - 6,
		gui = { AbsolutePosition = { X = inset }, AbsoluteSize = { X = screen - 2 * inset } } } })() + inset -- (back to screen px)
end
for _, c in ipairs({ { 844, 47 }, { 896, 44 }, { 976, 57 } }) do
	say("Top Lifters inside a " .. c[1] .. " screen, notch " .. c[2], right(old[1], c[1], c[2]) <= c[1] - c[2], right(lb.Source, c[1], c[2]) <= c[1] - c[2])
end
assert(right(lb.Source, 1536, 0) == 1530, "PC must not move")
print(if bad == 0 then "TEST PASS" else "TEST FAIL " .. bad)
