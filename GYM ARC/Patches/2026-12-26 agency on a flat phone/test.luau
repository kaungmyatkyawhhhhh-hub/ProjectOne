-- offline: lune run test.luau <TrainerClient.luau> <Dress.luau> <this folder>: old texts fit, undo = the same file, compiles; the
-- real size code (cut out of the patched script) on eight screens. No Roblox layout or fonts here: a Play is still needed.
local fs, process, luau = require("@lune/fs"), require("@lune/process"), require("@lune/luau")
local patch = luau.load(fs.readFile(process.args[3] .. "/patch.luau"), { environment = { game = nil } })()
local client
-- (TrainerClient stands at 200 top-level locals: Lune's compiler refuses the untouched script too, Roblox takes it. So: the same answer before
-- and after. A real syntax mistake is found first and gives another message)
local function answer(source) local ok, why = pcall(luau.compile, source) return if ok then "compiles" else string.gsub(tostring(why), "%d+:", "", 1) end
for i, name in { "TrainerClient", "Dress" } do
	local before = string.gsub(fs.readFile(process.args[i]), "\r", "")
	local after = patch.patched(name, before, false)
	assert(answer(after) == answer(before), answer(after))
	assert(patch.patched(name, after, true) == before, "undo is not the same")
	if i == 1 then client = after end
	print(name, "applies, undo gives the same file, compiler says as before:", string.sub(answer(after), 1, 60))
end
local a = string.find(client, "\t\tlocal half = math.floor(", 1, true)
local _, b = string.find(client, "local panelH = AGENCY_TOP + high + 14\n", a, true)
local size = luau.load("local n, maxW, maxH, modal = ...\nlocal CELL_GAP, AGENCY_TOP, CONTROLS_H = 8, 96, 88\nlocal function gridCols(one) if one then return n end return if n > 8 then 5 elseif n <= 4 then 2 elseif n <= 6 then 3 else 4 end\nlocal cols = gridCols()\n"
	.. string.sub(client, a, b) .. "\nreturn cols, tile, high, panelW, panelH, half")
-- name, whole screen, safe width (without the notches), top bar height
for _, s in { { "a06 705x338", 757, 360, 705, 58 }, { "844x390 notch", 844, 390, 750, 58 }, { "874x402 notch", 874, 402, 750, 58 }, { "932x430 notch", 932, 430, 814, 58 }, { "667x375", 667, 375, 667, 58 }, { "568x320", 568, 320, 568, 58 }, { "PC 739x596", 739, 596, 739, 58 }, { "PC 1366x768", 1366, 768, 1366, 58 } } do
	local short = math.min(s[2], s[3])
	local phone, pc = math.min(short / 390, s[2] / 844), math.min(short / 720, s[2] / 1280) -- (Kit.ScaleFor; the PC part roughly)
	local k = phone + (pc - phone) * math.clamp((short - 500) / 220, 0, 1)
	local under = s[5] / k
	for _, n in { 8, 4 } do
		local cols, tile, high, w, h, half = size(n, (s[2] / k - 16) / 0.9, math.min((s[3] / k - under - 16) / 0.9, 560), { pool = {} })
		local px = k * 0.9
		local cardH = if cols == n then high else tile
		print(("%-15s %d trainers: %d in a row, card %3.0f x %3.0f px, panel %3.0f of %d px, bottom of the buttons %3.0f of %d"):format(s[1], n, cols, tile * px, cardH * px, w * px, s[4], s[5] + (h + 88) * px, s[3]))
		if cols == n then assert(w * px <= s[4] - 8, "too wide") assert(cardH * px >= 66, "the chance stays hidden") end
	end
end
