--!strict
-- Home: between matches the legends stand beside you. Yours are alive, the others are dark statues. Only on this player's screen.
local LTD = script.Parent
local Cfg, Art, Boss, World = require(LTD:WaitForChild("Config")) :: any, require(LTD:WaitForChild("Art")) :: any, require(LTD:WaitForChild("BossScene")) :: any, require(LTD:WaitForChild("World")) :: any
local State, me = LTD:WaitForChild("State"), game:GetService("Players").LocalPlayer
local V3, CF, rgb, rad = Vector3.new, CFrame.new, Color3.fromRGB, math.rad
local DARK, OUT, FAR = rgb(84, 78, 122), rgb(46, 42, 70), CF(0, -200, 0) -- a statue, its eyes and windows
local Home = { figures = {} :: any }
local root = Instance.new("Folder")
root.Name = "LTD_Home"
root.Parent = workspace
local function owned(name: string): boolean
	return (me:GetAttribute("U_" .. name) or 0) > 0
end
local function label(f: any)
	local g = Instance.new("BillboardGui")
	g.Size, g.LightInfluence, g.AlwaysOnTop, g.MaxDistance, g.Enabled = UDim2.fromScale(7.4, 2), 0, false, 70, false
	local font = "rbxasset://fonts/families/Montserrat.json"
	for i, q in { { Cfg.Legends[f.name].Title, 0.56, Enum.FontWeight.Heavy, rgb(255, 255, 255) }, { "", 0.4, Enum.FontWeight.Bold, rgb(255, 206, 110) } } do
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency, l.Position, l.Size = 1, UDim2.fromScale(0, if i == 1 then 0 else 0.58), UDim2.fromScale(1, q[2])
		l.Text, l.TextScaled, l.FontFace, l.TextColor3 = q[1], true, Font.new(font, q[3]), q[4]
		local s = Instance.new("UIStroke")
		s.Color, s.Thickness, s.LineJoinMode, s.Parent = rgb(20, 14, 32), 2, Enum.LineJoinMode.Round, l
		l.Parent = g
		f.line = l
	end
	g.Parent = f.stone
	f.label = g
end
for i, name in Cfg.LegendOrder do
	local def, m = Art.Home[name], World.Rigs[Art.Units[name].Rig]
	local f = { name = name, i = i, m = m, def = def, rig = m.make(def.Size), lit = {}, clock = i * 1.7, look = 0, rest = 2 + i * 3, born = 0, at = FAR } :: any
	f.rig.model.Parent = root
	for n, p in f.rig.parts do
		f.lit[n] = p.Color
		p.CFrame = FAR
	end
	for _, n in { "Plinth", "PlinthRim" } do
		local p = LTD.Models.Cast[n]:Clone()
		p.Size *= V3(def.Stone, 1.6, def.Stone)
		p.CFrame, p.Parent = FAR, root
		f[if n == "Plinth" then "stone" else "rim"] = p
	end
	f.rim.Material = Enum.Material.Neon
	label(f)
	Home.figures[i] = f
end
local function place(f: any)
	local mid = V3(Cfg.Spawn.X, 0, Cfg.Spawn.Z)
	local p = mid + Cfg.HomeSpots[f.i]
	f.at = CFrame.lookAt(p, mid + V3(0, 0, 22)) -- they face the camera
	f.stone.CFrame, f.rim.CFrame = CF(p + V3(0, 0.25, 0)), CF(p + V3(0, 0.45, 0))
	f.label.StudsOffsetWorldSpace = V3(0, f.m.High * f.def.Size * 0.34, 3.2) -- in front of it
	f.rim.Color = if f.name == Cfg.Legend then rgb(255, 190, 60) else rgb(150, 140, 170)
	f.line.Text = Cfg.statueLine(f.name, function(k)
		return me:GetAttribute(k)
	end)
end
local function away(f: any)
	World.puff(f.at.Position + V3(0, f.m.High * f.def.Size * 0.4, 0), rgb(240, 226, 200), 26, 2.6)
	for _, p in f.rig.parts do
		p.CFrame = FAR
	end
	f.stone.CFrame, f.rim.CFrame, f.label.Enabled, f.act = FAR, FAR, false, nil
