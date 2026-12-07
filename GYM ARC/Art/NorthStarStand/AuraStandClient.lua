-- AuraStandClient (StarterPlayerScripts, 7 Dec 2026, store-design): the aura display stands in the world.
-- A model tagged "AuraStand" with the attribute EquippedAura = <AuraVFX preset> wears that aura (AuraVFX + the North Star's
-- own layer, NorthStarFX), full power, off past 140 studs. Its sign shows the LIVE stock from LimitedService's
-- ReplicatedStorage attributes ("N / 500 LEFT", SOLD OUT, ENDED; never a fake number) and its words from Config. Its
-- ProximityPrompt opens the Store on that item (UIBus.OpenShop("Auras", "Aura_<id>")).
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local AuraVFX = require(Shared.VFX.AuraVFX)
local NorthStarFX = require(Shared.VFX.NorthStarFX)
local Limiteds = require(Shared.Config.Limiteds)
local Auras = require(Shared.Config.Auras)
local UIBus = require(Shared.UI.UIBus)
local player = game:GetService("Players").LocalPlayer
local MONTHS = { "JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC" }

local FAR = 140
local stands = {} -- [model] = { handle, extra, lod }

local function paintSign(model: Model)
	local key = model:GetAttribute("LimitedKey")
	local item = key and Limiteds.ByKey[key]
	local gui = model:FindFirstChild("SignGui", true)
	if not (item and gui) then return end
	local state = ReplicatedStorage:GetAttribute("Limited_" .. key .. "_State")
	local left = tonumber(ReplicatedStorage:GetAttribute("Limited_" .. key .. "_Left"))
	local stock = tonumber(ReplicatedStorage:GetAttribute("Limited_" .. key .. "_Stock")) or item.stock
	-- the words from Config (the aura's name and perks, the sale's real end date)
	local aura = Auras.ById[model:GetAttribute("AuraId") or ""]
	local title, perks, date = gui:FindFirstChild("Title", true), gui:FindFirstChild("Perks", true), gui:FindFirstChild("Date", true)
	if title and aura then title.Text = string.upper(aura.name) end
	if perks and aura then perks.Text = string.upper(aura.bonus or "") end
	if date then
		local t = os.date("!*t", item.endsAt)
		date.Text = if state == "ended" then "NO LONGER FOR SALE" else ("ON SALE UNTIL " .. t.day .. " " .. MONTHS[t.month])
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
	if s.handle then s.handle:Destroy() end
	if s.extra then s.extra:Destroy() end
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
	-- stand where the mannequin stands: same facing, feet on the plinth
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
		body.Parent = nil -- (your screen only)
		body = you
	elseif not okYou then
		warn("[AuraStand] copy: " .. tostring(you))
	end
	if not (AuraVFX.Valid(preset) and body and body:FindFirstChild("HumanoidRootPart")) then
		warn("[AuraStand] no aura for " .. model.Name .. " (" .. tostring(preset) .. ")")
		return
	end
	local ok, handle = pcall(AuraVFX.Build, body, preset, { others = true })
	if not ok or not handle then warn("[AuraStand] " .. tostring(handle)) return end
	handle:SetPower(1)
	stands[model].handle = handle
	if string.find(string.lower(preset), "north") then
		local ok2, h2 = pcall(NorthStarFX.Build, body, { others = true })
		if ok2 and h2 then
			h2:SetPower(1)
			stands[model].extra = h2
		else
			warn("[AuraStand] NorthStarFX: " .. tostring(h2))
		end
	end
end

for _, m in ipairs(CollectionService:GetTagged("AuraStand")) do task.spawn(add, m) end
CollectionService:GetInstanceAddedSignal("AuraStand"):Connect(function(m) task.defer(add, m) end)
CollectionService:GetInstanceRemovedSignal("AuraStand"):Connect(drop)
-- a new body (respawn, a new look): the stand copies it again a moment later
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
task.delay(8, again) -- (the first body's look finishes loading after the script starts)

-- live stock on the signs
for _, item in ipairs(Limiteds.List) do
	for _, suffix in ipairs({ "_State", "_Left", "_Stock" }) do
		ReplicatedStorage:GetAttributeChangedSignal("Limited_" .. item.key .. suffix):Connect(function()
			for model in pairs(stands) do paintSign(model) end
		end)
	end
end

-- off when far (phones keep their frame rate)
local t = 0
RunService.Heartbeat:Connect(function(dt)
	t += dt
	if t < 0.5 then return end
	t = 0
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
				if s.extra and s.extra.SetLOD then s.extra:SetLOD(lod) end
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
