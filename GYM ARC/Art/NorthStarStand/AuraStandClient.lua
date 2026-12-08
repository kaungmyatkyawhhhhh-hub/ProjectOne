-- AuraStandClient (StarterPlayerScripts, 7 Dec 2026, store-design; v2 north-star): the aura display stands in the world.
-- A model tagged "AuraStand" with the attribute EquippedAura = <AuraVFX preset> wears that aura (AuraVFX, or the North Star's
-- whole Blender-mesh aura NorthStarFX), full power, off past 140 studs. Its sign shows the LIVE stock from LimitedService's
-- ReplicatedStorage attributes ("N / 500 LEFT", SOLD OUT, ENDED; never a fake number), the aura's name, its perks as
-- Kit.Tag chips (the Store's chip) and a live "ENDS IN 30D 12H" countdown. Its ProximityPrompt opens the Store on that item
-- (UIBus.OpenShop("Auras", "Aura_<id>")). Vault: GYM ARC/Art/NorthStarStand.
-- v2 (7 Dec, north-star, owner): perk chips + countdown on the board; drop() no longer destroys the NorthStarFX handle twice.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local AuraVFX = require(Shared.VFX.AuraVFX)
local NorthStarFX = require(Shared.VFX.NorthStarFX)
local Limiteds = require(Shared.Config.Limiteds)
local Auras = require(Shared.Config.Auras)
local UIBus = require(Shared.UI.UIBus)
local Kit = require(Shared.UI.Kit)
local MuscleRig = require(Shared.MuscleRig)
local player = game:GetService("Players").LocalPlayer

local FAR = 140
local stands = {} -- [model] = { handle, extra, lod, you, base }
-- chip colours by perk word (Christmas set: gold, gold, evergreen, red)
local CHIP_COLORS = { { "EXP", Color3.fromHex("#FFC83D") }, { "COIN", Color3.fromHex("#FFC83D") }, { "STAR", Color3.fromHex("#1E9E4A") },
	{ "LIFT", Color3.fromHex("#C8102E") } }
local function chipColor(word: string): Color3
	local up = string.upper(word)
	for _, p in ipairs(CHIP_COLORS) do if string.find(up, p[1], 1, true) then return p[2] end end
	return Color3.fromHex("#FFC83D")
end

local function now(): number
	return workspace:GetServerTimeNow()
end

local function endsIn(t: number): string
	local left = math.max(0, math.floor(t - now()))
	local d, h, m = left // 86400, (left % 86400) // 3600, (left % 3600) // 60
	if d > 0 then return string.format("ENDS IN %dD %dH", d, h) end
	if h > 0 then return string.format("ENDS IN %dH %dM", h, m) end
	return string.format("ENDS IN %dM", math.max(m, 1))
end

local function buildChips(gui: Instance, aura)
	local row = gui:FindFirstChild("Chips", true)
	if not (row and aura and aura.bonus) or row:GetAttribute("Built") == aura.id then return end
	for _, c in ipairs(row:GetChildren()) do if not c:IsA("UIListLayout") then c:Destroy() end end
	-- (7 Dec v3, founder: chips 2x) the row may hold several wrapped lines of chips: attribute Rows on the Chips frame
	local rows = row:GetAttribute("Rows") or 1
	local h = math.floor(((row.AbsoluteSize.Y > 0 and row.AbsoluteSize.Y or 30) - 6 * (rows - 1)) / rows)
	for i, raw in ipairs(string.split(aura.bonus, ",")) do
		local word = string.upper((string.gsub(raw, "^%s+", "")))
		local ok, tag = pcall(Kit.Tag, word, chipColor(word), { Name = "Chip" .. i, LayoutOrder = i, Size = UDim2.fromOffset(0, h), Parent = row },
			{ minWord = math.floor(h * 0.6) })
		if ok and tag then tag:SetAttribute("Glass", false) else warn("[AuraStand] chip: " .. tostring(tag)) end
	end
	row:SetAttribute("Built", aura.id)
end

-- (v10 face) (7 Dec, founder: the Blade Ball labels build, approved paintover Research/shop_buttons_2026-12-07/paintover_board_v1)
-- the board's words, top to bottom: LIMITED AURA on the red slanted tag, NORTH STAR, CUSTOM LIFT VFX (the reason to buy),
-- +100% EXP · 2X COINS in gold, the real "100 / 100 LEFT", a thin gold stock bar, ENDS IN in gold. Outlined words, no chip
-- plates. Content only: the stand, its frame and the board's shape are north-star's.
local UIFontsB = require(Shared.UI.UIFonts)
local function boardLine(frame, name, text, y, h, color, ink)
	local t = frame:FindFirstChild(name)
	if not t then
		t = Instance.new("TextLabel")
		t.Name, t.BackgroundTransparency, t.TextScaled, t.AnchorPoint = name, 1, true, Vector2.new(0.5, 0.5)
		t.FontFace = UIFontsB.Display
		t.ZIndex = 5
		local s = Instance.new("UIStroke")
		s.Name, s.LineJoinMode = "TextStroke", Enum.LineJoinMode.Round
		s.Parent = t
		t.Parent = frame
	end
	t.Text, t.TextColor3 = text, color
	t.Position, t.Size = UDim2.fromScale(0.5, y), UDim2.fromScale(0.9, h)
	t.TextStroke.Color = ink or Color3.fromHex("#101019")
	t.TextStroke.Thickness = math.max(3, 600 * h * 0.07)
	t:SetAttribute("KeepColor", true)
	t:SetAttribute("AllowSmall", true)
	return t
end
local function face10(gui, item, state, left, stock)
	local frame = gui:FindFirstChild("Frame")
	if not frame then return end
	local gold, white = Color3.fromHex("#FFD43B"), Color3.new(1, 1, 1)
	local kicker = frame:FindFirstChild("Kicker")
	if kicker then
		kicker.Visible = false
		local tag = frame:FindFirstChild("LimitedTag10")
		if not tag and Kit.SlantTag then
			tag = Kit.SlantTag("LIMITED AURA", "Red", { Name = "LimitedTag10", AnchorPoint = Vector2.new(0.5, 0), Position = kicker.Position,
				Size = UDim2.fromScale(0.46, 0.085), ZIndex = 5, Parent = frame })
		end
	end
	local chips = frame:FindFirstChild("Chips")
	if chips then chips.Visible = false end
	local perks = frame:FindFirstChild("Perks")
	if perks then perks.Visible = false end
	local title = frame:FindFirstChild("Title")
	if title then
		title.Position, title.Size = UDim2.fromScale(0.5, 0.115), UDim2.fromScale(0.9, 0.17)
		if Kit.FancyTitle and string.upper(title.Text) == "NORTH STAR" then Kit.FancyTitle(title, { style = "peppermint", glow = false }) end -- (v12c: sliding, no ring)
	end
	boardLine(frame, "Lift10", "CUSTOM LIFT VFX", 0.355, 0.085, white)
	if Kit.ConveyorText then Kit.ConveyorText(frame.Lift10) end -- (v12: the rainbow conveyor)
	boardLine(frame, "Perks10", "+100% EXP · 2X COINS", 0.47, 0.1, gold, Color3.fromHex("#201507"))
	local count = if state == "on" and left and stock then (left .. " / " .. stock .. " LEFT")
		elseif state == "soldout" then "SOLD OUT" elseif state == "ended" then "ENDED" else (item.stock .. " / " .. item.stock .. " LEFT")
	boardLine(frame, "Count10", count, 0.6, 0.075, white)
	local track = frame:FindFirstChild("Track")
	if track then
		track.Position, track.Size = UDim2.fromScale(0.5, 0.685), UDim2.fromScale(0.8, 0.04)
		track.BackgroundColor3 = Color3.fromHex("#303747")
		local fill = track:FindFirstChild("Fill")
		if fill then fill.BackgroundColor3 = gold end
		local c = track:FindFirstChild("Count")
		if c then c.Visible = false end
	end
	local date = frame:FindFirstChild("Date")
	if date then
		date.Position, date.Size = UDim2.fromScale(0.5, 0.83), UDim2.fromScale(0.9, 0.12)
		date.TextColor3 = gold
		date:SetAttribute("KeepColor", true)
	end
end
-- (v10 face end)
local function paintSign(model: Model)
	local key = model:GetAttribute("LimitedKey")
	local item = key and Limiteds.ByKey[key]
	local gui = model:FindFirstChild("SignGui", true)
	if not (item and gui) then return end
	local state = ReplicatedStorage:GetAttribute("Limited_" .. key .. "_State")
	local left = tonumber(ReplicatedStorage:GetAttribute("Limited_" .. key .. "_Left"))
	local stock = tonumber(ReplicatedStorage:GetAttribute("Limited_" .. key .. "_Stock")) or item.stock
	local aura = Auras.ById[model:GetAttribute("AuraId") or ""]
	local title, perks, date = gui:FindFirstChild("Title", true), gui:FindFirstChild("Perks", true), gui:FindFirstChild("Date", true)
	if title and aura then title.Text = string.upper(aura.name) end
	if perks and aura then perks.Text = string.upper(aura.bonus or "") end
	buildChips(gui, aura)
	if date then
		date.Text = if state == "ended" or (item.endsAt and now() >= item.endsAt) then "NO LONGER FOR SALE"
			elseif state == "soldout" then ("ALL " .. tostring(stock) .. " CLAIMED") else endsIn(item.endsAt)
	end
	local count = gui:FindFirstChild("Count", true)
	local fill = gui:FindFirstChild("Fill", true)
	if count then
		count.Text = if state == "on" and left and stock then (left .. " / " .. stock .. " LEFT")
			elseif state == "soldout" then "SOLD OUT" elseif state == "ended" then "ENDED" else ""
	end
	if fill then
		local frac = if state == "on" and left and stock and stock > 0 then math.clamp(left / stock, 0, 1) else 0
		fill.Visible = frac > 0
		fill.Size = UDim2.fromScale(math.max(frac, 0.04), 1)
	end
	face10(gui, item, state, left, stock)
end

local youRigs = setmetatable({}, { __mode = "k" }) -- [YouMannequin] = its static MuscleRig (see youCopy)
local function drop(model)
	local s = stands[model]
	if not s then return end
	if s.handle then pcall(s.handle.Destroy, s.handle) end
	if s.extra and s.extra ~= s.handle then pcall(s.extra.Destroy, s.extra) end
	local rig = s.you and youRigs[s.you]
	if rig then youRigs[s.you] = nil pcall(rig.Destroy, rig) end
	if s.you then s.you:Destroy() end
	if s.base and model.Parent then s.base.Parent = model end
	stands[model] = nil
end

-- "you, wearing it": the stand shows a copy of YOUR avatar (your screen only), like a try-on mirror; the dressed
-- mannequin in the place is the fallback. The copy is stripped of scripts, sounds, name tags and any effect you wear.
local STRIP = { "Script", "LocalScript", "ModuleScript", "Sound", "ParticleEmitter", "Beam", "Trail", "Light", "BillboardGui", "SurfaceGui",
	"Highlight", "Fire", "Smoke", "Sparkles", "Tool", "ForceField", "Animator", "ProximityPrompt" }
-- (8 Dec, founder: "the mannequin must clearly WEAR it") the copy is taken mid-pose (menu look, emote, fall), so first
-- rebuild every limb from its joint at rest: Part1 = Part0 * C0 * C1^-1 (Motor6D) or Att0 * Att1^-1 (AnimationConstraint).
local function restPose(copy: Model)
	local root = copy:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local links = {}
	for _, j in ipairs(copy:GetDescendants()) do
		if j:IsA("Motor6D") and j.Part0 and j.Part1 then
			links[j.Part0] = links[j.Part0] or {}
			table.insert(links[j.Part0], function() j.Part1.CFrame = j.Part0.CFrame * j.C0 * j.C1:Inverse() return j.Part1 end)
		elseif j:IsA("AnimationConstraint") and j.Attachment0 and j.Attachment1 then
			local p0, p1 = j.Attachment0.Parent, j.Attachment1.Parent
			if p0 and p1 and p0:IsA("BasePart") and p1:IsA("BasePart") then
				links[p0] = links[p0] or {}
				table.insert(links[p0], function() p1.CFrame = j.Attachment0.WorldCFrame * j.Attachment1.CFrame:Inverse() return p1 end)
			end
		end
	end
	local queue, seen = { root }, { [root] = true }
	while #queue > 0 do
		local p = table.remove(queue, 1)
		for _, go in ipairs(links[p] or {}) do
			local child = go()
			if child and not seen[child] then seen[child] = true table.insert(queue, child) end
		end
	end
	-- accessories ride on their handle welds
	for _, w in ipairs(copy:GetDescendants()) do
		if (w:IsA("Weld") or w:IsA("WeldConstraint") == false and w:IsA("JointInstance")) and w.Part0 and w.Part1 then
			if w.Part0.Parent and w.Part0.Parent:IsA("Accessory") then
				w.Part0.CFrame = w.Part1.CFrame * w.C1 * w.C0:Inverse()
			elseif w.Part1.Parent and w.Part1.Parent:IsA("Accessory") then
				w.Part1.CFrame = w.Part0.CFrame * w.C0 * w.C1:Inverse()
			end
		end
	end
end
local MIN_COPY_PARTS = 10 -- (8 Dec, founder) a copy taken before the avatar loaded came out as 5 bare parts
local function youCopy(model: Model): Model?
	-- wait for the avatar (clothes, accessories, body parts) before copying it, at most 8 s
	local waitUntil = os.clock() + 8
	while not player:HasAppearanceLoaded() and os.clock() < waitUntil do task.wait(0.2) end
	-- (8 Dec, owner: "shoulder width is wrong") and for the game's body pass (BodyService: widths, proportions, muscle):
	-- a copy taken before it kept the plain avatar torso (2.0 wide vs 2.96) under the wide muscle arms
	waitUntil = os.clock() + 8
	while not (player.Character and player.Character:GetAttribute("BodyVersion")) and os.clock() < waitUntil do task.wait(0.2) end
	task.wait(1)
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local base = model:FindFirstChild("Mannequin")
	if not (root and base) then return nil end
	local was = char.Archivable
	char.Archivable = true
	local ok, copy = pcall(char.Clone, char)
	char.Archivable = was
	if not ok or not copy then return nil end
	-- (8 Dec, owner: "shoulder width is wrong") the copied Humanoid's automatic scaling rebuilt every body part and joint
	-- (C0/C1) to the default R15 sizes when the copy was parented, undoing the game's widths: the torso came out 2.0 wide
	-- (yours 2.96) between the wide muscle arms. Off before it goes in the world: the copy keeps your real sizes and joints.
	local copyHum = copy:FindFirstChildOfClass("Humanoid")
	if copyHum then copyHum.AutomaticScalingEnabled = false end
	local parts = 0
	for _, d in ipairs(copy:GetDescendants()) do if d:IsA("BasePart") then parts += 1 end end
	if parts < MIN_COPY_PARTS then copy:Destroy() return nil end -- not loaded yet: keep the plain Mannequin, add() retries
	for _, d in ipairs(copy:GetDescendants()) do
		local kill = false
		for _, class in ipairs(STRIP) do if d:IsA(class) then kill = true break end end
		if not kill and (string.find(d.Name, "Aura") or string.find(d.Name, "VFX")) and not d:IsA("BasePart") then kill = true end
		if kill then d:Destroy() end
	end
	pcall(restPose, copy)
	for _, d in ipairs(copy:GetDescendants()) do
		if d:IsA("BasePart") then
			d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch = true, false, false, false
			if d.Name == "HumanoidRootPart" then d.Transparency = 1 end
		end
	end
	for name in pairs(copy:GetAttributes()) do copy:SetAttribute(name, nil) end
	-- (8 Dec, owner: "shoulder width is wrong") your own muscles are LIVE EditableMeshes (MuscleRig, priority 100), and a
	-- clone of one draws nothing: the copy showed the plain torso with the static forearm stages sticking out wide. Drop the
	-- cloned muscle meshes, show the plain body again and dress the copy with the stage meshes (BodyStages, as other players)
	-- from your MuscleG. Joints (C0/C1) are never touched.
	local old = copy:FindFirstChild("MuscleMeshes")
	if old then old:Destroy() end
	for _, d in ipairs(copy:GetChildren()) do
		if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" and d.Transparency >= 1 then d.Transparency = 0 end
		local sa = d:FindFirstChild("SkinStage")
		if sa then sa:Destroy() end
	end
	local hum = copy:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		hum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
		hum.PlatformStand = true
	end
	copy.Name = "YouMannequin"
	local face = base:GetPivot()
	local bcf, bsz = base:GetBoundingBox()
	local feet = bcf.Position.Y - bsz.Y / 2
	copy:PivotTo(CFrame.new(face.Position) * face.Rotation)
	local ccf, csz = copy:GetBoundingBox()
	copy:PivotTo(copy:GetPivot() + Vector3.new(face.X - copy:GetPivot().X, feet - (ccf.Position.Y - csz.Y / 2), face.Z - copy:GetPivot().Z))
	copy.Parent = model
	-- the muscle stages from your look (MuscleG on your Player), welded to the body like another player's (StandV6Client
	-- unanchors the copy to pose it: anchored static stages were left behind and fell away)
	local okRig, rig = pcall(function()
		local r = MuscleRig.new(copy, { static = false, style = MuscleRig.StyleFrom(player, copy), legCap = true })
		r:Snap(MuscleRig.Decode(player:GetAttribute("MuscleG")))
		return r
	end)
	if okRig and rig then youRigs[copy] = rig else warn("[AuraStand] muscle dress failed:", rig) end
	copy.Destroying:Once(function() local r = youRigs[copy] if r then youRigs[copy] = nil pcall(r.Destroy, r) end end)
	return copy
