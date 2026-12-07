-- 7 Dec 2026 (worker plates): owner "sometimes it keep saying BAR IS FULL when it only has 2 or 1 plate".
-- CAUSE: the plate rack's "full" check was not the sleeve. It refused any plate whose total passed the machine's weight
-- LADDER (Machines.LoadTier = the last ladder step under bar + 2 x 8 x your heaviest plate). Light machines' ladders end at
-- ~1.8x their top weight (8 plate tiers x +10%), so 2 pairs of 100s (or a few 45s) on a curl / row bar ran off the end of
-- the ladder: "BAR IS FULL" with 1-2 plates. Pre-Gem saves were also clamped by MachineClient refreshTier to the base ladder
-- (plate steps hidden) while the rack let you go further, so a plate came back off 3 s later.
-- FIX: loading is free up to a PHYSICALLY full sleeve (the real plate thicknesses, PlateLook.Thickness, against
-- Machines.SleeveRoom); the weight step snaps to the heaviest ladder step <= the total (the last step when past it); lifting
-- past what you can is TOO HEAVY as before. The full message says what to do.
local RS = game:GetService("ReplicatedStorage")
local SES = game:GetService("ScriptEditorService")
local function patch(script, edits)
	local s = script.Source
	for _, e in ipairs(edits) do
		local a, b = string.find(s, e[1], 1, true)
		assert(a, script.Name .. ": not found: " .. string.sub(e[1], 1, 70))
		assert(not string.find(s, e[1], b + 1, true), script.Name .. ": found twice: " .. string.sub(e[1], 1, 70))
		s = string.sub(s, 1, a - 1) .. e[2] .. string.sub(s, b + 1)
	end
	assert(loadstring(s), script.Name .. ": does not compile")
	SES:UpdateSourceAsync(script, function() return s end)
end

-- 1) Machines.LoadTier: a plate machine may LOAD any step of its ladder (the rack's sleeve check is the real limit)
patch(RS.Shared.Config.Machines, {
	{ [[	if machine.plateKind == "Bar" or machine.plateKind == "Stack" then
		local heaviest = 45]],
	[[	-- (7 Dec, owner: "BAR IS FULL when it only has 2 or 1 plate") a plate machine loads ANY step: the plate rack stops only
	-- when the sleeve is physically full (PlateRack sleeveFull); lifting past OverTier is TOO HEAVY (client + server)
	if machine.plateKind == "Bar" or machine.plateKind == "Stack" then
		return #machine.tiers
	end
	if false then
		local heaviest = 45]] },
})

-- 2) PlateRack: snap over the whole ladder, physical sleeve check, a message that says what to do
patch(RS.Shared.UI.PlateRack, {
	{ [[local function snap(s, weight: number): number
	local best = 1
	for index = 1, s.load do]],
	[[local function snap(s, weight: number): number
	local best = 1
	for index = 1, math.max(s.load, if s.tutorial then 1 else #s.machine.tiers) do]] },
	{ [[	if delta > 0 and target > s.machine.tiers[s.load].weight + 1e-6 then
		counts[plate.key] = before
		deny("BAR IS FULL")
		require(Shared.UI.Notify).Toast("BAR IS FULL", "No room for more plates on this bar", "lock", Colors.Gold, "plateLocked")
		return
	end]],
	[[	-- (7 Dec, owner: "BAR IS FULL when it only has 2 or 1 plate") the bar is full only when the sleeve is: the real plate
	-- thicknesses (PlateLook.Thickness, the new thick forged plates included) against Machines.SleeveRoom, one side
	if delta > 0 then
		local byKey = {}
		for _, p in ipairs(list) do byKey[p.key] = p end
		local length, n = 0, 0
		for key, c in pairs(counts) do
			local p = byKey[key]
			if p and c > 0 then
				length += c * PlateLook.Thickness(if p.tier then { tier = p.tier } else { lb = p.lb })
				n += c
			end
		end
		length += math.max(0, n - 1) * 0.01
		if n > 1 and length > Machines.SleeveRoom + 1e-6 then
			counts[plate.key] = before
			deny("BAR IS FULL")
			require(Shared.UI.Notify).Toast("BAR IS FULL", "No room on the sleeve: tap REMOVE, then load heavier plates", "lock", Colors.Gold, "plateLocked")
			return
		end
		-- the tutorial keeps its weight (it teaches one lift)
		if s.tutorial and target > s.machine.tiers[s.load].weight + 1e-6 then
			counts[plate.key] = before
			deny("FINISH THE TUTORIAL FIRST")
			return
		end
	end]] },
})

-- 3) MachineClient refreshTier: a plate machine's card follows the rack past the base ladder (pre-Gem saves too)
patch(game.StarterPlayer.StarterPlayerScripts.MachineClient, {
	{ [[		maxView = math.min(limit, math.max(maxView, Machines.LoadTier(machine, ClientData.Get().machines[machine.id], mainLevel(machine), platesOwned(), UIBus.TutorialRunning())))]],
	[[		maxView = math.max(maxView, Machines.LoadTier(machine, ClientData.Get().machines[machine.id], mainLevel(machine), platesOwned(), UIBus.TutorialRunning())) -- (7 Dec: no base-ladder clamp: the rack loads freely, BAR IS FULL bug)]] },
})
return "patched"
