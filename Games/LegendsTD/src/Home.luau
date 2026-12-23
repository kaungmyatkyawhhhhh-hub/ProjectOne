--!strict
-- Home: the lobby. The legends stand there: yours are alive, the others are dark statues. And the signs over the map pads. Only on this player's screen.
local LTD = script.Parent
local Cfg, Art, Boss, World = require(LTD:WaitForChild("Config")) :: any, require(LTD:WaitForChild("Art")) :: any, require(LTD:WaitForChild("BossScene")) :: any, require(LTD:WaitForChild("World")) :: any
local Reveal = require(LTD:WaitForChild("Reveal")) :: any
local State, me = LTD:WaitForChild("State"), game:GetService("Players").LocalPlayer
local V3, CF, rgb, rad = Vector3.new, CFrame.new, Color3.fromRGB, math.rad
local DARK, OUT, FAR = rgb(84, 78, 122), rgb(46, 42, 70), CF(0, -200, 0) -- a statue, its eyes and windows
local Home = { figures = {} :: any }
local root = Instance.new("Folder")
root.Name = "LTD_Home"
root.Parent = workspace
local here = false
local function owned(name: string): boolean
	return (me:GetAttribute("U_" .. name) or 0) > 0
end
local function label(f: any)
	local g = Instance.new("BillboardGui")
	g.Size, g.LightInfluence, g.AlwaysOnTop, g.MaxDistance, g.Enabled = UDim2.fromScale(15, 2.6), 0, false, 90, false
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
	local p = Cfg.Lobby.Spots[f.i]
	f.at = CFrame.lookAt(p, V3(0, p.Y, 12)) -- they look at you when you come in
	f.stone.CFrame, f.rim.CFrame = CF(p + V3(0, 0.25, 0)), CF(p + V3(0, 0.45, 0))
	f.label.StudsOffsetWorldSpace = f.at.LookVector * 3.4 + V3(0, 1.6, 0) -- low, in front of the stone
	f.rim.Color = if owned(f.name) then rgb(255, 190, 60) else rgb(150, 140, 170)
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
-- a sign over every pad: how many are on it and when they leave. And one over your team and over the chest
local signs = {} :: any
for _, m in { "Team", "Chest", unpack(Cfg.MapOrder) } do
	local at = Instance.new("Attachment")
	at.Name, at.Parent = "Sign_" .. m, workspace.Terrain
	local g = Instance.new("BillboardGui")
	g.Name, g.Size, g.LightInfluence, g.MaxDistance, g.Enabled, g.Adornee = "Sign", if m == "Team" or m == "Chest" then UDim2.fromScale(11, 3.4) else UDim2.fromScale(18, 5.4), 0, 120, false, at
	local lines = {}
	for i, q in { { 0.5, Enum.FontWeight.Heavy, rgb(255, 255, 255) }, { 0.36, Enum.FontWeight.Bold, rgb(255, 214, 120) } } do
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency, l.Position, l.Size = 1, UDim2.fromScale(0, if i == 1 then 0 else 0.56), UDim2.fromScale(1, q[1])
		l.TextScaled, l.FontFace, l.TextColor3, l.Text = true, Font.new("rbxasset://fonts/families/Montserrat.json", q[2]), q[3], ""
		local s = Instance.new("UIStroke")
		s.Color, s.Thickness, s.LineJoinMode, s.Parent = rgb(20, 14, 32), 2.4, Enum.LineJoinMode.Round, l
		l.Parent, lines[i] = g, l
	end
	g.Parent = root
	g.AlwaysOnTop = m == "Team" -- a big hat stood in front of it
	g.MaxDistance = if m == "Chest" then 24 else 120 -- from the start the CHEST button says it already
	signs[m] = { at = at, g = g, big = lines[1], small = lines[2] }
end
local on = ""
local function pads()
	local gate = me:GetAttribute("Gate") or ""
	if gate ~= on then
		on = gate
		if gate ~= "" then
			World.ring(Cfg.Lobby.Gates[gate] + V3(0, 0.6, 0), 1, 6, 0.45, rgb(255, 226, 130), 0)
			Art.sound("pop", 0.5, 1.2)
		end
	end
	for _, m in Cfg.MapOrder do
		local q = signs[m]
		local map, n, left = Cfg.Maps[m], State:GetAttribute("N_" .. m) or 0, State:GetAttribute("T_" .. m) or 0
		local open = Cfg.open(map, function(k)
			return me:GetAttribute(k)
		end)
		q.at.WorldPosition, q.g.Enabled = Cfg.Lobby.Gates[m] + V3(0, 8.8, 0), here and gate ~= m and not Reveal.On
		q.big.Text = if open then `{n}/{Cfg.PadMax} {if n > 0 then `GO IN {left}` else "PLAYERS"}` else "LOCKED"
		q.small.Text = if open then map.Line else `Beat {Cfg.Units[map.Need].Name} first`
		q.big.TextColor3 = if n > 0 then rgb(130, 255, 140) elseif open then rgb(255, 255, 255) else rgb(255, 130, 120)
	end
end
-- YOUR TEAM on the stage and the chest on the podium. They look at you, tap them to open their page
local crew, box, stale, time = {} :: any, nil :: any, true, 0
me.AttributeChanged:Connect(function(k: string)
	stale = stale or k:sub(1, 2) == "E_"
end)
local function crewGone()
	for _, q in crew do
		if q.rig then
			q.rig.model:Destroy()
		else
			for _, p in q.b.parts do
				p.p:Destroy()
			end
		end
	end
	table.clear(crew)
