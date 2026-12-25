-- offline: lune run test_2.luau <TrainerClient before patch.luau> <this folder>: both patches after each other, then the real size code on ten screens
local fs, process, luau = require("@lune/fs"), require("@lune/process"), require("@lune/luau")
local function load(name) return luau.load(fs.readFile(process.args[2] .. "/" .. name), { environment = { game = nil } })() end
local one = load("patch.luau").patched("TrainerClient", (string.gsub(fs.readFile(process.args[1]), "\r", "")), false)
local two = load("patch_2_smallest_phone.luau")
local client = two.patched(one, false)
assert(two.patched(client, true) == one, "undo is not the same")
local function code(source)
	local a = string.find(source, "\t\tlocal half = math.floor(", 1, true)
	local _, b = string.find(source, "local panelH = AGENCY_TOP + high + 14\n", a, true)
	return luau.load("local n, maxW, maxH, modal, Kit = ...\nlocal CELL_GAP, AGENCY_TOP, CONTROLS_H = 8, 96, 88\nlocal function gridCols(one) if one then return n end return if n > 8 then 5 elseif n <= 4 then 2 elseif n <= 6 then 3 else 4 end\nlocal cols = gridCols()\n"
		.. string.sub(source, a, b) .. "\nreturn cols, tile, high, panelW")
end
local old, new = code(one), code(client)
for _, s in { { "568x320", 568, 320, 568 }, { "600x340", 600, 340, 600 }, { "640x360", 640, 360, 640 }, { "667x375", 667, 375, 667 }, { "a06 705x338", 757, 360, 705 }, { "844x390 notch", 844, 390, 750 }, { "874x402 notch", 874, 402, 750 }, { "932x430 notch", 932, 430, 814 }, { "PC 739x596", 739, 596, 739 }, { "PC 1366x768", 1366, 768, 1366 } } do
	local short = math.min(s[2], s[3])
	local phone, pc = math.min(short / 390, s[2] / 844), math.min(short / 720, s[2] / 1280)
	local k = phone + (pc - phone) * math.clamp((short - 500) / 220, 0, 1)
	local px, Kit = k * 0.9, { Scale = function() return k end, PanelScale = 0.9 }
	for _, n in { 8, 5, 4 } do
		local room, high0 = (s[2] / k - 16) / 0.9, math.min((s[3] / k - 58 / k - 16) / 0.9, 560)
		local c0, t0, h0 = old(n, room, high0, { pool = {} }, Kit)
		local modal = { pool = {} }
		local cols, tile, high, w = new(n, room, high0, modal, Kit)
		local card = (if modal.pool.oneRow then high else tile) * px
		local same = c0 == cols and t0 == tile and h0 == high
		print(("%-14s %d trainers: %d in a row, card %3.0f x %3.0f px, panel %3.0f of %4d, bottom %3.0f of %3d  %s"):format(s[1], n, cols, tile * px, card, w * px, s[4], 58 + (96 + high + 14 + 88) * px, s[3], if same then "as in v5021" else "NEW"))
		assert(card >= 66 and w * px <= s[4] - 8 and 58 + (96 + high + 14 + 88) * px <= s[3], "does not fit")
	end
end
