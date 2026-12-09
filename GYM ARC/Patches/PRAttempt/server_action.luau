	-- (10 Dec, batch 3 #7, owner-approved PR ATTEMPT: Shared.UI.PRAttempt) once per plate tier per PLAYER: saved in
	-- data.prAttemptTiers["k"] (and every lower tier, so a veteran gets one, not a flurry); plate tier 4+ also tells the
	-- people nearby through the lifter's "PRAttempt" attribute (PRAttemptAlertClient: small, rare toast)
	PRAttempt = function(player, k)
		local session = sessions[player]
		local data = PlayerData.Get(player)
		if not session or not data or type(k) ~= "number" or k ~= k or k ~= math.floor(k) or k < 2 or k > #PlateTiersConfig.TotalGate then return end
		if PlateTiersConfig.Owned(data) < k then return end
		if type(data.prAttemptTiers) ~= "table" then data.prAttemptTiers = {} end
		if data.prAttemptTiers[tostring(k)] then return end
		for i = 2, k do data.prAttemptTiers[tostring(i)] = true end
		local machine = session.machine
		local progress = PlayerData.GetMachine(player, machine.id)
		local tierIndex = Machines.LiftTier(machine, progress, data.muscles[machine.muscles[1].id].level, PlateTiersConfig.Access(data))
		local tier = machine.tiers[tierIndex]
		if k >= 4 and tier and tonumber(tier.plateTier) == k then
			player:SetAttribute("PRAttempt", Machines.WeightText(tier) .. "|" .. math.floor(workspace:GetServerTimeNow()))
		end
	end,
