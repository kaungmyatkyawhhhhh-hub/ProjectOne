-- Ned before the shop, only for a brand-new player of the new start (Config.FirstMinute.Fresh). Goes in AFTER money's patch.
-- { script, old text, new text }: every old text must be found exactly once in the live source (read from v5026).
-- A saved step number only moves forward, so the shop can't simply swap places with Ned: a second ShopBar step is added at the end.
--   today:      GrowthSpurt1 > ShopBar > BeatNed > Done          new start:  GrowthSpurt1 > BeatNed > ShopBar (2nd) > Done
return {
	{ "ReplicatedStorage.Shared.Config.Onboarding", [[		target = "Ned", name = "NOODLE NED", label = "GO TO NED", done = { type = "beatNed" } },
}]], [[		target = "Ned", name = "NOODLE NED", label = "GO TO NED", done = { type = "beatNed" } },
	{ id = "ShopBar", waitGrow = true, text = "Buy the POWER BAR at Coach Dex's shop!", onMachineText = "{LEAVE}, then go to Coach Dex's shop.",
		target = "Coach", name = "SHOP", label = "GO TO SHOP", goForge = true, done = { type = "barOwned" }, guides = { "PumpShop" } }, -- (first minute: the shop after Ned)
}
Onboarding.NedFirst = true -- (first minute: money's share counts as 0 without this)]] },
	{ "ReplicatedStorage.Shared.Config.Onboarding", [[	if step.id == "ShopBar" then Onboarding.ShopStep = index end]], [[	if step.id == "ShopBar" and not Onboarding.ShopStep then Onboarding.ShopStep = index end
	if step.id == "BeatNed" then Onboarding.NedStep = index end]] },
	{ "ReplicatedStorage.Shared.Config.Onboarding", [[function Onboarding.NextStep(current: number, spurts: number): number
]], [[function Onboarding.NextStep(current: number, spurts: number, fresh: boolean?): number
	if fresh and current == Onboarding.FirstGrowthStep and spurts >= 1 then return Onboarding.NedStep end
	if not fresh and current == Onboarding.NedStep then return Onboarding.Done end
]] },
	{ "ServerScriptService.Server.PlayerData", [[step == Onboarding.NextStep(current, data.growthSpurts or 0)]], [[step == Onboarding.NextStep(current, data.growthSpurts or 0, require(Config.FirstMinute).Fresh(data))]] },
	{ "StarterPlayer.StarterPlayerScripts.TutorialClient", [[Onboarding.NextStep(stepIndex, ClientData.Get().growthSpurts or 0)]], [[Onboarding.NextStep(stepIndex, ClientData.Get().growthSpurts or 0, require(Shared.Config.FirstMinute).Fresh(ClientData.Get()))]] },
	{ "StarterPlayer.StarterPlayerScripts.TutorialClient.Round2", [[Onboarding.NextStep(stepIndex, ClientData.Get().growthSpurts or 0)]], [[Onboarding.NextStep(stepIndex, ClientData.Get().growthSpurts or 0, require(Shared.Config.FirstMinute).Fresh(ClientData.Get()))]] },
	-- while the first minute shows its own scene (on a machine, or a scene is changing) the old tutorial draws nothing. Walked off: its arrow is back
	{ "StarterPlayer.StarterPlayerScripts.TutorialClient.Round2", [[	if step.waitGrow and growthRunning() then]], [[	local me = game:GetService("Players").LocalPlayer
	if (step.waitGrow and growthRunning()) or (me:GetAttribute("FirstMinute") == true and (onMachine or me:GetAttribute("FirstMinutePause") == true)) then]] },
	-- the old goal pill and the old GROW buttons (a second thing to tap, and the OLD growth scene): away on a machine and in the steps that have their own button
	{ "ReplicatedStorage.Shared.UI.GlowWalk", [[	local o, action, inTutorial = current()
	if STUDIO then]], [[	local first = player:GetAttribute("FirstStep")
	if player:GetAttribute("FirstMinute") == true and (lifting or player:GetAttribute("OnMachine") == true or player:GetAttribute("FirstMinutePause") == true or first == "Ready" or first == "Grow" or first == "Coins" or first == "Shop") then
		gui.Enabled, order, jokeUntil = false, nil, 0
		lead(nil, true)
		return
	end
	local o, action, inTutorial = current()
	if STUDIO then]] },
	{ "StarterPlayer.StarterPlayerScripts.ProgressClient.Round2", [[local function growNow()
	needsModal.close()]], [[local function growNow()
	if player:GetAttribute("FirstMinute") == true then return end -- (its own GROW! does it)
	needsModal.close()]] },
	{ "StarterPlayer.StarterPlayerScripts.ProgressClient.Round2", [[	strip.Visible = started and (not progress.maxed]], [[	strip.Visible = started and player:GetAttribute("FirstMinute") ~= true and (not progress.maxed]] },
	{ "StarterPlayer.StarterPlayerScripts.ProgressClient.Round2", [[UIBus.TutorialChanged.Event:Connect(function() refresh() end)
]], [[UIBus.TutorialChanged.Event:Connect(function() refresh() end)
player:GetAttributeChangedSignal("FirstMinute"):Connect(function() refresh() end)
]] },
	{ "StarterPlayer.StarterPlayerScripts.ProgressClient.Round2", [[tile.Activated:Connect(function()
]], [[tile.Activated:Connect(function()
	if player:GetAttribute("FirstMinute") == true then return end
]] },
	-- the start spot must not pull a child off the bench (a phone whose old tutorial starts late)
	{ "ServerScriptService.Server.ActionService", [[data.onboarding.tutorialStep ~= 1 or not Onboarding.StartSpot then return end]], [[data.onboarding.tutorialStep ~= 1 or not Onboarding.StartSpot or player:GetAttribute("OnMachine") == true then return end]] },
	-- no "+EXP", "x5!" or hype words in it
	{ "StarterPlayer.StarterPlayerScripts.TutorialTapsClient", [[	if not UIBus.TutorialRunning() or not machine or machine.trains == "Stamina" then return end]], [[	if not UIBus.TutorialRunning() or not machine or machine.trains == "Stamina" or game:GetService("Players").LocalPlayer:GetAttribute("FirstMinute") == true then return end]] },
	{ "StarterPlayer.StarterPlayerScripts.LiftVibeClient", [[	if type(machine) ~= "table" or type(reps) ~= "number" then return end]], [[	if type(machine) ~= "table" or type(reps) ~= "number" or player:GetAttribute("FirstMinute") == true then return end]] },
	-- daily gift, Favorite window and the rest of the queue wait until it is over
	{ "ReplicatedStorage.Shared.UI.UIBus", [[	if UIBus.InTutorial() then return true end
	local Shared = script.Parent.Parent
	local okS, LiveSwitches]], [[	if UIBus.InTutorial() or game:GetService("Players").LocalPlayer:GetAttribute("FirstMinute") == true then return true end
	local Shared = script.Parent.Parent
	local okS, LiveSwitches]] },
	-- the first growth can't be tapped away before the new body is ready (bodies: about 1.9 s from the gold glow, the figure goes at about 3.2 s).
	-- A child who just hammered GROW! goes on tapping. For everybody's Growth Spurt 1 while bodies' switch is on. After 4 s a tap shortens the look as always
	{ "ReplicatedStorage.Shared.VFX.GrowthFX", [[		tap.Activated:Connect(function() if os.clock() - startedAt >= SKIP_AFTER then skipped = true end end)]], [[		-- (read now: the server's new number can come before the tap)
		local skipAfter = if hooks.first or (GrowthSpurts.FirstGrowthSince and GrowthSpurts.FirstGrowthSince() and (ClientData.Get().growthSpurts or 0) == 0) then 4 else SKIP_AFTER
		tap.Activated:Connect(function() if os.clock() - startedAt >= skipAfter then skipped = true end end)]] },
	-- "You grew! Muscle tier 1" at a quarter of the bar: not while the body really stays the same until the first growth (bodies), in both halves of the test
	{ "StarterPlayer.StarterPlayerScripts.ProgressClient.Round2", [[	if not character then return end
	Audio.Play2D("Grew")]], [[	if not character then return end
	if player:GetAttribute("FirstMinute") == true then return end
	local data = ClientData.Get()
	if GrowthSpurts.FirstGrowthSince and GrowthSpurts.FirstGrowthSince() and (data.growthSpurts or 0) == 0 and type(data.onboarding) == "table" and data.onboarding.size0 == true then return end
	Audio.Play2D("Grew")]] },
}