end
function Home.greet(name: string): boolean -- false: he is still busy
	for _, f in Home.figures do
		if f.name == name and f.life == 1 and not f.act then
			f.act, f.loud = 0, true
			if f.def.Say then
				Art.sound(f.def.Say, 0.5)
			end
			return true
		end
	end
	return false
end
-- the legend under this point of the screen
function Home.pick(at: Vector2): string?
	local cam = workspace.CurrentCamera
	local best, near = nil, math.huge
	for _, f in Home.figures do
		local tall = f.m.High * f.def.Size
		local p, on = cam:WorldToViewportPoint(f.at.Position + V3(0, tall * 0.5, 0))
		if on and p.Z < near then
			local stud = cam.ViewportSize.Y / (2 * p.Z * math.tan(rad(cam.FieldOfView / 2)))
			if math.abs(p.X - at.X) < stud * tall * 0.3 and math.abs(p.Y - at.Y) < stud * tall * 0.55 then
				best, near = f.name, p.Z
			end
		end
	end
	return best
end
local here, map = false, ""
function Home.step(dt: number)
	local want = State:GetAttribute("Phase") == "Ready" and me:GetAttribute("Gold") ~= nil and not Boss.Playing
	if want ~= here or (want and map ~= Cfg.Legend) then
		local moved = here and want -- another map: they are just there when the curtain opens
		for _, f in Home.figures do
			if want then
				place(f)
				f.born = if moved then 1 else 0
				f.wake = if moved then 1.3 else 0.8 -- not before the curtain is open
			else
				away(f)
			end
		end
		if not want then
			Art.sound("poof", 0.4, 0.8)
		end
		here, map = want, Cfg.Legend
		World.stage(if want then Cfg.Spawn else nil)
	end
	if not here then
		return
	end
	local eye = workspace.CurrentCamera.CFrame.Position
	for _, f in Home.figures do
		f.born += dt
		f.wake -= dt
		local was = f.life
		if was == nil or not owned(f.name) then
			f.life = if owned(f.name) then 1 else 0
		elseif was < 1 and f.wake < 0 then -- won since you were last here: he comes to life
			if was == 0 then
				World.ring(f.at.Position + V3(0, 0.7, 0), 1, 8, 0.7, rgb(255, 214, 90), 0)
				World.puff(f.at.Position + V3(0, f.m.High * f.def.Size * 0.5, 0), rgb(255, 226, 130), 24, 1.6)
				Art.sound("prize", 0.5)
			end
			f.life = math.min(1, was + dt / 0.9)
			if f.life == 1 then
				f.act, f.loud = 0, false
			end
		end
		if f.life ~= was then
			for n, p in f.rig.parts do
				p.Color = (if p.Material == Enum.Material.Neon then OUT else DARK):Lerp(f.lit[n], f.life)
			end
		end
		if f.life == 1 then
			f.clock += dt
			f.rest -= dt
			if f.rest < 0 then
				f.rest = 9 + math.random() * 6
				f.act, f.loud = f.act or 0, f.act ~= nil and f.loud
			end
			local p = f.at:PointToObjectSpace(eye)
			local a = math.deg(math.atan2(-p.X, -p.Z)) -- he looks at you
			f.look += ((if math.abs(a) > 110 then 0 else math.clamp(a, -48, 48)) - f.look) * math.min(1, dt * 4)
		else
			f.look = 0
		end
		if f.act then
			local before = f.act
			f.act += dt
			local land = f.m.GreetLand
			if land and before < land and f.act >= land then
				World.puff(f.at.Position + V3(0, 0.8, 0), f.m.Fall.Dust, 14, 1.6)
				if f.loud then
					Art.sound("stomp", 0.45)
				end
			end
			if f.act >= f.m.Greet then
				f.act = nil
			end
		end
		f.label.Enabled = f.life == 0 and f.name ~= Cfg.Legend and me:GetAttribute("Played") ~= false
		f.m.home(f.rig, f.at * CF(0, 0.6 + 1.8 * math.max(0, 1 - f.born / 0.25) ^ 2, 0), f.clock, f.look, f.act)
	end
end
return Home
