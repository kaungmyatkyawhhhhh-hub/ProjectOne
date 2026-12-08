-- NpcSantaHats (8 Dec 2026, owner: "we can put the santa hat on every npc in game for christmas").
-- One server script puts the Santa hat (ReplicatedStorage.XmasItems.SantaHat, one mesh reused) on every NPC while the Christmas
-- event is on (Advent.Active(): launched, kill switch "Xmas_Enabled", before Advent.EndsAt). It hats:
--   * every NPC model in Workspace (now and any spawned later),
--   * the templates the clients clone (ReplicatedStorage.TrainerModels, StoryBullies, CoachPortrait), so followers,
--     portraits, the roll cinematic and the intro bullies wear it too.
-- Left out: players, statues / marble / Hall of Fame / showcase figures, copies of real players (UserId attribute), the
-- North Star stand mannequin, and anyone who already wears headgear (a Hat-type accessory: Christmas hat, helmet, hood, halo).
-- Fit: scaled by the head (the hat is built for a 1.2-stud head), welded at the head's HatAttachment, and lifted over big hair
-- so it sits on the hair, not in it. The lift is baked into the hat's own HatAttachment, so services that re-weld accessories by
-- attachment name (TrainerService) keep it. When the event ends (or the kill switch flips), every NPC hat is removed.
-- Vault copy: GYM ARC/Art/SantaHat/NpcSantaHats.server.lua
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Advent = require(ReplicatedStorage.Shared.Config.Advent)
local TEMPLATE = ReplicatedStorage:WaitForChild("XmasItems"):WaitForChild("SantaHat")
local NAME = "XmasNpcHat"
local BASE_HEAD = 1.2 -- the head height the hat template fits
local HAIR_CLEAR = 0.15 -- hair may poke this far above the head top before the hat lifts (studs, at a 1.2 head)
local HAIR_LIFT = 0.5 -- share of the extra hair height the hat rises by (the cuff squashes the rest; hair boxes overshoot)
local MAX_LIFT = 0.45 -- at a 1.2 head

