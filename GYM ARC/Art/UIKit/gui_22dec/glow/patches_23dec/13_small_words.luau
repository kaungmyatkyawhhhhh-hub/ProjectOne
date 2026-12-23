-- 13. Four small words from list C of the v4778 check. Run in Edit, once, after 12. All or nothing. No uploads. Both looks.
-- Dex no longer says "Tap one" with no items; the aura count leaves out the roll card; the trainers' TOTAL has two lines; PREMIUM on the Christmas Pass is as big as FREE.
local UI = game.ReplicatedStorage.Shared.UI
local C = game.StarterPlayer.StarterPlayerScripts
local PATCH = {
	{ game.ReplicatedStorage.Shared.Config.Guides, {
		{ 'line = "Boosts you get land here. Tap one to use it." }', 'line = "Boosts you get land here." }' },
	} },
	{ C.InventoryClient, {
		{ "for _, e in ipairs(entries) do if not e.dim then owned += 1 end end", "for _, e in ipairs(entries) do if not e.dim and e.key ~= \"roll\" then owned += 1 end end" },
	} },
	{ UI.TrainersPanel, {
		{ "\tKit.Fit(totalMain, 11, 7)\n", "\tKit.Fit(totalMain, 11, 7, 2)\n" },
		{ "\t\t\tat(expBar, 8, 16 + b, w - 16, 22)\n\t\t\tlocal by = b + 46\n\t\t\tlocal bw = math.floor((w - 24) / 2)\n\t\t\tat(equipButton, 8, by, bw, BUTTON_H)\n\t\t\tat(nextCell, 16 + bw, by, w - 24 - bw, BUTTON_H)\n\t\t\tat(totalMain, 8, by + BUTTON_H + 9, w - 24 - BEST_W, 14)\n",
			"\t\t\tat(expBar, 8, 16 + b, w - 16, 22)\n\t\t\tlocal by = b + 46\n\t\t\tlocal bw = math.floor((w - 24) / 2)\n\t\t\tat(equipButton, 8, by, bw, BUTTON_H)\n\t\t\tat(nextCell, 16 + bw, by, w - 24 - bw, BUTTON_H)\n\t\t\tat(totalMain, 8, by + BUTTON_H + 2, w - 24 - BEST_W, 30)\n" },
		{ "\t\t\tlocal by = b + 174\n\t\t\tlocal bw = math.floor((w - 24) / 2)\n\t\t\tat(equipButton, 8, by, bw, BUTTON_H)\n\t\t\tat(nextCell, 16 + bw, by, w - 24 - bw, BUTTON_H)\n\t\t\tat(totalMain, 8, by + BUTTON_H + 9, w - 24 - BEST_W, 14)\n",
			"\t\t\tlocal by = b + 174\n\t\t\tlocal bw = math.floor((w - 24) / 2)\n\t\t\tat(equipButton, 8, by, bw, BUTTON_H)\n\t\t\tat(nextCell, 16 + bw, by, w - 24 - bw, BUTTON_H)\n\t\t\tat(totalMain, 8, by + BUTTON_H + 2, w - 24 - BEST_W, 30)\n" },
		{ [[totalMain.Text = string.format("TOTAL +%d%% %s (MAX +%d%%)", totals[1].pct, totals[1].label or STAT[totals[1].kind][3], if totals[1].label then cap * Trainers.FocusMult else cap)]],
			[[totalMain.Text = string.format("%s +%d%%\n%s", if totals[1].pct >= (if totals[1].label then cap * Trainers.FocusMult else cap) then "MAX" else "TOTAL", totals[1].pct, totals[1].label or STAT[totals[1].kind][3])]] },
		{ [[totalMain.Text = string.format("TOTAL +0%% (MAX +%d%%)", cap)]], [[totalMain.Text = "TOTAL +0%"]] },
	} },
	{ C.XmasPassClient, {
		{ "Size = UDim2.fromOffset(64, TRACK_H), Parent = right })", "Size = UDim2.fromOffset(82, TRACK_H), Parent = right })" },
		{ "Position = UDim2.fromOffset(0, PREM_Y), Size = UDim2.fromOffset(60, TILE)", "Position = UDim2.fromOffset(0, PREM_Y), Size = UDim2.fromOffset(78, TILE)" },
		{ "Position = UDim2.fromOffset(0, FREE_Y), Size = UDim2.fromOffset(60, TILE)", "Position = UDim2.fromOffset(0, FREE_Y), Size = UDim2.fromOffset(78, TILE)" },
		{ "premWord.TextSize = 11 -- (23 Dec: \"PREMIU / M\")\n", "premWord.TextSize = freeWord.TextSize -- (23 Dec: \"PREMIU / M\", then too tiny: the word column is wider now)\n" },
		{ "Position = UDim2.fromOffset(64, TRACK_TOP),\n\tSize = UDim2.new(1, -64, 0, TRACK_H)", "Position = UDim2.fromOffset(82, TRACK_TOP),\n\tSize = UDim2.new(1, -82, 0, TRACK_H)" },
	} },
}
assert(game.PlaceId == 80031260599632, "wrong place")
local out = {}
for _, item in ipairs(PATCH) do
	local s, src = item[1], item[1].Source
	for n, pair in ipairs(item[2]) do
		local a, b = src:find(pair[1], 1, true)
		assert(a and not src:find(pair[1], b + 1, true), "nothing was changed: " .. s:GetFullName() .. " edit " .. n .. " matches " .. (if a then "twice" else "never"))
		src = src:sub(1, a - 1) .. pair[2] .. src:sub(b + 1)
	end
	local ok, err = loadstring(src)
	assert(ok or not loadstring(s.Source), "nothing was changed: " .. s:GetFullName() .. ": " .. tostring(err))
	table.insert(out, { s, src })
end
for _, item in ipairs(out) do item[1].Source = item[2] end
return #out .. " scripts"
