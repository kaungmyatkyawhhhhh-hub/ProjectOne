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
end

local function drop(model)
	local s = stands[model]
	if not s then return end
	if s.handle then pcall(s.handle.Destroy, s.handle) end
	if s.extra and s.extra ~= s.handle then pcall(s.extra.Destroy, s.extra) end
	if s.you then s.you:Destroy() end
	if s.base and model.Parent then s.base.Parent = model end
	stands[model] = nil
end

-- "you, wearing it": the stand shows a copy of YOUR avatar (your screen only), like a try-on mirror; the dressed
-- mannequin in the place is the fallback. The copy is stripped of scripts, sounds, name tags and any effect you wear.
local STRIP = { "Script", "LocalScript", "ModuleScript", "Sound", "ParticleEmitter", "Beam", "Trail", "Light", "BillboardGui", "SurfaceGui",
	"Highlight", "Fire", "Smoke", "Sparkles", "Tool", "ForceField", "Animator", "ProximityPrompt" }
local function youCopy(model: Model): Model?
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local base = model:FindFirstChild("Mannequin")
	if not (root and base) then return nil end
	local was = char.Archivable
	char.Archivable = true
	local ok, copy = pcall(char.Clone, char)
	char.Archivable = was
	if not ok or not copy then return nil end
	for _, d in ipairs(copy:GetDescendants()) do
		local kill = false
		for _, class in ipairs(STRIP) do if d:IsA(class) then kill = true break end end
		if not kill and (string.find(d.Name, "Aura") or string.find(d.Name, "VFX")) and not d:IsA("BasePart") then kill = true end
		if kill then d:Destroy() end
	end
	for _, d in ipairs(copy:GetDescendants()) do
		if d:IsA("BasePart") then
			d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch = true, false, false, false
			if d.Name == "HumanoidRootPart" then d.Transparency = 1 end
		end
	end
	for name in pairs(copy:GetAttributes()) do copy:SetAttribute(name, nil) end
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
	return copy
end

local function add(model)
	if not model:IsA("Model") or stands[model] then return end
	stands[model] = { lod = 0 }
	paintSign(model)
	local prompt = model:FindFirstChildWhichIsA("ProximityPrompt", true)
	if prompt and not prompt:GetAttribute("Hooked") then
		prompt:SetAttribute("Hooked", true)
		prompt.Triggered:Connect(function()
			local aura = model:GetAttribute("AuraId")
			UIBus.OpenShop:Fire("Auras", aura and ("Aura_" .. aura) or nil)
		end)
	end
	local preset = model:GetAttribute("EquippedAura")
	local body = model:FindFirstChild("Mannequin")
	local okYou, you = pcall(youCopy, model)
	if okYou and you and body then
		stands[model].you, stands[model].base = you, body
		body.Parent = nil
		body = you
	elseif not okYou then
		warn("[AuraStand] copy: " .. tostring(you))
	end
	if not (AuraVFX.Valid(preset) and body and body:FindFirstChild("HumanoidRootPart")) then
		warn("[AuraStand] no aura for " .. model.Name .. " (" .. tostring(preset) .. ")")
		return
	end
	-- (7 Dec, north-star v3) North Star = the whole Blender-mesh aura (NorthStarFX) alone; AuraVFX for every other look
	if string.find(string.lower(preset), "north") then
		local ok2, h2 = pcall(NorthStarFX.Build, body, { others = true })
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
			local lod = if d > FAR then 2 elseif d > FAR * 0.5 then 1 else 0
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
