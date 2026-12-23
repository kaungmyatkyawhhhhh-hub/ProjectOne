--!strict
-- Weather: the closer the legend, the lower the light and the stronger his weather. El Silbon brings wind full of dry leaves, Baba Yaga brings snow.
-- Only on this screen. How far it is = Cfg.mood, the light at the end = Look.Late of the map.
local Lighting, Gui = game:GetService("Lighting"), game:GetService("GuiService")
local LTD = game:GetService("ReplicatedStorage"):WaitForChild("LTD")
local State = LTD:WaitForChild("State")
local Cfg, FX, Boss = require(LTD:WaitForChild("Config")) :: any, require(LTD:WaitForChild("FX")) :: any, require(LTD:WaitForChild("BossScene")) :: any
local V3, rgb = Vector3.new, Color3.fromRGB
local Weather = { At = 0 }
-- Box = where it starts (middle, size), Way = studs a second
local Kinds = {
	Silbon = { Loop = { 0.4, 12.4 }, Pic = "feather", Rate = 26, Life = { 3.5, 5 }, Box = { V3(-50, 5, 0), V3(6, 9, 62) }, Way = V3(17, -0.6, 3), Size = { 0.55, 1 }, Spin = 200, Colors = { rgb(196, 226, 96), rgb(255, 214, 110) }, Fall = V3(1.5, -0.35, 0) },
	Yaga = { Loop = { 13.4, 25.4 }, Pic = "snow", Rate = 30, Life = { 3.5, 5 }, Box = { V3(-6, 19, 0), V3(100, 1, 64) }, Way = V3(3, -4.6, 1), Size = { 0.2, 0.4 }, Spin = 60, Colors = { rgb(255, 255, 255), rgb(206, 228, 255) }, Fall = V3(0.9, 0, 0) },
	Kappa = { File = "rbxassetid://91639610862434", Loop = { 0.4, 12.4 }, Pic = "glow", Rate = 130, Life = { 0.8, 1.05 }, Box = { V3(0, 21, 0), V3(100, 1, 64) }, Way = V3(2, -25, 1), Size = { 0.3, 0.34 }, Spin = 0, Long = -2.4, Colors = { rgb(255, 255, 255), rgb(190, 226, 255) }, Fall = V3(0, -4, 0) }, -- a warm rain (art/sfx_rain.py)
} :: any
local home = Instance.new("Folder")
home.Name, home.Parent = "LTD_Weather", workspace
for _, k in Kinds do
	local p, e = Instance.new("Part"), Instance.new("ParticleEmitter")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Transparency = true, false, false, false, false, 1
	p.Size = k.Box[2]
	p.CFrame = CFrame.lookAlong(k.Box[1], k.Way.Unit)
	if k.Way.X > 10 then -- a wall of wind: the box turns with it
		p.Size = V3(k.Box[2].Z, k.Box[2].Y, k.Box[2].X)
	else
		p.CFrame = CFrame.new(k.Box[1])
	end
	e.Texture, e.Rate, e.Lifetime, e.Acceleration = FX.Pic[k.Pic], 0, NumberRange.new(k.Life[1], k.Life[2]), k.Fall
	e.EmissionDirection = if k.Way.X > 10 then Enum.NormalId.Front else Enum.NormalId.Bottom
	e.Speed, e.SpreadAngle = NumberRange.new(k.Way.Magnitude * 0.8, k.Way.Magnitude * 1.2), Vector2.new(9, 9)
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, k.Size[1], 0.1), NumberSequenceKeypoint.new(0.5, k.Size[2], 0.25), NumberSequenceKeypoint.new(1, k.Size[1], 0.1) })
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.1, 0.05), NumberSequenceKeypoint.new(0.85, 0.05), NumberSequenceKeypoint.new(1, 1) })
	e.Color, e.LightInfluence = ColorSequence.new(k.Colors[1], k.Colors[2]), 0.5
	e.Rotation, e.RotSpeed = NumberRange.new(0, 360), NumberRange.new(-k.Spin, k.Spin)
	if k.Long then -- a drop is a line along its fall
		e.Orientation, e.Squash, e.Rotation, e.RotSpeed = Enum.ParticleOrientation.VelocityParallel, NumberSequence.new(k.Long), NumberRange.new(0), NumberRange.new(0)
	end
	e.Parent, p.Parent, k.e = p, home, e
	local s, r = Instance.new("Sound"), NumberRange.new(k.Loop[1], k.Loop[2])
	s.Name, s.SoundId, s.Looped, s.Volume = "LTD_wind", k.File or "rbxassetid://137672923986670", true, 0 -- both winds in one file (art/sfx_wind.py)
	s.PlaybackRegionsEnabled, s.PlaybackRegion, s.LoopRegion, s.Parent = true, r, r, game:GetService("SoundService")
	k.s = s
