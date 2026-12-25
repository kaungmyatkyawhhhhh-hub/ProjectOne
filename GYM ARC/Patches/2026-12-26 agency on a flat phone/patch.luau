-- TRAINER AGENCY ON A FLAT PHONE (26 Dec, menus). The panel was 275 px wide: title under the coins, bins on the names, no chances.
-- Now such a screen gets ONE row of taller cards over the free width: whole names, the chance under them, the bin in the top corner.
-- PC, tablets and higher phones keep their two rows. Run in Edit (with the Founder lock): every old text is checked first,
-- nothing is written if one is missing or there twice. Way back: UNDO = true.
local UNDO = false
local EDITS = {
	TrainerClient = {
		{ "local function gridCols(): number\n\tlocal n = 0\n\tfor _, trainer in ipairs(Trainers.List) do if shownOnGrid(trainer) then n += 1 end end\n",
			"local function gridCols(oneRow: boolean?): number\n\tlocal n = 0\n\tfor _, trainer in ipairs(Trainers.List) do if shownOnGrid(trainer) then n += 1 end end\n\tif oneRow then return n end -- (26 Dec, layoutWindow: a flat phone)\n" },
		{ "if slotPx > 0 and gridCols() ~= slotCols and", "if slotPx > 0 and gridCols(modal.pool.oneRow) ~= slotCols and" },
		{ "-math.ceil(CELL_GAP * (cols - 1) / cols), 0.5, -CELL_GAP / 2) end", "-math.ceil(CELL_GAP * (cols - 1) / cols), if modal.pool.oneRow then 1 else 0.5, if modal.pool.oneRow then 0 else -CELL_GAP / 2) end" },
		-- a narrow card: \"x2\" and the bin go to the top corners, clear of the name and the chance
		{ "TextSize = countSize, AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -6, 1, -4),", "TextSize = countSize, AnchorPoint = Vector2.new(1, if modal.pool.oneRow then 0 else 1), Position = if modal.pool.oneRow then UDim2.new(1, -6, 0, 4) else UDim2.new(1, -6, 1, -4)," },
		{ "AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 6, 1, -4), Size = UDim2.fromOffset(binSize, binSize)", "AnchorPoint = Vector2.new(0, if modal.pool.oneRow then 0 else 1), Position = if modal.pool.oneRow then UDim2.fromOffset(6, 6) else UDim2.new(0, 6, 1, -4), Size = UDim2.fromOffset(binSize, binSize)" },
		{ [[
		local tile = math.clamp(math.floor((maxH - CONTROLS_H - AGENCY_TOP - 14 - CELL_GAP) / 2), 70, 165)
		if cols * tile + (cols - 1) * CELL_GAP + 28 > maxW then tile = math.floor((maxW - 28 - (cols - 1) * CELL_GAP) / cols) end
		local panelW = cols * tile + (cols - 1) * CELL_GAP + 28
		local panelH = AGENCY_TOP + 2 * tile + CELL_GAP + 14
]], [[
		local half = math.floor((maxH - CONTROLS_H - AGENCY_TOP - 14 - CELL_GAP) / 2)
		local tile = math.clamp(half, 70, 165)
		if cols * tile + (cols - 1) * CELL_GAP + 28 > maxW then tile = math.floor((maxW - 28 - (cols - 1) * CELL_GAP) / cols) end
		local high = 2 * tile + CELL_GAP
		-- (26 Dec) a flat phone has no height for two rows of readable cards, but free width: one row, taller cards (780: the
		-- widest panel that stays clear of the notches)
		local each = gridCols(true)
		local wide = math.min(120, math.floor((math.min(maxW, 780) - 28 - (each - 1) * CELL_GAP) / math.max(each, 1)))
		modal.pool.oneRow = half < 90 and wide >= 80
		if modal.pool.oneRow then cols, tile, high = each, wide, math.clamp(2 * half + CELL_GAP, 96, 126) end
		local panelW = cols * tile + (cols - 1) * CELL_GAP + 28
		local panelH = AGENCY_TOP + high + 14
]] },
	},
	Dress = {
		{ [[
				level.Position, level.Size = UDim2.fromScale(0.5, 0.79), UDim2.fromScale(0.6, 0.18)
				item.Position, item.Size = level.Position, level.Size
]], [[
				level.Position, level.Size = UDim2.fromScale(0.5, 0.79), UDim2.fromScale(0.6, 0.18)
				tall = card:FindFirstChild("QuickSell") ~= nil and card.AbsoluteSize.X < h * 0.85
				if tall then -- (26 Dec, the Trainer Agency on a flat phone: one row of tall cards, the name may take two lines)
					name.Position, name.Size = UDim2.fromScale(0.5, 0.5), UDim2.fromScale(0.98, 0.27)
					level.Size = UDim2.fromScale(0.86, 0.18)
					require(script.Parent.Parent.Kit).Fit(name, 15, 11, 2)
				end
				item.Position, item.Size = level.Position, level.Size
]] },
		{ "\t\tlocal small = false\n\t\tlocal function fit()\n\t\t\tlocal h = card.AbsoluteSize.Y\n", "\t\tlocal small, tall = false, false\n\t\tlocal function fit()\n\t\t\tlocal h = card.AbsoluteSize.Y\n" },
		{ "\t\tcard:GetPropertyChangedSignal(\"AbsoluteSize\"):Connect(fit)\n\t\tlevel:GetPropertyChangedSignal(\"Visible\")", "\t\tcard:GetPropertyChangedSignal(\"AbsoluteSize\"):Connect(fit)\n\t\tname:GetPropertyChangedSignal(\"Position\"):Connect(function() if tall and name.Position ~= UDim2.fromScale(0.5, 0.5) then fit() end end) -- (the card puts it back at the top on every change)\n\t\tlevel:GetPropertyChangedSignal(\"Visible\")" },
	},
}

local function count(text: string, part: string): (number, number?, number?)
	local n, from, first, last = 0, 1, nil, nil
	while true do
		local a, b = string.find(text, part, from, true)
		if not a then return n, first, last end
		n += 1
		if n == 1 then first, last = a, b end
		from = b + 1
	end
end
local function patched(name: string, source: string, undo: boolean): string
	for i, edit in ipairs(EDITS[name]) do
		local old, new = edit[if undo then 2 else 1], edit[if undo then 1 else 2]
		local n, a, b = count(source, old)
		assert(n == 1, ("%s edit %d: old text found %d times, nothing written"):format(name, i, n))
		source = string.sub(source, 1, a - 1) .. new .. string.sub(source, b + 1)
	end
	return source
end
if game == nil then return { patched = patched, EDITS = EDITS } end -- (test.luau)

local where = { TrainerClient = game:GetService("StarterPlayer").StarterPlayerScripts.TrainerClient, Dress = game:GetService("ReplicatedStorage").Shared.UI.IconMenus.Dress }
local ready = {}
for name, item in where do
	ready[name] = patched(name, item.Source, UNDO)
	assert(loadstring(ready[name]), name .. " does not compile, nothing written")
end
for name, source in ready do where[name].Source = source end
return ("TrainerClient %d, Dress %d characters"):format(#ready.TrainerClient, #ready.Dress)