end
local function crewNew()
	crewGone()
	stale = false
	local names = {}
	for _, k in Cfg.UnitOrder do
		if me:GetAttribute("E_" .. k) then
			table.insert(names, k)
		end
	end
	for i, k in names do
		local def, a = Art.Units[k], rad((i - (#names + 1) / 2) * 11.6)
		local mid, spot = Cfg.Lobby.Stage5 * V3(0, 0, 25), Cfg.Lobby.Stage5 * V3(math.sin(a) * 23.4, 0, 25 - math.cos(a) * 23.4)
		local size = math.min(def.Size * 1.45, 7.6 / def.High)
		local q = { name = k, at = CFrame.lookAt(spot, V3(mid.X, spot.Y, mid.Z)), tall = def.High * size, clock = i * 1.3, look = 0 } :: any
		if def.Rig then
			q.m = World.Rigs[def.Rig]
			q.rig = q.m.make(size)
			q.rig.model.Parent = root
		else
			q.b = World.body(k, def, size)
		end
		crew[i] = q
	end
end
local function company(dt: number, eye: Vector3)
	time += dt
	if stale then
		crewNew()
	end
	local still = game:GetService("GuiService").ReducedMotionEnabled
	for _, q in crew do
		q.clock += dt
		local p = q.at:PointToObjectSpace(eye)
		local a = math.deg(math.atan2(-p.X, -p.Z))
		q.look += ((if math.abs(a) > 110 then 0 else math.clamp(a, -48, 48)) - q.look) * math.min(1, dt * 4)
		if q.rig then
			q.m.home(q.rig, q.at, q.clock, q.look, nil)
		else
			local s = if still then 0 else math.sin(q.clock * 2.1)
			World.pose(q.b, q.at * CF(0, 0.05 + 0.05 * s, 0) * CFrame.Angles(0, rad(q.look * 0.3), 0), { Head = CFrame.Angles(0, rad(q.look * 0.7), 0), Glow = CFrame.Angles(0, rad(q.look * 0.7), 0), ArmL = CFrame.Angles(0, 0, rad(-3 - 3 * s)), ArmR = CFrame.Angles(0, 0, rad(3 + 3 * s)) })
		end
	end
	box = box or World.body("Chest", { Joints = {} }, 1.3)
	Reveal.box = box
	if Reveal.On then -- it has the chest now
		return
	end
	local gold = me:GetAttribute("Gold") or 0
	local t = if gold >= Cfg.CrateCost and not still then time % 2.6 else 9 -- it hops when you can open it
	local up = if t < 0.4 then math.sin(t / 0.4 * math.pi) else 0
	World.pose(box, Cfg.Lobby.Chest * CF(0, up * 0.7, 0) * CFrame.Angles(0, 0, rad(up * 5 * (if time % 5.2 < 2.6 then 1 else -1))), {}, if t >= 0.4 and t < 0.6 then 1 - (t - 0.4) / 0.2 else 0)
	local a, b = signs.Team, signs.Chest
	a.at.WorldPosition, b.at.WorldPosition = Cfg.Lobby.Stage5 * V3(0, 9.8, 0), Cfg.Lobby.Chest.Position + V3(0, 7.2, 0)
	a.big.Text, a.small.Text, b.big.Text = "YOUR TEAM", "Tap to change it", "CHEST"
	b.small.Text = if gold >= Cfg.CrateCost then `You can open {gold // Cfg.CrateCost}!` else `{Cfg.CrateCost} gold`
	b.big.TextColor3 = if gold >= Cfg.CrateCost then rgb(255, 220, 90) else rgb(255, 255, 255)
end
local function companyGone()
	crewGone()
	stale = true
	if box then
		for _, p in box.parts do
			p.p:Destroy()
		end
		box, Reveal.box = nil, nil
	end
end
local pickLegend = Home.pick
function Home.pick(at: Vector2): string?
	local name = pickLegend(at)
	if name or not box then
		return name
	end
	local cam = workspace.CurrentCamera
	local function hits(mid: Vector3, wide: number, tall: number): boolean
		local p, on = cam:WorldToViewportPoint(mid)
		local stud = cam.ViewportSize.Y / (2 * p.Z * math.tan(rad(cam.FieldOfView / 2)))
		return on and math.abs(p.X - at.X) < stud * wide / 2 and math.abs(p.Y - at.Y) < stud * tall / 2
	end
	if hits(Cfg.Lobby.Chest.Position + V3(0, 2.4, 0), 6, 6) then
		return "Chest"
	end
	for _, q in crew do
		if hits(q.at.Position + V3(0, q.tall / 2, 0), 3.6, q.tall) then
			return "Team"
		end
	end
	return nil
end
function Home.step(dt: number)
	local want = State:GetAttribute("Phase") == "Ready" and Cfg.Map == "Lobby" and me:GetAttribute("Gold") ~= nil and not Boss.Playing
	if want ~= here then
		for _, f in Home.figures do
			if want then
				place(f)
				f.born, f.wake = 1, 1.6 -- they are just there when the picture opens
			else
				away(f)
			end
		end
		here = want
		if not want then
			companyGone()
		end
	end
	pads()
	local own = here and me:GetAttribute("Played") ~= false and not Reveal.On
	signs.Team.g.Enabled, signs.Chest.g.Enabled = own, own
	if not here then
		return
	end
	local eye = workspace.CurrentCamera.CFrame.Position
	company(dt, eye)
	for _, f in Home.figures do
		f.line.Visible = (eye - f.at.Position).Magnitude < 34 -- too small to read from the start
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
		f.label.Enabled = own
		f.m.home(f.rig, f.at * CF(0, 0.6 + 1.8 * math.max(0, 1 - f.born / 0.25) ^ 2, 0), f.clock, f.look, f.act)
	end
end
return Home