end
Weather.Loud, Weather.Swell = 0.24, 0
local function mix(a: any, b: any, x: number): any
	return if type(a) == "number" then a + (b - a) * x else a:Lerp(b, x)
end
local shown, place = -1, ""
function Weather.step(dt: number)
	local held = workspace:GetAttribute("LTD_Mood") -- for pictures
	local goal = held or Cfg.mood(State:GetAttribute("Wave") or 0, State:GetAttribute("Phase") or "Ready", State:GetAttribute("Result") or "")
	Weather.At = if held or place ~= Cfg.Map then goal else Weather.At + math.clamp(goal - Weather.At, -dt * 0.5, dt * 0.12)
	local x = Weather.At
	for name, k in Kinds do -- first nothing, from the third part on more and more
		local on = Cfg.Map ~= "Lobby" and name == Cfg.Legend and not Boss.Playing
		local strong = if on then math.clamp((x - 0.2) / 0.8, 0, 1) else 0
		local boss = (State:GetAttribute("Boss") or -1) >= 0 -- he is here: fewer things fly through the picture
		k.e.Rate = k.Rate * strong * (1 - 0.7 * FX.slow) * (if Gui.ReducedMotionEnabled then 0.25 else 1) * (if boss then 0.45 else 1)
		local loud = Weather.Loud * strong * (1 + 0.9 * Weather.Swell)
		k.s.Volume += (loud - k.s.Volume) * math.min(1, dt * 2.5)
		if k.s.Volume > 0.004 and not k.s.Playing then
			k.s:Play()
		elseif k.s.Playing and k.s.Volume <= 0.004 and loud == 0 then
			k.s:Stop()
		end
	end
	Weather.Swell = math.max(0, Weather.Swell - dt * 0.6)
	if Boss.Playing then -- the scene has the light now, and gives it back as it was
		return
	end
	local look = Cfg.Look
	if place ~= Cfg.Map then -- the server only sends what is different there: take back all we changed
		for n, v in look.Light do
			(Lighting :: any)[n] = v
		end
		for _, q in { "Atmosphere", "Grade" } do
			for n, v in look[q] do
				(Lighting :: any)[q][n] = v
			end
		end
	end
	if not look.Late or place == Cfg.Map and math.abs(x - shown) < 0.002 then
		place = Cfg.Map
		return
	end
	shown, place = x, Cfg.Map
	for n, v in look.Late.Light do
		(Lighting :: any)[n] = mix(look.Light[n], v, x)
	end
	for _, q in { "Atmosphere", "Grade" } do
		for n, v in look.Late[q] do
			(Lighting :: any)[q][n] = mix(look[q][n], v, x)
		end
	end
end
function Weather.gust() -- he whistles, or the hut lands: a whole load of it at once
	local k = Kinds[Cfg.Legend]
	Weather.Swell = 1
	if k and not Gui.ReducedMotionEnabled then
		k.e:Emit(math.floor(34 * (1 - 0.7 * FX.slow)))
	end
end
return Weather
