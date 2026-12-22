-- MoodA: backs GymMoodClient up, puts the 15 Dec block in, and matches Studio's own Lighting to it. Run in Edit.
local SS, L = game.ServerStorage, game.Lighting
local src = game.StarterPlayer.StarterPlayerScripts.GymMoodClient
if not SS:FindFirstChild("Lighting_v4706") then local f = Instance.new("Folder") f.Name = "Lighting_v4706" local c = src:Clone() c.Name = "GymMoodClient_v4706" c.Disabled = true c.Parent = f f.Parent = SS end
local s = SS.Lighting_v4706.GymMoodClient_v4706.Source
local block = [[
-- (23 Dec, owner: "that 7+ was clearly better", "the one unbiased") the 15 Dec look (v4024, blind 7.2) in every room of the building:
-- dark neutral base, real lamps, painted light on the training areas (Gym.WarmLight). One step back: ServerStorage.Lighting_v4706
-- and Art/Lighting23Dec/Look15Dec/UndoA.luau. (exposure 0.65 marks the seven building boxes)
local LOOK_15DEC = { tint = Color3.new(1, 1, 1), contrast = 0, saturation = 0, exposure = 0.32, pcTint = Color3.fromHex("#FFFCF8"), pcContrast = 0.08, pcSaturation = -0.04,
	ambient = Color3.fromRGB(72, 74, 82), envDiffuse = 0.16, envSpecular = 0.4, density = 0.16, haze = 0.4, phoneExposure = 0.40, phoneAmbient = Color3.fromRGB(180, 182, 188) }
for _, m in ipairs(MOODS) do
	if m.exposure == 0.65 then for k, v in pairs(LOOK_15DEC) do (m :: any)[k] = v end end
end
-- phones draw the baked floor tiles a little above the floor: the painted light sits just over them there, on the floor on PC
local function liftPaintedLight(phone: boolean)
	local gym = Workspace:FindFirstChild("Gym")
	local f = gym and gym:FindFirstChild("WarmLight")
	if not f then return end
	for _, p in ipairs(f:GetChildren()) do
		local y = p:GetAttribute(if phone then "PhoneY" else "BaseY")
		if y and p:IsA("BasePart") and math.abs(p.Position.Y - y) > 0.01 then p.Position = Vector3.new(p.Position.X, y, p.Position.Z) end
	end
end
]]
local mark = "local NEUTRAL = {" local a = s:find(mark, 1, true) assert(a, "no NEUTRAL")
s = s:sub(1, a - 1) .. block .. s:sub(a)
local m2 = "\tlocal phone = Lighting:GetAttribute(\"PhoneGrade\") == true\n" local b, e = s:find(m2, 1, true) assert(b, "no phone line")
s = s:sub(1, e) .. "\tliftPaintedLight(phone)\n" .. s:sub(e + 1)
src.Source = s assert(src.Source == s, "source did not stick")
local function set(i, p, v) if i:GetAttribute("PreA_" .. p) == nil then i:SetAttribute("PreA_" .. p, i[p]) end i[p] = v end
set(L, "Ambient", Color3.fromRGB(72, 74, 82)) set(L, "ExposureCompensation", 0.07) set(L, "EnvironmentDiffuseScale", .16) set(L, "EnvironmentSpecularScale", .4)
set(L.Atmosphere, "Density", .16) set(L.Atmosphere, "Haze", .4)
set(L.GymMood, "TintColor", Color3.fromHex("#FFFCF8")) set(L.GymMood, "Contrast", .08) set(L.GymMood, "Saturation", -.04)
return "mood ok " .. #s
