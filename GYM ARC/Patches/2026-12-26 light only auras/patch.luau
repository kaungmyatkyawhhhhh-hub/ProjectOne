-- LIGHT ONLY AURAS (owner 26 Dec 2026: "Yes, only light"). Run in Studio (Edit) through MCP execute_luau. Made by mk.py: exact pieces, each must stand once, else NOTHING is written.
-- GlowUI.Switch.AuraLight is written OFF. Safe to run twice.
local S = game:GetService("ReplicatedStorage").Shared
local SES = game:GetService("ScriptEditorService")
local PIECES = {
	{ function() return S.Config.GlowUI end, [=[
	MyBody = false,
]=], [=[
	AuraLight = false, -- (26 Dec, owner "Yes, only light") the six auras with solid parts are light alone (Shared/VFX/LightAura). Off = the auras as they were. Studio: TestAuraLight
	MyBody = false,
]=] },
	{ function() return S.VFX.AuraVFX end, [=[
	-- (22 Dec, "LOADED") a look with its own 3D back piece]=], [=[
	-- (26 Dec, owner "Yes, only light") the auras that had solid parts are light alone (same handle API)
	do
		local okA, Light = pcall(function() return require(script.Parent:FindFirstChild("LightAura") :: any) end)
		if okA and Light.Use(auraName) then
			local okB, handle = pcall(Light.Build, character, auraName, opts)
			if okB and handle then return handle end
			if not okB then warn("[AuraVFX] LightAura: " .. tostring(handle)) end
		end
	end
	-- (22 Dec, "LOADED") a look with its own 3D back piece]=] },
	{ function() return S.VFX.LoadedAura end, [=[
	if LoadedAura.Looks[look] == nil then return false end
]=], [=[
	if LoadedAura.Looks[look] == nil then return false end
	do -- (26 Dec) drawn as light alone: no solid back piece on the body, in the roll or on a stand
		local okA, Light = pcall(function() return require(script.Parent:FindFirstChild("LightAura") :: any) end)
		if okA and Light.Use(look) then return false end
	end
]=] },
	{ function() return S.VFX.NorthStarFX end, [=[
function NorthStarFX.Build(character: Model, opts)
]=], [=[
function NorthStarFX.Build(character: Model, opts)
	do -- (26 Dec, owner "Yes, only light") northern lights and a star of light behind you; the dragon and the star are the buyer's own choice; no floor ring
		local okA, Light = pcall(function() return require(script.Parent:FindFirstChild("LightAura") :: any) end)
		if okA and Light.Use("north_star") then
			local okB, handle = pcall(Light.Build, character, "north_star", opts)
			if okB and handle then return handle end
			if not okB then warn("[NorthStarFX] LightAura: " .. tostring(handle)) end
		end
	end
]=] },
	{ function() return S.VFX.PolarisCompass end, [=[
		if sg > 0 then
			if now - floorAt > 0.25 then]=], [=[
		if sg > 0 and not NOFLOOR then
			if now - floorAt > 0.25 then]=] },
	{ function() return S.VFX.PolarisCompass end, [=[
	local floorAt, floorY = -1, nil
]=], [=[
	local floorAt, floorY = -1, nil
	local NOFLOOR = (function() local ok, L = pcall(function() return require(script.Parent:FindFirstChild("LightAura") :: any) end) return ok and L.Use("north_star") end)() -- (26 Dec) no light on the floor
]=] },
	{ function() return S.VFX.DragonAura end, [=[
local wearing = plr:GetAttribute("Aura") == "NorthStar"
]=], [=[
local wearing = plr:GetAttribute("Aura") == "NorthStar" and plr:GetAttribute("StarProps") ~= "Off" -- (26 Dec: the owner of the aura may hide the dragon)
]=] },
	{ function() return game:GetService("StarterPlayer").StarterPlayerScripts:FindFirstChild("AuraClient", true) end, [=[
	other:GetAttributeChangedSignal("PumpedUntil"):Connect(function() refresh(other) end)
]=], [=[
	other:GetAttributeChangedSignal("PumpedUntil"):Connect(function() refresh(other) end)
	other:GetAttributeChangedSignal("StarProps"):Connect(function() drop(other) refresh(other) end) -- (26 Dec) North Star: dragon and star shown or hidden
]=] },
	{ function() return game:GetService("ServerScriptService").Server.PlayerData end, [=[
"myAura", "showBelt"]=], [=[
"myAura", "starProps", "showBelt"]=] },
	{ function() return game:GetService("ServerScriptService").Server.AuraService end, [=[
	if player:GetAttribute("Aura") ~= worn then player:SetAttribute("Aura", worn) end
]=], [=[
	if player:GetAttribute("Aura") ~= worn then player:SetAttribute("Aura", worn) end
	-- (26 Dec) North Star's dragon and star: their owner's choice (Items > Auras). Nothing chosen = shown, as bought
	local saved = PlayerData.Get(player)
	local props = worn == "NorthStar" and saved and saved.settings and saved.settings.starProps or nil
	if player:GetAttribute("StarProps") ~= props then player:SetAttribute("StarProps", props) end
]=] },
	{ function() return game:GetService("ServerScriptService").Server.ActionService end, [=[
		-- (28 Oct) the Settings height: the body is rebuilt at that height
]=], [=[
		if settings.starProps ~= nil then require(script.Parent.AuraService).Replicate(player) end -- (26 Dec) North Star: dragon and star shown or hidden
		-- (28 Oct) the Settings height: the body is rebuilt at that height
]=] },
	{ function() return game:GetService("ServerScriptService").Server.AuraService end, [=[
-- (7 Dec, north-star) STARLIGHT: every player within]=], [=[
AuraService.Replicate = replicateWorn

-- (7 Dec, north-star) STARLIGHT: every player within]=] },
	{ function() return game:GetService("StarterPlayer").StarterPlayerScripts:FindFirstChild("InventoryClient", true) end, [=[
fire("SetSettings", { myAura = if v then "On" else "Off" }) end) else nil,
]=], [=[
fire("SetSettings", { myAura = if v then "On" else "Off" }) end) else nil,
			chip2 = if on and id == "NorthStar" and AuraLight() then (function() -- (26 Dec) the dragon and the star, shown or hidden
				local props = (data.settings or {}).starProps ~= "Off"
				return { text = if props then "Hide dragon" else "Show dragon", fn = function() fire("SetSettings", { starProps = if props then "Off" else "On" }) end }
			end)() else nil,
]=] },
	{ function() return game:GetService("StarterPlayer").StarterPlayerScripts:FindFirstChild("InventoryClient", true) end, [=[
local function aurasEntries(data)
]=], [=[
local function AuraLight(): boolean
	local ok, Light = pcall(function() return require(ReplicatedStorage.Shared.VFX:FindFirstChild("LightAura") :: any) end)
	return ok and Light.Use("north_star")
end
local function aurasEntries(data)
]=] },
	{ function() return S.Config.Auras end, [=[
for id, asset in pairs(Auras.Portraits) do
]=], [=[
-- (26 Dec, owner "Yes, only light") the picture of an aura that is light alone shows only that light (0 = not uploaded yet: the older picture stays)
local LIGHT_PORTRAITS = { NorthStar = 0, AlterElements = 0, AlterLegend = 0, CandyCaneAura = 0, BlizzardAura = 0, FairyLightsAura = 0 }
if require(script.Parent.GlowUI).On("AuraLight") then
	for id, asset in pairs(LIGHT_PORTRAITS) do if asset ~= 0 then Auras.Portraits[id] = asset end end
end
for id, asset in pairs(Auras.Portraits) do
]=] },
	{ function() return game:GetService("StarterPlayer").StarterPlayerScripts:FindFirstChild("InventoryClient", true) end, [=[
lim.Icon or lim.art, RARITY[rarity] or Colors.Gold,]=], [=[
(if AuraLight() and Auras.ById[lim.aura] then Auras.ById[lim.aura].Icon else nil) or lim.Icon or lim.art, RARITY[rarity] or Colors.Gold,]=] },
	{ function() return S.VFX.LiftKits.NorthStar end, [=[
local function ring(folder, ground, diameter, color, peak, dur, speed, delay)
]=], [=[
local function ring(folder, ground, diameter, color, peak, dur, speed, delay)
	if noFloor() then return end
]=] },
	{ function() return S.VFX.LiftKits.NorthStar end, [=[
local function bloom(folder, ground, diameter, dur, speed, color, strength)
]=], [=[
local function bloom(folder, ground, diameter, dur, speed, color, strength)
	if noFloor() then return end
]=] },
	{ function() return S.VFX.LiftKits.NorthStar end, [=[
local function decal(folder, ground, image, diameter, dur, speed, alpha, grow, hold, up, cool)
]=], [=[
local function decal(folder, ground, image, diameter, dur, speed, alpha, grow, hold, up, cool)
	if noFloor() then return end
]=] },
	{ function() return S.VFX.LiftKits.NorthStar end, [=[
local function hit(folder, ground, d, dur, speed, strength)
]=], [=[
local function hit(folder, ground, d, dur, speed, strength)
	if noFloor() then return end
]=] },
	{ function() return S.VFX.LiftKits.NorthStar end, [=[
-- a flat, invisible floor plate with]=], [=[
local function noFloor(): boolean -- (26 Dec) no light on the floor when the aura is light alone
	local ok, Light = pcall(function() return require(ReplicatedStorage.Shared.VFX:FindFirstChild("LightAura") :: any) end)
	return ok and Light.Use("north_star")
end
-- a flat, invisible floor plate with]=] },
}
local NEW = {
	{ "LightAura", [=[
--!nonstrict
-- LightAura (26 Dec 2026, owner: "auras shouldnt have any solid objects … auras are just light and effects", his yes to the drawings). CLIENT ONLY.
-- The auras that wore solid things (Elemental, Living Legend, Blizzard, Fairy Lights, Candy Cane, North Star) as light alone.
-- Rules: no part, no mesh, nothing on the floor or under the feet, no lamp. Every layer is one picture of light on a card that faces the camera and
-- always stands BEHIND the body, from every side, so face, chest and back stay free. It moves slowly and never flickers.
-- Same handle as AuraVFX: Build(character, look, {others, scale}) / :SetPower(0..1) / :SetLOD(0 full, 1 no sparks, 2 off) / :Burst() / :Destroy()
-- OFF SWITCH: Config.GlowUI.Switch.AuraLight (Studio: workspace attribute TestAuraLight). Off, or a picture without an id = the aura as it was.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Shared = script.Parent.Parent
local C = Color3.fromHex

local LightAura = {}
LightAura.__index = LightAura
-- the pictures (vault GYM ARC/Art/VFX/light_only, drawn in code: only light, no person, no object). "" = not uploaded yet
LightAura.Images = {
	star_sky = "", star_sky2 = "", star = "", fire_ice = "", candy = "", legend_rays = "", legend_ring = "", blizzard = "", fairy_a = "", fairy_b = "",
}
local SPARK = "rbxassetid://81650896887745" -- (the game's own soft spark)
-- a layer: picture, size and height of its middle (1 = the body's height, from the feet), strength, turn = degrees a second, wave = { seconds, how much it breathes, start }
LightAura.Looks = {
	north_star = { extras = true, sparks = { C("#FFF3C4"), C("#FFD45A") }, layers = {
		{ "star_sky", 1.19, 0.96, 0.78, wave = { 9, 0.30, 0 } },
		{ "star_sky2", 1.19, 0.96, 0.62, wave = { 9, 0.30, 0.5 }, rich = true },
		{ "star", 1.19, 0.86, 0.9, wave = { 5, 0.12, 0 }, grow = 0.03 } } },
	living_legend = { sparks = { C("#FFF3C8"), C("#FFC24A") }, layers = {
		{ "legend_rays", 1.48, 0.86, 0.8, turn = 3, wave = { 6, 0.12, 0 }, grow = 0.02 },
		{ "legend_ring", 1.48, 0.86, 0.85, turn = -9, wave = { 6, 0.12, 0.5 } } } },
	elemental = { sparks = { C("#FFB070"), C("#BDEFFF") }, layers = {
		{ "fire_ice", 1.48, 0.78, 0.85, wave = { 5, 0.14, 0 }, sway = 2.5, grow = 0.025 } } },
	blizzard = { sparks = { C("#FFFFFF"), C("#A0E1FF") }, layers = { { "blizzard", 1.36, 0.72, 0.85, wave = { 7, 0.18, 0 }, sway = 5 } } },
	candy_cane = { sparks = { C("#FFFFFF"), C("#FF5A64") }, layers = { { "candy", 1.36, 0.76, 0.72, turn = 14, wave = { 6, 0.10, 0 } } } },
	fairy_lights = { sparks = { C("#FFF6E1"), C("#FFCD5A") }, layers = {
		{ "fairy_a", 1.36, 0.60, 0.9, wave = { 4, 0.45, 0 } }, { "fairy_b", 1.36, 0.60, 0.9, wave = { 4, 0.45, 0.5 } } } },
}

function LightAura.On(): boolean
	local ok, GlowUI = pcall(require, Shared.Config.GlowUI)
	return ok and (GlowUI.Switch.AuraLight == true or (RunService:IsStudio() and workspace:GetAttribute("TestAuraLight") == true))
end
local function split(look: any): (string, string?)
	local base, colour = string.match(tostring(look), "^(.-)@(%a+)$")
	return base or tostring(look), colour
end
-- true = this look is drawn as light: the switch is on and every picture has its id
function LightAura.Use(look: any): boolean
	local def = LightAura.Looks[(split(look))]
	if not def or not LightAura.On() then return false end
	for _, l in def.layers do if LightAura.Images[l[1]] == "" then return false end end
	return true
end
-- the pictures of a look for a window: { { image, size, middle, strength } }, the biggest is the whole square
function LightAura.Pictures(look: string)
	local out = {}
	for _, l in (LightAura.Looks[look] or { layers = {} }).layers do table.insert(out, { LightAura.Images[l[1]], l[2], l[3], l[4] }) end
	return out
end
-- North Star buyers keep the dragon and the star as their own choice (Items > Auras). Nothing chosen = on, as they bought it.
function LightAura.ShowsExtras(character: Model): boolean
	local owner = Players:GetPlayerFromCharacter(character)
	return not owner or owner:GetAttribute("StarProps") ~= "Off"
end

local function calm(): boolean
	local ok, Theme = pcall(require, Shared.UI.Theme)
	return ok and Theme.ReducedMotion and Theme.ReducedMotion() or false
end

-- one loop for every aura in view
local live, conn = {}, nil
local function step(dt: number)
	for self in live do self:_step(dt) end
end

function LightAura.Build(character: Model, look: string, opts)
	local base, colour = split(look)
	local def = LightAura.Looks[base]
	local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local torso = (character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")) :: BasePart?
	local head = character:FindFirstChild("Head") :: BasePart?
	local hum = character:FindFirstChildOfClass("Humanoid")
	if not def or not root or not torso or not head or not hum then return nil end
	local tint = Color3.new(1, 1, 1)
	if colour then
		local hue = require(Shared.Config.Style).AuraHues[colour]
		if hue then tint = Color3.fromHSV(hue.hue, 0.55, 1) end
	end
	-- the body's own height and width (never hats or held things)
	local floorY = -(hum.HipHeight + root.Size.Y / 2)
	local tall = math.max(root.CFrame:PointToObjectSpace(head.Position).Y + head.Size.Y / 2 - floorY, 2)
	local arm = character:FindFirstChild("RightUpperArm") :: BasePart?
	local wide = torso.Size.X + (if arm then arm.Size.X * 2 else torso.Size.X)
	local big = tall * math.clamp(wide / (tall * 0.62), 1, 1.25) * (opts and opts.scale or 1)

	local okLow, LowEnd = pcall(require, Shared.LowEnd)
	local small = UserInputService.TouchEnabled or (okLow and LowEnd.IsLowEnd())
	local others = opts and opts.others or false
	local self = setmetatable({ _root = root, _torso = torso, _own = {}, _cards = {}, _lod = 0, _power = 0, _t = math.random() * 20, _kick = -100, _still = calm(),
		_others = others, _calm = calm(), _share = if small then 0.5 else 1 }, LightAura)
	local folder = workspace:FindFirstChild("AuraLocal")
	if not folder then folder = Instance.new("Folder") folder.Name = "AuraLocal" folder.Parent = workspace end
	for i, l in def.layers do
		if l.rich and (small or others) then continue end -- (the second sky: yours on a computer only)
		local card = Instance.new("BillboardGui")
		card.Name, card.ResetOnSpawn, card.LightInfluence, card.Brightness, card.AlwaysOnTop = "LightAura", false, 0, 1.5, false
		card.Size = UDim2.fromScale(l[2] * big, l[2] * big)
		-- its middle on the body, then pushed away from the camera by half the body and a little more
		card.StudsOffsetWorldSpace = Vector3.new(0, floorY + l[3] * tall, 0)
		card.StudsOffset = Vector3.new(0, 0, -(wide * 0.5 + 0.6 + 0.05 * (#def.layers - i)))
		card.Adornee = root
		local img = Instance.new("ImageLabel")
		img.BackgroundTransparency, img.Image, img.ImageColor3, img.ImageTransparency = 1, LightAura.Images[l[1]], tint, 1
		img.AnchorPoint, img.Position, img.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(0.92, 0.92)
		img.Parent = card
		card.Parent = folder -- (never in the character: copies of it would carry the light along)
		table.insert(self._own, card)
		table.insert(self._cards, { card = card, img = img, def = l })
	end
	-- a few slow sparks round the body (never on a phone, never on somebody else far away)
	if not small then
		local at = Instance.new("Attachment")
		at.Name, at.Position = "LightAura", Vector3.new(0, floorY + 0.35 * tall, 0)
		local e = Instance.new("ParticleEmitter")
		e.Texture, e.LightEmission, e.LightInfluence, e.Rate = SPARK, 1, 0, 0
		e.Color = ColorSequence.new(def.sparks[1], def.sparks[2])
		e.Shape, e.ShapeStyle = Enum.ParticleEmitterShape.Cylinder, Enum.ParticleEmitterShapeStyle.Surface
		e.EmissionDirection, e.SpreadAngle = Enum.NormalId.Top, Vector2.new(14, 14)
		e.Lifetime, e.Speed = NumberRange.new(1.8, 2.6), NumberRange.new(0.25 * tall, 0.4 * tall)
		e.Drag, e.ZOffset = 0.6, -(wide * 0.5)
		e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.3, 0.05 * tall), NumberSequenceKeypoint.new(1, 0) })
		e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) })
		e.Parent, at.Parent = at, root
		self._sparks = e
		table.insert(self._own, at)
	end
	if def.extras and LightAura.ShowsExtras(character) then self:_extras(character, opts) end
	live[self] = true
	if not conn then conn = RunService.RenderStepped:Connect(step) end
	self:SetPower(0.15)
	self:_step(0)
	return self
end

-- North Star's dragon and star (the old scripts, untouched), only while their owner shows them
function LightAura:_extras(character: Model, opts)
	local okC, Compass = pcall(require, script.Parent:FindFirstChild("PolarisCompass"))
	if okC then
		local ok, h = pcall(Compass.Build, character, opts)
		if ok then self._compass = h else warn("[LightAura] PolarisCompass: " .. tostring(h)) end
	end
	local okB, Big = pcall(require, script.Parent:FindFirstChild("NorthStarBig"))
	if okB then
		local ok, h = pcall(Big.Attach, character, opts, self)
		if ok then self._big = h else warn("[LightAura] NorthStarBig: " .. tostring(h)) end
	end
end

function LightAura:_step(dt: number)
	if self._lod >= 2 or not self._root.Parent then return end
	if not self._still then self._t += dt end
	local t = self._t
	local kick = math.max(0, 1 - (os.clock() - self._kick) / 0.9)
	kick *= kick
	-- gone whenever your own body is (first person, title screen, cutscenes); weaker while you lie on a bench, so the bar stays clear
	local shown = 1 - self._torso.LocalTransparencyModifier
	local up = math.clamp((self._torso.CFrame.UpVector.Y - 0.2) / 0.5, 0, 1)
	shown *= 0.4 + 0.6 * up
	local power = 0.8 + 0.2 * self._power
	for _, c in self._cards do
		local l = c.def
		local w = math.sin((t / l.wave[1] + l.wave[3]) * math.pi * 2)
		c.img.ImageTransparency = 1 - math.clamp(l[4] * power * (1 - l.wave[2] * (0.5 + 0.5 * w)) + 0.2 * kick, 0, 1) * shown
		if l.turn then c.img.Rotation = (t * l.turn) % 360 elseif l.sway then c.img.Rotation = l.sway * math.sin(t / l.wave[1] * math.pi) end
		if l.grow or kick > 0 or c.grown then
			local s = 0.92 * (1 + (l.grow or 0) * w + 0.08 * kick)
			c.img.Size, c.grown = UDim2.fromScale(s, s), kick > 0
		end
	end
end
function LightAura:_apply()
	for _, c in self._cards do c.card.Enabled = self._lod < 2 end
	if self._sparks then
		self._sparks.Rate = if self._lod == 0 and not self._still then (if self._others then 1.5 else 3) * (0.6 + 0.4 * self._power) else 0
	end
	if self._compass then self._compass:SetLOD(self._lod) end
	if self._big then self._big:SetLOD(self._lod) end
end
function LightAura:SetPower(p: number)
	self._power = math.clamp(p, 0, 1)
	self:_apply()
end
function LightAura:SetLOD(l: number)
	if l == self._lod then return end
	self._lod = l
	self:_apply()
end
function LightAura:Burst()
	if self._lod > 0 or self._still then return end
	self._kick = os.clock()
	if self._compass then self._compass:Unleash() end
end
function LightAura:Destroy()
	live[self] = nil
	if conn and not next(live) then conn:Disconnect() conn = nil end
	if self._big then self._big:Destroy() end
	if self._compass then self._compass:Destroy() end
	for _, x in self._own do x:Destroy() end
end
return LightAura
]=] },
}
local src, bad = {}, {}
if S.VFX:FindFirstChild("LightAura") then return "the light auras are already in: nothing written" end
for i, p in ipairs(PIECES) do
	local ok, at = pcall(p[1])
	if not ok then table.insert(bad, i .. ": script not found") continue end
	local text = src[at] or at.Source
	local a, b = string.find(text, p[2], 1, true)
	if not a then table.insert(bad, i .. " " .. at.Name .. ": piece not found: " .. string.sub(p[2], 1, 70))
	elseif string.find(text, p[2], b + 1, true) then table.insert(bad, i .. " " .. at.Name .. ": piece found twice")
	else src[at] = string.sub(text, 1, a - 1) .. p[3] .. string.sub(text, b + 1) end
end
if #bad > 0 then return "NOTHING WRITTEN\n" .. table.concat(bad, "\n") end
for at, text in pairs(src) do
	local f, e = loadstring(text)
	if not f and e then return "NOTHING WRITTEN: " .. at.Name .. " would not compile: " .. tostring(e) end
end
for _, n in ipairs(NEW) do
	local m = Instance.new("ModuleScript")
	m.Name, m.Source, m.Parent = n[1], n[2], S.VFX
end
local names = {}
for at, text in pairs(src) do SES:UpdateSourceAsync(at, function() return text end) table.insert(names, at.Name) end
return "written: " .. #PIECES .. " pieces in " .. table.concat(names, ", ") .. ", " .. #NEW .. " new"
