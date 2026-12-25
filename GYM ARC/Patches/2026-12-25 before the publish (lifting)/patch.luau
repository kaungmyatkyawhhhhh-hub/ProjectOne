-- Lifting's three fixes before the publish (25 Dec 2026). Run in Edit. MODE = "dry" (nothing written), "apply" or "undo".
-- Switches: ReplicatedStorage PRHeaviest, ReplicatedStorage NpcClearView, Workspace.Gym.NorthStarStandV6 SteelBoards (true = on; off = the old behaviour).
local MODE = MODE or "dry"
local P = {
{ "PR", "PlateRack", [==[	cap = math.max(cap, s.machine.tiers[1].weight)
	local side, total = PlateLook.Best(s.machine.tiers[1].weight, cap, s.owned, s.barK)
	counts, loadOrder = {}, {}]==], [==[	cap = math.max(cap, s.machine.tiers[1].weight)
	-- (25 Dec) the PR attempt is the heaviest of all: one plate step over what HEAVY loads (switch: ReplicatedStorage PRHeaviest).
	-- A rep is paid by its level, so it earns and costs the same; IntensityClient puts the working weight back after it
	if workMax and game:GetService("ReplicatedStorage"):GetAttribute("PRHeaviest") == true then
		local bar = s.machine.tiers[1].weight
		local fresh = require(Shared.Config.Stamina).FreshLimit(s.machine, s.work, ClientData.Get().growthSpurts)
		local most = math.min(fresh * 0.97, work * require(Shared.Config.Gains).Zones.Max) -- (0.97: under the near-max single, which asks for a rest)
		local _, heavy = PlateLook.Best(bar, math.min(math.max(work * require(Shared.Config.Intensity).HeavyLoad, work + 1), fresh), s.owned, s.barK)
		cap = math.max(cap, heavy) -- (a full bar holds no more: then it ties HEAVY, never lighter)
		for try = heavy + 10, most, 10 do
			local _, got = PlateLook.Best(bar, try, s.owned, s.barK)
			if got > heavy then cap = got break end
		end
	end
	local side, total = PlateLook.Best(s.machine.tiers[1].weight, cap, s.owned, s.barK)
	counts, loadOrder = {}, {}]==] },
{ "PR", "PlateRack", [==[work = tiers[s.work].weight, over = loaded > oneRM + 1e-6 }]==], [==[work = tiers[s.work].weight,
		over = loaded > (if game:GetService("ReplicatedStorage"):GetAttribute("PRHeaviest") == true then math.max(oneRM, tiers[s.work].weight * require(Shared.Config.Gains).Zones.Max) else oneRM) + 1e-6 }]==] },
{ "PR", "PRAttempt", [==[		if tierIndex <= ((progress and progress.best) or 1) or tierIndex > Machines.UsableTier(machine, progress, level, PlateTiers.Access(data)) then]==],
[==[		local most = Machines.UsableTier(machine, progress, level, PlateTiers.Access(data))
		local heaviest = ReplicatedStorage:GetAttribute("PRHeaviest") == true -- (25 Dec) the attempt is over the working max (PlateRack picks it; what is too heavy to lift is still refused by beginRep)
		if math.min(tierIndex, most) <= ((progress and progress.best) or 1) or (not heaviest and tierIndex > most) then]==] },
{ "PR", "PRAttempt", [==[		k = attemptTier(cur, tierIndex) -- (a plate tier's first attempt is still saved)]==], [==[		k = attemptTier(cur, math.min(tierIndex, most)) -- (a plate tier's first attempt is still saved)]==] },
{ "PR", "PRAttempt", [==[	if run.forced then
		pcall(function() require(Shared.UI.ActiveRep).Stop() end)]==], [==[	if run.forced then
		PRAttempt.Won = ok -- (25 Dec: IntensityClient)
		pcall(function() require(Shared.UI.ActiveRep).Stop() end)]==] },
{ "PR", "IntensityClient", [==[local list = {}
for _, id in ipairs(Intensity.Order) do]==], [==[-- (25 Dec) the attempt is over (lifted or missed): its extra plates come off again, so the next reps are WORKING reps as before
player:GetAttributeChangedSignal("PRAttemptArmed"):Connect(function()
	if not player:GetAttribute("PRAttemptArmed") then PRAttempt.Arm(false) end -- (never left armed for the next machine)
	local cur = PlateRack.Machine()
	if ReplicatedStorage:GetAttribute("PRHeaviest") ~= true or player:GetAttribute("PRAttemptArmed") or not chosenPR or not cur then return end
	chosenPR = false
	task.delay(if PRAttempt.Won then 4.4 else 1.4, function()
		local now = PlateRack.Machine()
		if not now or now.id ~= cur.id or lastPick[cur.id] ~= "PR" or player:GetAttribute("PRAttemptArmed") then return end
		if PlateRack.ApplyTarget(1) then lastPick[cur.id] = "Working" end
	end)
end)

local list = {}
for _, id in ipairs(Intensity.Order) do]==] },
{ "PR", "MachineService", [==[	if session.prAttempt then session.prAttempt = nil player:SetAttribute("PRAttemptArmed", nil) end]==], [==[	session.wasPR = session.prAttempt == true -- (25 Dec: the record's words)
	if session.prAttempt then session.prAttempt = nil player:SetAttribute("PRAttemptArmed", nil) end]==] },
{ "PR", "MachineService", [==[		pr = Machines.WeightText(machine.tiers[prIndex])
]==], [==[		pr = Machines.WeightText(machine.tiers[prIndex])
		-- (25 Dec) a chosen PR ATTEMPT says what was really on the bar; the saved best stays the working max (4 Dec rule), so ranks and unlocks don't jump
		if session.wasPR and game:GetService("ReplicatedStorage"):GetAttribute("PRHeaviest") == true and liftedWeight > machine.tiers[prIndex].weight then pr = math.floor(liftedWeight + 0.5) .. " lb" end
]==] },
{ "NPC", "NpcLookClient", [==[
local function fadeNearCamera()
	local camera = Workspace.CurrentCamera
	if not npcFolder or not camera then return end
	local eye = camera.CFrame.Position
]==], [==[
-- (25 Dec) nobody stands between the camera and you while you lift: on YOUR screen he fades out in 0.2 s until he has passed (he
-- keeps walking, everybody else sees him). Switch: ReplicatedStorage NpcClearView
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local away = {} -- [model] = 0 .. 1, how far gone he is
local wide = {} -- [model] = half his width
local function inTheWay(npc, root: BasePart, me: BasePart, eye: Vector3): boolean
	if CollectionService:HasTag(npc, "ArmWrestleRookie") or CollectionService:HasTag(npc, "StoryShot") then return false end -- (you're with him)
	local line = me.Position - eye
	local flat = Vector3.new(line.X, 0, line.Z)
	local far = flat.Magnitude
	if far < 1 then return false end
	local to = root.Position - eye
	local along = (to.X * flat.X + to.Z * flat.Z) / far
	if along < -1.5 or along > far - 1 then return false end
	local share = math.clamp(along / far, 0, 1)
	wide[npc] = wide[npc] or math.clamp(npc:GetExtentsSize().X / 2, 1.2, 3)
	-- (the view opens from the camera to you and your bar: 3 studs each way at your body; a little wider before he comes back)
	local side = math.abs(to.X * flat.Z - to.Z * flat.X) / far
	if side > wide[npc] + 3 * share + (if away[npc] then 0.8 else 0.2) then return false end
	return eye.Y + line.Y * share - 3 * share < root.Position.Y + wide[npc] + 2.5 -- (a high camera looks over his head)
end

-- his name tag and effects go and come back with him
local tags = {} -- [model] = the ones that were on
local EXTRAS = { BillboardGui = true, Highlight = true, ParticleEmitter = true, Beam = true, Trail = true }
local function hideExtras(npc, hide: boolean)
	local list = tags[npc]
	if hide then
		if not list then
			list = {}
			for _, d in ipairs(npc:GetDescendants()) do if EXTRAS[d.ClassName] and d.Enabled then table.insert(list, d) end end
			tags[npc] = list
		end
		for _, d in ipairs(list) do if d.Enabled then d.Enabled = false end end
	elseif list then
		tags[npc] = nil
		for _, d in ipairs(list) do if d.Parent then d.Enabled = true end end
	end
end

local function fadeNearCamera(dt: number)
	local camera = Workspace.CurrentCamera
	if not npcFolder or not camera then return end
	local eye = camera.CFrame.Position
	local body = player.Character
	local lifter = if ReplicatedStorage:GetAttribute("NpcClearView") == true and player:GetAttribute("OnMachine") == true
		and camera.CameraType ~= Enum.CameraType.Scriptable and body then body:FindFirstChild("HumanoidRootPart") else nil
]==] },
{ "NPC", "NpcLookClient", [==[
			setFade(npc, math.floor(amount * 10 + 0.5) / 10)]==], [==[
			if lifter or away[npc] then
				local way = lifter ~= nil and inTheWay(npc, root, lifter, eye)
				local a = math.clamp((away[npc] or 0) + (if way then dt else -dt) / 0.2, 0, 1)
				away[npc] = if a > 0 then a else nil
				amount = math.max(amount, a)
				hideExtras(npc, a > 0.5)
			end
			setFade(npc, math.floor(amount * 10 + 0.5) / 10)]==] },
{ "NPC", "NpcLookClient", [==[
		if not model.Parent then faded[model] = nil fadedAt[model] = nil end
	end]==], [==[
		if not model.Parent then faded[model] = nil fadedAt[model] = nil end
	end
	for model in pairs(wide) do if not model.Parent then wide[model] = nil away[model] = nil tags[model] = nil end end]==] },
{ "NPC", "NpcLookClient", [==[
	fadeNearCamera()
]==], [==[
	fadeNearCamera(dt)
]==] },
{ "BOARDS", "StandV6Client", [==[	if glow then glow.Color = if bOn then GLOW_ON else GLOW_OFF end
end]==], [==[	if glow then glow.Color = if bOn then GLOW_ON else GLOW_OFF end
	-- (25 Dec) the boards in the look of the North Star page (switch: the attribute SteelBoards on this stand)
	local ok, err = pcall(function() require(ReplicatedStorage.Shared.UI.StandBoards).Paint(V6, bk, KEY) end)
	if not ok then warn("[StandBoards]", err) end
end]==] },
{ "BOARDS", "StandV6Client", [==[V6:GetAttributeChangedSignal("PackMode"):Connect(function()]==], [==[V6:GetAttributeChangedSignal("SteelBoards"):Connect(paint)
V6:GetAttributeChangedSignal("PackMode"):Connect(function()]==] },
}
local out, new = {}, {}
local roots = { game.StarterPlayer, game.ReplicatedStorage, game.ServerScriptService }
for i, p in P do
	local old, put = (p[3]:gsub(" $", "")), (p[4]:gsub(" $", ""))
	if MODE == "undo" then old, put = put, old end
	local hits = 0
	for _, r in roots do for _, x in r:GetDescendants() do
		if x:IsA("LuaSourceContainer") and (x.Name == p[2] or (p[2] == "PlateRack" and x.Name == "Round2")) then
			local src = new[x] or x.Source
			local a, b = src:find(old, 1, true)
			if a then
				if src:find(old, b + 1, true) then error("twice: " .. i) end
				new[x] = src:sub(1, a - 1) .. put .. src:sub(b + 1)
				hits += 1
				out[#out + 1] = i .. " " .. p[1] .. " " .. x:GetFullName()
			end
		end
	end end
	if hits == 0 then out[#out + 1] = i .. " MISSING " .. p[2] end
end
for x, src in new do
	local f, err = loadstring(src)
	out[#out + 1] = x.Name .. (if f then " compiles " else " BROKEN " .. tostring(err)) .. " " .. #x.Source .. " -> " .. #src
	if not f then MODE = "dry" end
end
if MODE ~= "dry" and not table.concat(out):find("MISSING") then
	local S = game:GetService("ScriptEditorService")
	for x, src in new do S:UpdateSourceAsync(x, function() return src end) end
	out[#out + 1] = "WRITTEN " .. MODE
end
return table.concat(out, "\n")