local SKIP_WORDS = { "statue", "halloffame", "hallstatue", "showcase", "thumbnail", "gfx", "mannequin", "northstar", "posetest" }
local TEMPLATE_HOMES = { "TrainerModels", "StoryBullies" }
-- a plain cap built from parts (Mo at the Pump Shop) is swapped for the Santa hat while it is on (founder, 8 Dec: the hat floated
-- over his cap band). Any other part-built headgear on top of the head (Flint's hard hat, crowns) means no Santa hat.
local SWAP_PARTS = { Cap = true, CapPeak = true }

local hatted = {} -- [model] = connections

local function lowerName(inst) return string.lower((string.gsub(inst.Name, "[%s_]", ""))) end

local function skipped(model: Model): boolean
	if Players:GetPlayerFromCharacter(model) then return true end
	if model:GetAttribute("UserId") ~= nil or model:GetAttribute("MuscleMarble") ~= nil then return true end
	local node = model
	while node and node ~= game do
		local n = lowerName(node)
		for _, w in SKIP_WORDS do if string.find(n, w, 1, true) then return true end end
		node = node.Parent
	end
	for _, a in model:GetChildren() do
		if a:IsA("Accessory") and a.Name ~= NAME then
			-- already wears headgear (helmet, hood, halo, laurel, crown, a Christmas hat): a Santa hat would clip through it
			if a.AccessoryType == Enum.AccessoryType.Hat then return true end
			local n = string.lower(a.Name)
			if string.find(n, "santa") or string.find(n, "xmas") or string.find(n, "christmas") or string.find(n, "elf") then return true end
		end
	end
	-- part-built headgear: a visible part (not an accessory, not a swappable cap) poking above the head top over the head
	local head = model:FindFirstChild("Head")
	if head and head:IsA("BasePart") then
		local top = head.Size.Y / 2
		for _, p in model:GetDescendants() do
			if not p:IsA("BasePart") or p == head or p.Name == "ClassicHead" or SWAP_PARTS[p.Name] then continue end
			if p.Transparency >= 1 or math.max(p.Size.X, p.Size.Y, p.Size.Z) < 0.25 or p:FindFirstAncestorWhichIsA("Accessory") then continue end
			local pn = string.lower(p.Name) -- part-built hair (BlazeCoach's ponytail) is hair, not headgear
			if string.find(pn, "hair") or string.find(pn, "ponytail") or string.find(pn, "bun") then continue end
			local rel = head.CFrame:ToObjectSpace(p.CFrame)
			if rel.Position.Y < -0.2 or Vector3.new(rel.Position.X, 0, rel.Position.Z).Magnitude > head.Size.X then continue end
			local half = p.Size / 2
			for _, x in { -1, 1 } do for _, y in { -1, 1 } do for _, z in { -1, 1 } do
				if (rel * Vector3.new(half.X * x, half.Y * y, half.Z * z)).Y > top + 0.1 then return true end
			end end end
		end
	end
	return false
end

-- hide / bring back a plain part-built cap
local function swapCap(model: Model, hide: boolean)
	for _, p in model:GetChildren() do
		if p:IsA("BasePart") and SWAP_PARTS[p.Name] then
			if hide and p:GetAttribute("XmasHatHid") == nil then
				p:SetAttribute("XmasHatHid", p.Transparency)
				p.Transparency = 1
			elseif not hide and p:GetAttribute("XmasHatHid") ~= nil then
				p.Transparency = p:GetAttribute("XmasHatHid")
				p:SetAttribute("XmasHatHid", nil)
			end
		end
	end
end

-- scale the skinned hat by s (a Vector3): mesh, bones (their handle-space positions, rotations kept) and the HatAttachment
local function scaleHat(hat: Accessory, s: Vector3)
	local h = hat:FindFirstChild("Handle") :: MeshPart
	local list, new = {}, {}
	local function walk(b: Bone, parent: CFrame)
		local cf = parent * b.CFrame
		table.insert(list, { b = b, cf = cf })
		for _, c in b:GetChildren() do if c:IsA("Bone") then walk(c, cf) end end
	end
	local root = h:FindFirstChild("Root")
	if root then walk(root, CFrame.identity) end
	for _, e in list do new[e.b] = CFrame.new(e.cf.Position * s) * e.cf.Rotation end
	for _, e in list do e.b.CFrame = (new[e.b.Parent] or CFrame.identity):Inverse() * new[e.b] end
	local att = h:FindFirstChild("HatAttachment") :: Attachment
	att.Position *= s
	h.Size *= s
end

-- how far the hair pokes above the head top, in head space (0 when bald)
local function hairAbove(model: Model, head: BasePart): number
	local top = head.Size.Y / 2
	local most = 0
	for _, a in model:GetChildren() do
		if not a:IsA("Accessory") or a.Name == NAME then continue end
		local isHair = a.AccessoryType == Enum.AccessoryType.Hair or string.find(string.lower(a.Name), "hair") ~= nil
		local handle = a:FindFirstChild("Handle")
		if not (isHair and handle and handle:IsA("BasePart")) or handle.Transparency >= 1 then continue end
		local rel = head.CFrame:ToObjectSpace(handle.CFrame)
		local half = handle.Size / 2
		for _, x in { -1, 1 } do for _, y in { -1, 1 } do for _, z in { -1, 1 } do
			local p = rel * Vector3.new(half.X * x, half.Y * y, half.Z * z)
			most = math.max(most, p.Y - top)
		end end end
	end
	return most
end

local function headAttachment(head: BasePart): Attachment
	local a = head:FindFirstChild("HatAttachment")
	if a and a:IsA("Attachment") then return a end
	a = Instance.new("Attachment")
	a.Name = "HatAttachment"
	a.Position = Vector3.new(0, head.Size.Y / 2, 0)
	a.Parent = head
	return a
end

local function removeHat(model: Model)
	local conns = hatted[model]
	hatted[model] = nil
	if conns then for _, c in conns do c:Disconnect() end end
	local hat = model:FindFirstChild(NAME)
	if hat then hat:Destroy() end
	swapCap(model, false)
end

local function fit(model: Model)
	if not Advent.Active() or skipped(model) then return end
	local hum = model:FindFirstChildOfClass("Humanoid")
	local head = model:FindFirstChild("Head")
	if not (hum and head and head:IsA("BasePart")) then return end
	local old = model:FindFirstChild(NAME)
	-- (8 Dec, fps pass 4) mark our own swap: its ChildRemoved must not queue another fit (that looped every 0.5 s on every
	-- hatted template and NPC, ~176 new instances a second replicated to every client)
	if old then old:SetAttribute("Refitting", true) old:Destroy() end

	local k = head.Size.Y / BASE_HEAD
	local hat = TEMPLATE:Clone()
	hat.Name = NAME
	scaleHat(hat, Vector3.one * k)
	local handle = hat:FindFirstChild("Handle") :: MeshPart
	handle.CanCollide, handle.CanQuery, handle.CanTouch, handle.Massless = false, false, false, true
	handle.Anchored = false
	for _, j in handle:GetChildren() do if j:IsA("JointInstance") or j:IsA("WeldConstraint") or j:IsA("RigidConstraint") then j:Destroy() end end
	-- sit on big hair, not in it (the lift lives in the hat's own attachment, so a re-weld by attachment keeps it)
	local extra = hairAbove(model, head) - HAIR_CLEAR * k
	local lift = math.clamp(extra * HAIR_LIFT, 0, MAX_LIFT * k)
	local att = handle:FindFirstChild("HatAttachment") :: Attachment
	att.Position -= Vector3.new(0, lift, 0)
	hat:SetAttribute("Lift", math.floor(lift * 100 + 0.5) / 100)

	local target = headAttachment(head)
	handle.CFrame = head.CFrame * target.CFrame * att.CFrame:Inverse()
	local weld = Instance.new("Weld")
	weld.Name = "AccessoryWeld"
	weld.Part0, weld.Part1 = head, handle
	weld.C0, weld.C1 = target.CFrame, att.CFrame
	weld.Parent = handle
	hat.Parent = model
	swapCap(model, true)

	-- a re-dress (ApplyDescription, a hair swap) can drop the hat or change the hair: fit again
	if not hatted[model] then
		local pending = false
		local function again()
			if pending then return end
			pending = true
			task.delay(0.5, function()
				pending = false
				if model.Parent and hatted[model] then fit(model) end
			end)
		end
		hatted[model] = {
			model.ChildRemoved:Connect(function(c) if c.Name == NAME and not c:GetAttribute("Refitting") then again() end end),
			model.ChildAdded:Connect(function(c) if c:IsA("Accessory") and c.Name ~= NAME then again() end end),
			model.AncestryChanged:Connect(function() if not model.Parent then removeHat(model) end end),
		}
	end
end

local function consider(model: Instance?)
	if model and model:IsA("Model") and not hatted[model] and model:FindFirstChildOfClass("Humanoid") then
		-- let the spawning service finish dressing it first
		task.delay(1, function() if model.Parent then fit(model) end end)
	end
end

local function templates(): { Model }
	local out = {}
	for _, home in TEMPLATE_HOMES do
		local f = ReplicatedStorage:FindFirstChild(home)
		if f then for _, m in f:GetChildren() do if m:IsA("Model") then table.insert(out, m) end end end
	end
	local coach = ReplicatedStorage:FindFirstChild("CoachPortrait")
	if coach and coach:IsA("Model") then table.insert(out, coach) end
	return out
end

local on = false
local addedConn
local templateConns = {}
-- TrainerService rebuilds ReplicatedStorage.TrainerModels after start: hat each template as it arrives
local function watchTemplates()
	local function watchFolder(f)
		if not (f and f:IsA("Folder") and table.find(TEMPLATE_HOMES, f.Name)) then return end
		for _, m in f:GetChildren() do if m:IsA("Model") and not m:FindFirstChild(NAME) then fit(m) end end
		table.insert(templateConns, f.ChildAdded:Connect(function(m) if on and m:IsA("Model") then task.delay(1, function() if on and m.Parent then fit(m) end end) end end))
	end
	for _, home in TEMPLATE_HOMES do watchFolder(ReplicatedStorage:FindFirstChild(home)) end
	table.insert(templateConns, ReplicatedStorage.ChildAdded:Connect(function(c) if on then watchFolder(c) end end))
end
local function setOn(want: boolean)
	if want == on then return end
	on = want
	if want then
		for _, m in templates() do fit(m) end
		watchTemplates()
		for _, d in workspace:GetDescendants() do if d:IsA("Humanoid") then consider(d.Parent) end end
		addedConn = workspace.DescendantAdded:Connect(function(d) if d:IsA("Humanoid") then consider(d.Parent) end end)
	else
		if addedConn then addedConn:Disconnect() addedConn = nil end
		for _, c in templateConns do c:Disconnect() end
		table.clear(templateConns)
		for model in hatted do removeHat(model) end
		for _, m in templates() do local h = m:FindFirstChild(NAME) if h then h:Destroy() end swapCap(m, false) end
		for _, d in workspace:GetDescendants() do
			if d.Name == NAME and d:IsA("Accessory") then local m = d.Parent d:Destroy() if m and m:IsA("Model") then swapCap(m, false) end end
		end
	end
end

-- check now, then once a minute (the event's end date and the kill switch take the hats off by themselves)
task.spawn(function()
	while true do
		local ok, active = pcall(Advent.Active)
		setOn(ok and active == true)
		task.wait(60)
	end
end)
