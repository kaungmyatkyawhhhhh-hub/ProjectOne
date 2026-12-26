-- Ned before the shop, only for a brand-new player of the new start (Config.FirstMinute.Fresh). Goes in AFTER money's patch.
-- { script, old text, new text }: every old text must be found exactly once in the live source (read from v5026).
-- A script with a child "Round2" is named without it: all_in_one.luau changes the half that runs (Config/GlowUI; 26 Dec: Hud is off, so the parent) and the other one too.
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
	-- while the first minute shows its own scene (on a machine, or a scene is changing) the old tutorial draws nothing. Walked off: its arrow is back
	{ "StarterPlayer.StarterPlayerScripts.TutorialClient", [[	if step.waitGrow and growthRunning() then]], [[	local me = game:GetService("Players").LocalPlayer
	if (step.waitGrow and growthRunning()) or (me:GetAttribute("FirstMinute") == true and (onMachine or me:GetAttribute("FirstMinutePause") == true or table.find({ "Ready", "Grow", "Coins", "Shop" }, me:GetAttribute("FirstStep")) ~= nil)) then]] },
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
	{ "StarterPlayer.StarterPlayerScripts.ProgressClient", [[local function growNow()
	needsModal.close()]], [[local function growNow()
	if player:GetAttribute("FirstMinute") == true then return end -- (its own GROW! does it)
	needsModal.close()]] },
	{ "StarterPlayer.StarterPlayerScripts.ProgressClient", [[	strip.Visible = started and (not progress.maxed]], [[	strip.Visible = started and player:GetAttribute("FirstMinute") ~= true and (not progress.maxed]] },
	{ "StarterPlayer.StarterPlayerScripts.ProgressClient", [[UIBus.TutorialChanged.Event:Connect(function() refresh() end)
]], [[UIBus.TutorialChanged.Event:Connect(function() refresh() end)
player:GetAttributeChangedSignal("FirstMinute"):Connect(function() refresh() end)
]] },
	{ "StarterPlayer.StarterPlayerScripts.ProgressClient", [[tile.Activated:Connect(function()
]], [[tile.Activated:Connect(function()
	if player:GetAttribute("FirstMinute") == true then return end
]] },
	-- the start spot must not pull a child off the bench (a phone whose old tutorial starts late)
	{ "ServerScriptService.Server.ActionService", [[data.onboarding.tutorialStep ~= 1 or not Onboarding.StartSpot then return end]], [[data.onboarding.tutorialStep ~= 1 or not Onboarding.StartSpot or player:GetAttribute("OnMachine") == true then return end]] },
	-- (coordinator, 26 Dec) the small GO arrow at the screen's edge: not while you lift, for everybody (it lay on the next machine's E key)
	{ "ReplicatedStorage.Shared.UI.GuidePath", [[if edgeGui then edgeGui.Enabled = edgeOn end]], [[if edgeGui then edgeGui.Enabled = edgeOn and player:GetAttribute("OnMachine") ~= true end]] },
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
	{ "StarterPlayer.StarterPlayerScripts.ProgressClient", [[	if not character then return end
	Audio.Play2D("Grew")]], [[	if not character then return end
	if player:GetAttribute("FirstMinute") == true then return end
	local data = ClientData.Get()
	if GrowthSpurts.FirstGrowthSince and GrowthSpurts.FirstGrowthSince() and (data.growthSpurts or 0) == 0 and type(data.onboarding) == "table" and data.onboarding.size0 == true then return end
	Audio.Play2D("Grew")]] },
	-- seen in the first Play (26 Dec): the bench picture (near, between you and Ned), nobody in front of it, no NEW banner, no old rep card, no old TAP TO GROW
	{ "ReplicatedStorage.Shared.LiftView", [[-- upright on a cable / stack machine: only when]], [[-- (26 Dec, first minute) is the picture of this lift there?
function LiftView.On(): boolean return held ~= nil end
-- what Leave goes back to, when there was no walking camera before (the menu's flight ended at the bench)
function LiftView.Before(zoom: number, up: number) if held then held.was, held.wasUp = zoom, math.rad(up) end end
-- the look point goes `share` of the way to somebody beside you (a race), at least `zoom` away; nil = back to you. Leave takes it all back
function LiftView.Beside(at: Vector3?, share: number?, zoom: number?)
	local h = held
	local root = h and h.humanoid.Parent and h.humanoid.RootPart
	if not root then return end
	h.plain, h.plainZoom, h.move = h.plain or h.shift, h.plainZoom or h.zoom, (h.move or 0) + 1
	local want, far = h.plain, math.max(h.plainZoom, at and zoom or 0)
	if at then want += root.CFrame:VectorToObjectSpace((at - root.Position) * Vector3.new(1, 0, 1)) * (share or 0.5) end
	if math.abs(far - h.zoom) > 0.2 then
		h.zoom = far
		zoomTo(game:GetService("Players").LocalPlayer, far)
	end
	local mine, from, t0 = h.move, h.shift, os.clock()
	task.spawn(function()
		repeat
			task.wait()
			if held ~= h or h.move ~= mine or not h.humanoid.Parent then return end
			local k = math.min((os.clock() - t0) / 0.4, 1)
			local now = from:Lerp(want, 1 - (1 - k) ^ 3)
			h.humanoid.CameraOffset += now - h.shift
			h.shift = now
			h.humanoid:SetAttribute(SHIFT, now)
		until k >= 1
	end)
end

-- upright on a cable / stack machine: only when]] },
	{ "StarterPlayer.StarterPlayerScripts.NpcLookClient", [[	local line = me.Position - eye
]], [[	if player:GetAttribute("FirstMinute") == true and npc.Name ~= "NoodleNed" and root.CFrame.UpVector.Y > 0.7 and (root.Position - me.Position).Magnitude < 14 then return true end -- (26 Dec: the first minute's picture is only you, and Ned)
	local line = me.Position - eye
]] },
	{ "StarterPlayer.StarterPlayerScripts.UnlockGateClient", [[		if #queue > 0 and not showing and not UIBus.TutorialBoxUp()]], [[		if #queue > 0 and not showing and player:GetAttribute("FirstMinute") ~= true and player:GetAttribute("FirstMinuteAfter") ~= true and not UIBus.TutorialBoxUp()]] },
	{ "StarterPlayer.StarterPlayerScripts.TutorialClient", [[		repCard.Visible = (want or fill) == true
]], [[		repCard.Visible = (want or fill) == true and player:GetAttribute("FirstMinute") ~= true
]] },
	{ "StarterPlayer.StarterPlayerScripts.ProgressClient", [[	local on = started and ready and not alterMode and data ~= nil and (data.growthSpurts or 0) == 0
]], [[	local on = started and ready and not alterMode and data ~= nil and (data.growthSpurts or 0) == 0 and player:GetAttribute("FirstMinute") ~= true
]] },
	{ "ServerScriptService.Server.GymGoerService", [[			if distance < PLAYER_NEAR then return true end
]], [[			if distance < PLAYER_NEAR or (distance < 12 and player:GetAttribute("FirstMinute") == true) then return true end -- (26 Dec: the bench beside a new child is Ned's)
]] },
	{ "StarterPlayer.StarterPlayerScripts.NpcLookClient", [[	local lifter = if ReplicatedStorage:GetAttribute("NpcClearView") == true and player:GetAttribute("OnMachine") == true
		and camera.CameraType ~= Enum.CameraType.Scriptable and body then]], [[	local grows = player:GetAttribute("FirstStep") == "Grow" -- (26 Dec: a gym-goer walked through the first growth)
	local lifter = if ReplicatedStorage:GetAttribute("NpcClearView") == true and (player:GetAttribute("OnMachine") == true or grows)
		and (camera.CameraType ~= Enum.CameraType.Scriptable or grows) and body then]] },
	{ "StarterPlayer.StarterPlayerScripts.TrainerCameraFade", [[local seatedNow = machineHud ~= nil and machineHud:IsA("LayerCollector") and machineHud.Enabled
]], [[local seatedNow = (machineHud ~= nil and machineHud:IsA("LayerCollector") and machineHud.Enabled) or player:GetAttribute("FirstStep") == "Grow" -- (26 Dec: he stood in the first growth)
]] },
	{ "ReplicatedStorage.Shared.UI.IconMenus.Calm", [==[local name = not ready and Calm.Walking() and data and (data.growthSpurts or 0) == 0 and string.match(string.lower(words.needs.Text), "^tap to train (%a+)$") or nil]==], [==[local early = data and ((data.growthSpurts or 0) == 0 or (data.growthSpurts == 1 and player:GetAttribute("StartGroup") == "new" and player:GetAttribute("FirstMinute") ~= true and not require(script.Parent.Parent.UIBus).TutorialRunning())) -- (26 Dec: after the new first minute nothing said where to go)
	local name = not ready and Calm.Walking() and early and (string.match(string.lower(words.needs.Text), "^tap to train (%a+)$") or (data.growthSpurts == 1 and (string.match(string.lower(words.needs.Text), "^needs (%a+)") or "now"))) or nil]==] },
	{ "ReplicatedStorage.Shared.UI.IconMenus.Calm", [==[Calm.Line("Tap the bar to train " .. string.upper(name) .. "!", math.huge)]==], [==[

		local after = data.growthSpurts == 1 -- (they have just bought a POWER BAR and stand among barbells: "the bar" says nothing. The line itself is the button)
		Calm.Line((if name == "now" then "Tap here to train" else (if after then "Tap here to train " else "Tap the bar to train ") .. string.upper(name)) .. "!", math.huge, if after then function() tapped = asked require(script.Parent.Parent.UIBus).OpenNeeds:Fire() end else nil)]==] },
	{ "ReplicatedStorage.Shared.UI.IconMenus.Calm", [==[function Calm.Line(text: string, seconds: number?)]==], [==[function Calm.Line(text: string, seconds: number?, tap: (() -> ())?)]==] },
	{ "ReplicatedStorage.Shared.UI.IconMenus.Calm", [==[	M.Text(line, text, 15, 44, 9, wide - 50, nil, LEFT)]==], [==[	M.Text(line, text, 15, 44, 9, wide - 50, nil, LEFT)
	if tap then
		local b = Glow.New("TextButton", { Name = "Tap", Text = "", BackgroundTransparency = 1, Position = UDim2.fromOffset(-6, -6), Size = UDim2.new(1, 12, 1, 12), ZIndex = 50 }, line)
		;(b :: any).Activated:Connect(tap)
	end]==] },
	{ "StarterPlayer.StarterPlayerScripts.MachineClient", [==[	if not current then return end
	local data = ClientData.Get()
	local firstBenchPayoff =]==], [==[	if not current then return end
	if player:GetAttribute("FirstMinute") == true then return end -- (26 Dec: the record's big lift held the race for 3.6 s, unseen: LIFT! was dead)
	local data = ClientData.Get()
	local firstBenchPayoff =]==] },
}