end

local function add(model)
	if not model:IsA("Model") or stands[model] then return end
	local entry = { lod = 0 }
	stands[model] = entry
	paintSign(model)
	local prompt = model:FindFirstChildWhichIsA("ProximityPrompt", true)
	if prompt and not prompt:GetAttribute("Hooked") then
		prompt:SetAttribute("Hooked", true)
		prompt.Triggered:Connect(function()
			local aura = model:GetAttribute("AuraId")
			UIBus.OpenShop:Fire("Auras", aura and ("Aura_" .. aura) or nil)
		end)
	end
	-- (8 Dec, north-star per-drop stand) StandV6Client swaps EquippedAura when another drop's window opens: rebuild then
	if not model:GetAttribute("AuraWatch") then
		model:SetAttribute("AuraWatch", true)
		model:GetAttributeChangedSignal("EquippedAura"):Connect(function()
			if stands[model] then drop(model) add(model) end
		end)
	end
	local preset = model:GetAttribute("EquippedAura")
	local body = model:FindFirstChild("Mannequin")
	local okYou, you = pcall(youCopy, model)
	if stands[model] ~= entry then -- dropped or rebuilt while youCopy waited for the avatar
		if okYou and you then you:Destroy() end
		return
	end
	if okYou and not you and body then -- (8 Dec) the copy came out empty: retry a few times, the plain Mannequin shows meanwhile
		local tries = (model:GetAttribute("YouCopyTries") or 0) + 1
		model:SetAttribute("YouCopyTries", tries)
		if tries <= 30 then
			task.delay(tries <= 5 and 2 or 10, function()
				if stands[model] == entry and not entry.you then drop(model) add(model) end
			end)
		end
	end
	if okYou and you and body then
		stands[model].you, stands[model].base = you, body
		model:SetAttribute("YouCopyTries", nil)
		body.Parent = nil
		body = you
		-- (8 Dec, v7 play) the game dresses and sizes your body AFTER the Roblox avatar loads (gym outfit, muscle, hat): the
		-- first copy can be the raw avatar. Re-copy when your look no longer matches it (every 4 s for 2 min; at most 3 times)
		local function look(m)
			if not m then return "" end
			-- (8 Dec, shoulders) the torso part's own size, not the bounding box (the copy's static stages differ from your
			-- live muscle meshes): catches the game's widths / proportions landing after the copy was taken
			local ut = m:FindFirstChild("UpperTorso")
			local s = if ut and ut:IsA("BasePart") then ut.Size else Vector3.zero
			local shirt = m:FindFirstChildOfClass("Shirt")
			local acc = 0
			for _, a in ipairs(m:GetChildren()) do if a:IsA("Accessory") then acc += 1 end end
			return string.format("%d|%d|%s|%d", math.floor(s.X * 4 + 0.5), math.floor(s.Y * 4 + 0.5), shirt and shirt.ShirtTemplate or "-", acc)
		end
		local copyLook = look(you)
		task.spawn(function()
			for _ = 1, 30 do
				task.wait(4)
				if stands[model] ~= entry then return end
				local c = player.Character
				local hum = c and c:FindFirstChildOfClass("Humanoid")
				if hum and not hum.Sit and hum.FloorMaterial ~= Enum.Material.Air and look(c) ~= copyLook then
					local n = (model:GetAttribute("YouRecopies") or 0) + 1
					if n > 3 then return end
					model:SetAttribute("YouRecopies", n)
					drop(model) add(model)
					return
				end
			end
		end)
	elseif not okYou then
		warn("[AuraStand] copy: " .. tostring(you))
	end
	if not (AuraVFX.Valid(preset) and body and body:FindFirstChild("HumanoidRootPart")) then
		warn("[AuraStand] no aura for " .. model.Name .. " (" .. tostring(preset) .. ")")
		return
	end
	-- (7 Dec, north-star v3) North Star = the whole Blender-mesh aura (NorthStarFX) alone; AuraVFX for every other look
	if string.find(string.lower(preset), "north") then
		local ok2, h2 = pcall(NorthStarFX.Build, body, { others = false, scale = model:GetAttribute("AuraScale") }) -- (v7) GL-size on the stand -- (8 Dec, founder) the showcase wears it as bright as an owner sees it
		if ok2 and h2 then
			h2:SetPower(1)
			stands[model].handle, stands[model].extra = h2, h2
			return
		end
		warn("[AuraStand] NorthStarFX: " .. tostring(h2))
	end
	local ok, handle = pcall(AuraVFX.Build, body, preset, { others = true })
	if not ok or not handle then warn("[AuraStand] " .. tostring(handle)) return end
	handle:SetPower(1)
	stands[model].handle = handle
