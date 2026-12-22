-- Edit-mode installer for the hero. DRY = true only builds + compiles the patched sources (changes nothing).
-- New modules LoadedAura / LoadedReveal and the LoadedMeshes folder go in separately (multi_edit, insert_asset 88483926202877).
local DRY = true
local RS, SP = game.ReplicatedStorage, game.StarterPlayer.StarterPlayerScripts
local log = {}
local function patch(s, reps)
	local src = s.Source
	for i, r in ipairs(reps) do
		local a, b = src:find(r[1], 1, true)
		assert(a, s.Name .. " patch " .. i .. ": text not found")
		assert(not src:find(r[1], b + 1, true), s.Name .. " patch " .. i .. ": found twice")
		src = src:sub(1, a - 1) .. r[2] .. src:sub(b + 1)
	end
	local f, err = loadstring(src)
	table.insert(log, s.Name .. (if f then " compiles, +" .. (#src - #s.Source) .. " chars" else " ERROR " .. tostring(err)))
	if f and not DRY then s.Source = src end
end
patch(RS.Shared.VFX.AuraVFX, {
	{ "function AuraVFX.Build(character, auraName, opts)\n", [=[function AuraVFX.Build(character, auraName, opts)
	-- (22 Dec, "LOADED") a look with its own 3D back piece is built by LoadedAura (same handle API)
	if not (opts and opts.classic) then
		local okL, Loaded = pcall(function() return require(script.Parent:FindFirstChild("LoadedAura") :: any) end)
		if okL and Loaded.Looks[auraName] then
			local okB, handle = pcall(Loaded.Build, character, auraName, opts)
			if okB and handle then return handle end
			if not okB then warn("[AuraVFX] LoadedAura: " .. tostring(handle)) end
		end
	end
]=] } })
patch(SP.AuraRollClient, {
	{ "local gen = 0 -- (each roll; a late close never hides the next roll)\n", [=[local gen = 0 -- (each roll; a late close never hides the next roll)
local hero = nil -- (22 Dec) the LoadedReveal on screen: you, wearing the top aura
local function dropHero()
	if hero then hero.Destroy() hero = nil end
end
]=] },
	{ "	hint.Visible = false\n	tween(scrim, 0.2, { BackgroundTransparency = 1 })\n", "	hint.Visible = false\n	dropHero()\n	tween(scrim, 0.2, { BackgroundTransparency = 1 })\n" },
	{ "	-- land\n	local aura = Auras.ById[best.id]\n", [=[	-- (22 Dec, "LOADED") a look with its own back piece: no card, the scene is you putting it on
	local top = Auras.ById[best.id]
	local okL, Loaded = pcall(function() return require(Shared.VFX:FindFirstChild("LoadedAura") :: any) end)
	if okL and top.look and Loaded.Looks[top.look] then
		roller.Text = ""
		skipRoller = false
		tween(scrim, 0.15, { BackgroundTransparency = 0 })
		local okH, h = pcall(function()
			return require(Shared.VFX.LoadedReveal).Play({
				parent = fxLayer, root = root, look = top.look, rarity = Auras.RollTiers[best.tier].rarity, color = RARITY[Auras.RollTiers[best.tier].rarity] or WHITE,
				name = top.name, odds = oneIn(top.chance or 0.01), perk = top.bonus,
				result = if best.new then (if best.equipped then "NEW! WEARING IT" else "NEW!") else ("+" .. fmt(best.coins or 0) .. " COINS"),
				sound = function(kind) sound(if kind == "hit" then LAND_SOUND[best.tier] else "GeneticsPop") end,
				flash = function() flash(0.55, 0.3) end,
				skip = function() return skipRoller end,
			})
		end)
		if okH and h then
			hero = h
			canClose = true
			closeAt = os.clock() + 0.35
			task.delay(0.8, function() if canClose then hint.Visible = true end end)
			if #results == 1 then return end
			-- a batch: a tap (or 6 s) moves on to all five cards
			skipRoller = false
			canClose = false
			local t0 = os.clock()
			while not skipRoller and os.clock() - t0 < 6 do task.wait() end
			hint.Visible = false
			dropHero()
		else
			warn("[AuraRoll] LoadedReveal: " .. tostring(h))
			for _, x in ipairs(fxLayer:GetChildren()) do x:Destroy() end
		end
	end
	-- land
	local aura = Auras.ById[best.id]
]=] } })
patch(SP.AuraClient, {
	{ "	if maxed and not entry.maxed then\n		entry.handle:Burst()\n", [=[	if maxed and not entry.maxed then
		entry.handle:Burst()
		-- (22 Dec) the 100% pump burst was silent: yours in your ears, others' where they stand
		if other == player then Audio.Play2D("AuraBurst")
		else
			local at = character and character:FindFirstChild("HumanoidRootPart")
			if at then Audio.PlayAt("AuraBurst", at) end
		end
]=] } })
return table.concat(log, "\n") .. "\nDRY=" .. tostring(DRY)