end

for _, m in ipairs(CollectionService:GetTagged("AuraStand")) do task.spawn(add, m) end
CollectionService:GetInstanceAddedSignal("AuraStand"):Connect(function(m) task.defer(add, m) end)
CollectionService:GetInstanceRemovedSignal("AuraStand"):Connect(drop)
local function again()
	for model in pairs(stands) do
		drop(model)
		add(model)
	end
end
player.CharacterAdded:Connect(function()
	task.wait(4)
	again()
end)
task.delay(8, again)

for _, item in ipairs(Limiteds.List) do
	for _, suffix in ipairs({ "_State", "_Left", "_Stock" }) do
		ReplicatedStorage:GetAttributeChangedSignal("Limited_" .. item.key .. suffix):Connect(function()
			for model in pairs(stands) do paintSign(model) end
		end)
	end
end

local t, tick30 = 0, 0
RunService.Heartbeat:Connect(function(dt)
	t += dt
	tick30 += dt
	if t < 0.5 then return end
	t = 0
	if tick30 >= 30 then -- the countdown ticks every 30 s
		tick30 = 0
		for model in pairs(stands) do if model.Parent then paintSign(model) end end
	end
	local cam = workspace.CurrentCamera
	local eye = cam and cam.CFrame.Position or Vector3.zero
	for model, s in pairs(stands) do
		if not model.Parent then
			drop(model)
		elseif s.handle then
			local d = (model:GetPivot().Position - eye).Magnitude
			local lod = if d > FAR then 2 elseif d > FAR * 0.75 then 1 else 0 -- (8 Dec) full look across the hall (105 studs)
			if lod ~= s.lod then
				s.lod = lod
				s.handle:SetLOD(lod)
				if s.extra and s.extra ~= s.handle and s.extra.SetLOD then s.extra:SetLOD(lod) end
			end
			-- (north-star: a starburst every 6 s while near; NorthStarFX skips it itself with Reduced Motion)
			s.burstAt = s.burstAt or os.clock() + 2
			if s.extra and s.extra.Burst and lod == 0 and os.clock() >= s.burstAt then
				s.burstAt = os.clock() + 6
				pcall(s.extra.Burst, s.extra)
			end
		end
	end
end)
