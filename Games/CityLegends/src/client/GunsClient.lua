--[[
	GunsClient (26 Dec 2026): the guns and the police's tools on this player's screen (server/Guns.lua decides every shot;
	numbers: shared/GunData; the shop: GunShop; wires, sparks, handcuffs: ToolFx).
	  * (1 Jan 2027, owner) what he carries stands in Roblox's own item bar at the bottom middle (keys 1 to 9, a tap, the pad's
	    bumpers). Here only: when that bar shows (on foot, no window open, not near a holy place)
	  * gun out: FIRE over Roblox's jump button on a phone (hold = keeps firing, drag = turns the camera), the mouse or R2
	    elsewhere. The bullets left stand in FIRE under its word, or beside the mouse. The best target near the middle (phone, pad)
	    or the mouse gets an arrow and a bar with what it has left
	  * in the car behind the cash truck: one FIRE button, a tap keeps firing while the truck is in reach (the client of the
	    truck gives the target: GunsClient.extra)
	  * the stun gun uses the same FIRE (it says ZAP); the handcuffs: hold E on him (arrestPrompt), the same mark
	Nothing runs while he carries nothing; with something in the bag a look four times a second (may the item bar show, is the truck near).
]]

local CollectionService = game:GetService("CollectionService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local G = require(Shared:WaitForChild("GunData"))
local HolyPlaces = require(Shared:WaitForChild("HolyPlaces"))
local Ask = require(script.Parent:WaitForChild("Ask"))
local UI = require(script.Parent:WaitForChild("UI"))
local Pack = require(script.Parent:WaitForChild("PackKit"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local SoundPlay = require(script.Parent:WaitForChild("SoundPlay"))
local Driving = require(script.Parent:WaitForChild("Driving"))
local OnFoot = require(script.Parent:WaitForChild("OnFoot"))
local Frame = require(script.Parent:WaitForChild("Frame"))
local RobCards = require(script.Parent:WaitForChild("RobCards"))
local StreetLife = require(script.Parent:WaitForChild("YangonStreetLife"))
local GunShop = require(script.Parent:WaitForChild("GunShop"))
local ToolFx = require(script.Parent:WaitForChild("ToolFx"))

local GunsClient = {}

local player = Players.LocalPlayer
local new, tween = Pack.new, UI.kit.tween
local touch = UI.isTouch
local call: RemoteFunction
local shot: RemoteEvent

type Aim = { pos: Vector3, radius: number, key: any, part: BasePart? }
-- a target that is no tagged part (the cash truck: client/TruckClient). inCar: may it be shot from the car
GunsClient.extra = nil :: ((inCar: boolean) -> Aim?)?

local function q(pc: number, ph: number): number
	return if touch then ph else pc
end

local function ask(what: string, arg: any?): any
	return Ask.any(call, what, arg)
end

local current = "kite" -- the gun last out
local ammo: { [string]: number } = {}
local nextAt = 0
local readyAt: { [string]: number } = {}
local has: { [string]: boolean } = {} -- (attribute GunBag)
local firing = false -- (FIRE held, or on in the car)
local aim: Aim? = nil
local strength: { [any]: { share: number, t: number } } = {}

local function gunOut(): string?
	return player:GetAttribute("Gun") :: string?
end

local function camera(): Camera
	return workspace.CurrentCamera
end

local function myRoot(): BasePart?
	if Driving.isDriving() then
		return Driving.getRoot()
	end
	local character = player.Character
	return character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
end

---------------------------------------------------------------------
-- what can be shot at
---------------------------------------------------------------------
-- (attribute GunTarget: the workspace attribute that says it is closed, or "camera" / "case": server/Crime, Bank, GemShowcase)
local function open(part: BasePart): boolean
	local how = part:GetAttribute("GunTarget")
	if type(how) ~= "string" then
		return false
	elseif how == "camera" then
		return workspace:GetAttribute("Shutter_bank") ~= nil and not part:GetAttribute("Shot")
	end
	return how == "case" or workspace:GetAttribute(how) == nil
end

local function officer(p: Player): boolean
	return p:GetAttribute("Officer") ~= nil
end

local function wanted(p: Player): boolean
	return ((p:GetAttribute("Wanted") :: number?) or 0) > 0
end

local function rootOf(p: Player): BasePart?
	local character = p.Character
	if character then
		return character:FindFirstChild("HumanoidRootPart") :: BasePart?
	end
	local cars = workspace:FindFirstChild("PlayerCars")
	local car = cars and cars:FindFirstChild(p.Name)
	return if car and car:IsA("Model") then car.PrimaryPart else nil
end

local function seen(from: Vector3, a: Aim): boolean
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local list: { Instance } = { player.Character :: any, workspace:FindFirstChild("PlayerCars") :: any }
	params.FilterDescendantsInstances = list
	params.RespectCanCollide = true
	local hit = workspace:Raycast(from, a.pos - from, params)
	return hit == nil or (hit.Position - a.pos).Magnitude < a.radius + 1.5
end

-- where the player aims: the middle of the screen, or the mouse
local function aimRay(): (Vector3, Vector3, number)
	local cam = camera()
	local last = UserInputService:GetLastInputType()
	if touch or last.Name:sub(1, 7) == "Gamepad" then
		return cam.CFrame.Position, cam.CFrame.LookVector, if touch then G.Cone.touch else G.Cone.pad
	end
	local m = UserInputService:GetMouseLocation()
	local ray = cam:ViewportPointToRay(m.X, m.Y)
	return ray.Origin, ray.Direction.Unit, G.Cone.mouse
end

-- from the car: the cash truck in front, as far as this gun reaches. Not where the road passes a pagoda
local function truckAhead(): Aim?
	local root = myRoot()
	local a = if root and not officer(player) and GunsClient.extra then GunsClient.extra(true) else nil
	if not a or not root or (a.pos - root.Position).Magnitude > G.Guns[current].range + a.radius or HolyPlaces.at(a.pos) then
		return nil
	end
	return a
end

-- for the handcuffs: the nearest one, wherever he looks
local function cuffTarget(root: BasePart): Aim?
	local gun = G.Guns.cuffs
	local range = gun.range
	local best: Aim? = nil
	for _, p in Players:GetPlayers() do
		local r = if p ~= player and p.Character and not officer(p) and wanted(p) and not p:GetAttribute("Lockup") then rootOf(p) else nil
		local d = if r then (r.Position - root.Position).Magnitude else math.huge
		if r and d < range then
			range = d
			best = { pos = r.Position, radius = 2, key = p, part = r }
		end
	end
	if not best then -- (1 Jan: a wanted driver whose car stands: out of it)
		for _, p in Players:GetPlayers() do
			local r = if p ~= player and not p.Character and not officer(p) and wanted(p) then rootOf(p) else nil
			if r and (r.Position - root.Position).Magnitude < gun.pull and r.AssemblyLinearVelocity.Magnitude < gun.pullUnder then
				best = { pos = r.Position, radius = 4, key = p, part = r }
			end
		end
	end
	return best
end

local function pick(inCar: boolean): Aim?
	local root = myRoot()
	if not root then
		return nil
	end
	local here = root.Position + Vector3.new(0, 1.5, 0)
	local cop = officer(player)
	if inCar then
		return truckAhead()
	end
	local extra = if GunsClient.extra and not cop then GunsClient.extra(false) else nil
	local from, dir, cone = aimRay()
	local gun = G.Guns[gunOut() or current]
	local range = gun.range
	if gun.cuffs then
		return cuffTarget(root)
	end
	local list: { { a: Aim, off: number } } = {}
	local function try(a: Aim)
		local d = a.pos - from
		if (a.pos - here).Magnitude > range + a.radius or d.Magnitude < 1 then
			return
		end
		local off = math.deg(math.acos(math.clamp(d.Unit:Dot(dir), -1, 1))) - math.deg(math.atan2(a.radius, d.Magnitude))
		if off < cone then
			table.insert(list, { a = a, off = off })
		end
	end
	if extra then
		try(extra)
	end
	if not cop then
		for _, part in CollectionService:GetTagged("GunTarget") do
			if part:IsA("BasePart") and open(part) then
				try({ pos = part.Position, radius = math.max(1.5, math.min(part.Size.X, part.Size.Z) / 2), key = part, part = part })
			end
		end
	end
	for _, p in Players:GetPlayers() do
		local locked = p:GetAttribute("Lockup") ~= nil
		if p ~= player and (not locked or gun.stun) and ((cop and not officer(p) and (wanted(p) or locked)) or (officer(p) and not cop and wanted(player))) then
			local r = if gun.stun and not p.Character then nil else rootOf(p) -- (no darts into a car)
			if r then
				try({ pos = r.Position, radius = if p.Character then 2 else 5, key = p, part = r })
			end
		end
	end
	table.sort(list, function(a, b)
		return a.off < b.off
	end)
	for i = 1, math.min(3, #list) do
		if seen(here, list[i].a) then
			return list[i].a
		end
	end
	return nil
end

---------------------------------------------------------------------
-- the mark over the target
---------------------------------------------------------------------
local mark: any, markBar: any, markArrow: any = nil, nil, nil
local function showMark()
	local a = aim
	if not mark then
		if not a then
			return
		end
		local w, h = q(92, 54), q(66, 40)
		mark = new("BillboardGui", { Name = "GunMark", ResetOnSpawn = false, AlwaysOnTop = true, LightInfluence = 0, Size = UDim2.fromOffset(w, h), Parent = player.PlayerGui })
		markArrow = Pack.icon("down", q(38, 24), { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Parent = mark })
		local bar, fill = Pack.bar({ Accent = "green", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 1), Size = UDim2.new(1, 0, 0, q(12, 8)), Parent = mark })
		markBar = { bar = bar, fill = fill }
	end
	mark.Enabled = a ~= nil
	if not a then
		return
	end
	if a.part then
		mark.Adornee = a.part
		mark.StudsOffsetWorldSpace = Vector3.new(0, a.radius + 1.6, 0)
	end
	local s = strength[a.key]
	local on = s ~= nil and os.clock() - s.t < 20
	markBar.bar.Visible = on
	if on and s then
		markBar.fill.Size = UDim2.fromScale(s.share, 1)
	end
end

---------------------------------------------------------------------
-- a shot's looks: the flash, the line, the sparks, the sound
---------------------------------------------------------------------
local lines: { BasePart } = {}
local sparkAt: Attachment? = nil
local function sparks(at: Vector3, big: boolean)
	local a = sparkAt
	if not a then
		local e = Instance.new("ParticleEmitter")
		e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		e.Color = ColorSequence.new(Color3.fromRGB(255, 226, 150), Color3.fromRGB(255, 140, 40))
		e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 0) })
		e.Lifetime = NumberRange.new(0.15, 0.35)
		e.Speed = NumberRange.new(10, 24)
		e.SpreadAngle = Vector2.new(180, 180)
		e.Acceleration = Vector3.new(0, -50, 0)
		e.LightEmission = 1
		e.Rate = 0
		a = Instance.new("Attachment")
		e.Parent = a
		a.Parent = workspace.Terrain
		sparkAt = a
	end
	local spot = a :: Attachment
	spot.WorldPosition = at
	local e = spot:FindFirstChildOfClass("ParticleEmitter") :: ParticleEmitter
	e:Emit(if big then 14 else 7)
end

local function line(from: Vector3, to: Vector3)
	local p: BasePart? = nil
	for _, l in lines do
		if l.Transparency >= 1 then
			p = l
			break
		end
	end
	if not p then
		if #lines >= 6 then
			return
		end
		local l = Instance.new("Part")
		l.Name = "GunLine"
		l.Anchored, l.CanCollide, l.CanQuery, l.CanTouch, l.CastShadow = true, false, false, false, false
		l.Material = Enum.Material.Neon
		l.Color = Color3.fromRGB(255, 232, 170)
		l.Parent = workspace.CurrentCamera
		table.insert(lines, l)
		p = l
	end
	local d = (to - from).Magnitude
	if d < 2 then
		return
	end
	local l = p :: BasePart
	l.Transparency = 0.2
	-- (a short streak that runs along the way, not a beam)
	local long = math.min(d, 14)
	l.Size = Vector3.new(0.12, 0.12, long)
	local look = CFrame.lookAt(from, to)
	l.CFrame = look * CFrame.new(0, 0, -long / 2)
	tween(l, math.clamp(d / 900, 0.04, 0.14), { CFrame = look * CFrame.new(0, 0, -(d - long / 2)) }, Enum.EasingStyle.Linear)
	task.delay(math.clamp(d / 900, 0.04, 0.14), function()
		l.Transparency = 1
	end)
end

local HOT = Color3.fromRGB(255, 243, 214)
local function glow(muzzle: Attachment): ParticleEmitter
	local e = Instance.new("ParticleEmitter")
	e.Name, e.Rate, e.Speed, e.Lifetime, e.LockedToPart = "Burst", 0, NumberRange.new(0), NumberRange.new(0.07), true
	e.Texture, e.Color = "rbxassetid://83679450963874", ColorSequence.new(Color3.fromRGB(255, 206, 138))
	e.LightEmission, e.LightInfluence, e.Brightness, e.ZOffset = 1, 0, 2.5, 0.4
	e.Size, e.Transparency = NumberSequence.new(2.6, 3.6), NumberSequence.new(0.1, 1)
	e.Rotation = NumberRange.new(0, 360)
	e.Parent = muzzle
	return e
end

local lastScare = 0
local myGun = "kite" -- (the last one I fired: its hit has its own sound)
local lastShot: { [Player]: number } = {} -- (the street answers after the last shot of a burst)
-- the reload, step by step, as long as that gun is still in hand
local function steps(id: string)
	Audio.play(G.Guns[id].load, 0.4)
	for _, step in G.Guns[id].steps or {} do
		task.delay(step[1], function()
			if (if Driving.isDriving() then current else gunOut()) == id then
				SoundPlay.play(step[2], 0.4)
			end
		end)
	end
end
local function looks(who: Player, id: string, from: Vector3, to: Vector3)
	local character = who.Character
	local tool = character and character:FindFirstChildOfClass("Tool")
	local handle = tool and tool:FindFirstChild("Handle") :: BasePart?
	local muzzle = handle and handle:FindFirstChild("Muzzle") :: Attachment?
	local start = if muzzle then muzzle.WorldPosition else from + (to - from).Unit * 6
	local gun = G.Guns[id] or G.Guns.kite
	if who == player then
		myGun = id
	end
	-- (another pitch every shot: 0.92 to 1.08, SoundPlay)
	local far = who ~= player and gun.away and (camera().CFrame.Position - from).Magnitude > 110 and SoundPlay.has(gun.away)
	local shot = if far then gun.away else gun.shot
	local at = if who == player then nil else handle or rootOf(who)
	Audio.play(shot, gun.volume * (if who == player then 1 else 0.8), if SoundPlay.has(shot) then 1 else SoundPlay.pitch(shot), at)
	if gun.shell and who == player then
		task.delay((gun.pump or 0) + 0.5, SoundPlay.play, gun.shell, 1)
	end
	if gun.tail then
		local mine = os.clock()
		lastShot[who] = mine
		task.delay(gun.gap * 1.5, function()
			if lastShot[who] == mine then
				lastShot[who] = nil
				SoundPlay.play(gun.tail, gun.volume, 1, at)
			end
		end)
	end
	if gun.pump and (who ~= player or os.clock() >= (readyAt[id] or 0)) then
		task.delay(gun.pump, function()
			Audio.play("GunPump", gun.volume * 0.6, 1, at)
		end)
	end
	if tool then
		ToolFx.kick(tool)
	end
	if tool and not ToolFx.pieces(tool, "shot") and gun.moves then
		task.delay(gun.pump or 0, ToolFx.slide, tool, gun.moves[1], gun.moves[2], gun.moves[3])
	end
	if gun.stun then
		if muzzle then
			ToolFx.wires(muzzle, to)
		end
		return
	end
	line(start, to)
	for _ = 2, gun.pellets or 1 do
		local wide = (to - from).Magnitude * 0.05
		line(start, to + Vector3.new((math.random() - 0.5) * wide, (math.random() - 0.5) * wide, (math.random() - 0.5) * wide))
	end
	local flash = handle and handle:FindFirstChild("Flash") :: BasePart?
	if flash and muzzle then
		-- (the drawn flash, a new turn every shot, for two frames)
		flash.LocalTransparencyModifier = 0
		flash.Transparency, flash.Color = 0.15, HOT
		-- (27 Dec, seen in a Play: alone it was a yellow cartoon star. A soft hot glow over it)
		local burst = muzzle:FindFirstChild("Burst") :: ParticleEmitter? or glow(muzzle)
		if burst then
			burst:Emit(1)
		end
		local light = muzzle:FindFirstChildOfClass("PointLight")
		if light then
			light.Enabled = true
		end
		task.delay(0.05, function()
			flash.Transparency = 1
			if light then
				light.Enabled = false
			end
		end)
	end
	if os.clock() - lastScare > 1.5 then
		lastScare = os.clock()
		local along = Vector3.new(to.X - from.X, 0, to.Z - from.Z)
		pcall(StreetLife.scare, from, G.Scare, if along.Magnitude > 0.1 then along.Unit else Vector3.xAxis)
	end
end

---------------------------------------------------------------------
-- firing
---------------------------------------------------------------------
local fireHolder: any, fireButton: any, fireWord: any = nil, nil, nil
local fireFace: any = nil -- (a phone on foot: round, UI.round; in the car the tile it was)
local loadButton: any, loadFace: any = nil, nil -- (a phone on foot: RELOAD)
local fireClear = false -- (no window over the game)
local count: any = nil -- the bullets left: in FIRE on a phone, beside the mouse elsewhere

local function bullets(id: string): number
	return ammo[id] or G.Guns[id].mag
end

-- the bullets of the one that is out ("..." while it loads), or the stun gun's seconds
local function words(id: string): (string, boolean)
	local left = (readyAt[id] or 0) - os.clock()
	if G.Guns[id].stun then
		return if left > 0 then tostring(math.ceil(left)) else "", false
	elseif G.Guns[id].cuffs then
		return "", false
	elseif left > 0 then
		return "...", false
	end
	return tostring(bullets(id)), bullets(id) <= 2
end
local function placeCount()
	if touch or not count.Visible then
		return
	end
	local screen = UI.screen()
	local at = if UserInputService:GetLastInputType().Name:sub(1, 7) == "Gamepad"
		then screen.AbsoluteSize / 2
		else UserInputService:GetMouseLocation() - GuiService:GetGuiInset() - screen.AbsolutePosition
	count.Position = UDim2.fromOffset(at.X + 20, at.Y + 16)
end
local function paintCount()
	if not count then
		return
	end
	local id = gunOut()
	local word, warn = "", false
	if id and not Driving.isDriving() and fireClear then
		word, warn = words(id)
	end
	count.Visible = word ~= ""
	count.Text = word
	count.TextColor3 = if warn then Pack.RED else Pack.WHITE
	if touch then -- (FIRE's word makes room for it)
		fireWord.Position = UDim2.fromScale(0, if word ~= "" then -0.1 else 0)
	end
	placeCount()
end

-- the body turns to where it shoots (this player's own character: everybody sees it)
local function face(dir: Vector3)
	local root = myRoot()
	local d = Vector3.new(dir.X, 0, dir.Z)
	if root and not Driving.isDriving() and d.Magnitude > 0.1 then
		root.CFrame = CFrame.lookAt(root.Position, root.Position + d)
	end
end

local function kick(k: number)
	local cam = camera()
	if cam.CameraType == Enum.CameraType.Custom and not Driving.isDriving() then
		cam.CFrame *= CFrame.Angles(math.rad(k), 0, 0)
	end
end

local ON = {
	[Enum.Material.Glass] = "GunOnGlass",
	[Enum.Material.Metal] = "GunOnMetal",
	[Enum.Material.DiamondPlate] = "GunOnMetal",
	[Enum.Material.CorrodedMetal] = "GunOnMetal",
}
-- FIRE pressed on foot: a click while it is loading
local function squeeze()
	firing = true
	local id = gunOut()
	if id and G.Guns[id].steps and os.clock() < (readyAt[id] or 0) then
		SoundPlay.play("GunEmpty", 0.4)
	end
end
local function shoot(inCar: boolean): boolean
	local id = if inCar then current else gunOut()
	local root = myRoot()
	local t = os.clock()
	if not id or not root or t < nextAt or t < (readyAt[id] or 0) then
		return false
	end
	local from = root.Position + Vector3.new(0, 1.5, 0)
	local a = aim
	if G.Guns[id].cuffs then -- (2 Jan 2027: they shut by holding E on him, arrestPrompt below)
		firing = false
		if not a then
			nextAt = t + 1
			UI.toast("Get closer first", Config.Theme.Warning)
		end
		return false
	end
	local to: Vector3
	local wall: Enum.Material? = nil -- (what a shot that aims at nobody hits)
	if a then
		to = a.pos
	elseif inCar then
		return false
	else
		local origin, dir = aimRay()
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { player.Character :: any }
		local hit = workspace:Raycast(origin, dir * 300, params)
		to = if hit then hit.Position else origin + dir * 200
		wall = if hit then hit.Material else nil
	end
	local d = to - from
	if d.Magnitude < 0.5 then
		return false
	end
	local gun = G.Guns[id]
	nextAt = t + gun.gap
	ammo[id] = bullets(id) - 1
	if ammo[id] <= 0 then
		ammo[id] = gun.mag
		readyAt[id] = t + gun.reload
		steps(id)
		task.delay(gun.reload, function()
			if gun.stun and has[id] then
				Audio.play("StunReady", 0.4)
			end
			paintCount()
		end)
	end
	shot:FireServer(d.Unit)
	face(d)
	if gun.stun and d.Magnitude > gun.range then
		to = from + d.Unit * gun.range
	end
	looks(player, id, from, to)
	if d.Magnitude <= gun.range + 8 and not gun.stun then
		sparks(to, id == "monsoon")
		if wall then
			SoundPlay.play(ON[wall] or "GunOnWall", 0.5, 1, to)
		end
	end
	kick(gun.kick)
	paintCount()
	return true
end

---------------------------------------------------------------------
-- out and away
---------------------------------------------------------------------
local function no(why: any)
	Audio.ui("Error")
	UI.toast(if why == "holy" then "No guns near a holy place" else "Not here", Config.Theme.Warning)
end

-- the server let another one into the hand, or it went back into the bag: its sound, and a new trigger
local function changed()
	local id = gunOut()
	firing = false
	if id then
		nextAt = math.max(nextAt, os.clock() + G.Guns[id].draw)
		Audio.play(if id == "cuffs" then "CuffsDraw" else G.Guns[id].drawn or "GunDraw", 0.35)
	else
		task.delay(0.05, function() -- (not between two of them, nor when he gets into his car)
			if not gunOut() and OnFoot.active then
				Audio.play("GunDraw", 0.25, 0.85)
			end
		end)
	end
end

local running: RBXScriptConnection? = nil
local lookEvery = 0
local function step(dt: number)
	local inCar = Driving.isDriving()
	local id = gunOut()
	if not inCar and not id then
		return
	end
	lookEvery -= dt
	if lookEvery <= 0 then
		lookEvery = 0.08
		aim = pick(inCar)
		showMark()
	elseif aim and aim.part then
		aim.pos = aim.part.Position
	end
	placeCount()
	if firing and not RobCards.covered() and not RobCards.isLock() then
		shoot(inCar)
	end
end

local function run(on: boolean)
	if on and not running then
		running = Frame.Connect(step)
	elseif not on and running then
		running:Disconnect()
		running, aim, firing = nil, nil, false
		showMark()
	end
end

-- on a phone FIRE is the main button, where PUNCH stands without a gun (UI.MAIN); in the car over the steering arrows, under the car's level
local fireRound = false
local function placeFire()
	local k = Pack.scaleNow()
	local inCar = Driving.isDriving()
	if touch and fireRound == inCar then
		fireRound = not inCar
		fireFace.show(fireRound)
		if fireRound then
			fireButton.Image = ""
			fireButton:FindFirstChild("Mat"):Destroy() -- (paint puts it back for the car)
		end
	end
	if inCar then
		if touch then
			fireHolder.AnchorPoint = Vector2.new(0, 1)
			fireHolder.Position = UDim2.new(0, 16 * k, 1, -95 * k)
		else -- (over GET OUT, left of the gauge)
			fireHolder.AnchorPoint = Vector2.new(0.5, 1)
			fireHolder.Position = UDim2.new(1, -430 * k, 1, -176 * k)
		end
	else
		fireHolder.AnchorPoint = Vector2.new(0.5, 0.5)
		fireHolder.Position = UDim2.new(1, -UI.MAIN.x * k, 1, -UI.MAIN.y * k)
	end
end

-- RELOAD (a phone on foot, with a gun out): a full magazine before it is empty. The server counts the bullets too: it is asked first, and
-- the button is there only when it knows the question (workspace attribute GunReload, set by server/Guns)
local loading = false
local function reload()
	local id = gunOut()
	if not id or loading or os.clock() < (readyAt[id] or 0) or bullets(id) >= G.Guns[id].mag then
		return
	end
	loading, firing = true, false
	local yes = ask("reload", id)
	loading = false
	if yes == true then
		ammo[id] = G.Guns[id].mag
		readyAt[id] = os.clock() + G.Guns[id].reload
		steps(id)
		task.delay(G.Guns[id].reload, paintCount)
	end
	paintCount()
end
local function buildReload()
	local spot = UI.footPad and UI.footPad:FindFirstChild("Reload")
	if not spot or loadButton then
		return
	end
	loadButton = Pack.new("ImageButton", { Name = "ReloadButton", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false, Parent = spot })
	loadFace = UI.round(loadButton, "tile")
	Pack.text("RELOAD", 11.5, 3.4, { Name = "Word", ZIndex = 2, Parent = loadButton })
	loadButton.InputBegan:Connect(function()
		loadFace.press(true)
	end)
	loadButton.InputEnded:Connect(function()
		loadFace.press(false)
	end)
	loadButton.Activated:Connect(function()
		Audio.ui("Tab")
		reload()
	end)
end

local function build()
	local size = q(96, 60)
	fireHolder = Pack.scaled({ Name = "Fire", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -16, 1, -104), Size = UDim2.fromOffset(q(size, 80), q(size, 80)), Visible = false, Parent = UI.screen() })
	fireButton = Pack.piece("red", nil, { Name = "FireButton", Size = UDim2.fromScale(1, 1), Parent = fireHolder }, "ImageButton")
	if touch then
		fireFace = UI.round(fireButton, "red")
		fireFace.show(false)
		fireRound = false
		buildReload()
	end
	fireWord = Pack.text("FIRE", q(26, 19), q(6, 4.5), { Name = "Word", ZIndex = 2, Parent = fireButton })
	count = if touch
		then Pack.text("", 15, 3.6, { Name = "Bullets", Position = UDim2.fromScale(0, 0.2), Visible = false, ZIndex = 2, Parent = fireButton })
		else Pack.text("", 26, 5, { Name = "Bullets", TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.fromOffset(70, 32), Visible = false, ZIndex = 6, Parent = UI.screen() })
	local held: InputObject? = nil
	local last = Vector2.zero
	local function down()
		if Driving.isDriving() then
			firing = not firing
		else
			squeeze()
		end
	end
	local function up()
		if not Driving.isDriving() then
			firing = false
		end
	end
	fireButton.InputBegan:Connect(function(input: InputObject)
		if not held and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1) then
			held, last = input, Vector2.new(input.Position.X, input.Position.Y)
			if fireFace then
				fireFace.press(true)
			end
			down()
		end
	end)
	-- the same thumb turns the camera while it fires
	UserInputService.InputChanged:Connect(function(input)
		if held and input == held and not Driving.isDriving() then
			local p = Vector2.new(input.Position.X, input.Position.Y)
			UI.turnCamera(p - last)
			last = p
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if held and (input == held or (input.UserInputType == Enum.UserInputType.MouseButton1 and held.UserInputType == Enum.UserInputType.MouseButton1)) then
			held = nil
			if fireFace then
				fireFace.press(false)
			end
			up()
		end
	end)
	-- Studio hook, as the pedals': attribute TestPress = a finger down / up
	if game:GetService("RunService"):IsStudio() then
		fireButton:GetAttributeChangedSignal("TestPress"):Connect(function()
			if fireButton:GetAttribute("TestPress") then
				down()
			else
				up()
			end
		end)
	end
end

-- the locker is for the police: only they see its key
local function locker()
	local thing = workspace:FindFirstChild("GunLocker")
	local p = thing and thing:FindFirstChild("GunLocker")
	if p and p:IsA("ProximityPrompt") and p.Enabled ~= officer(player) then
		p.Enabled = officer(player)
	end
end

-- Roblox's item bar. Other pages switch it too (DealerMenu, Workshop, PhotoMode), so it is looked at again and again
local function itemBar(on: boolean)
	if player:GetAttribute("PhotoOpen") then
		return
	end
	pcall(function()
		if StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.Backpack) ~= on then
			StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, on)
		end
	end)
end

local hadBag = ""
local function readBag()
	local bag = (player:GetAttribute("GunBag") :: string?) or ""
	if bag == hadBag then
		return
	end
	hadBag = bag
	has = {}
	for id in bag:gmatch("[^,]+") do
		has[id] = true
	end
	if not has[current] then -- (server/Guns stateOf picks the same)
		current = if has.cuffs then "cuffs" else "kite"
		for i = #G.Order, 1, -1 do
			if has[G.Order[i]] then
				current = G.Order[i]
			end
		end
	end
end

-- HOLD E TO ARREST (2 Jan 2027, owner: "make it like jailbreak where u have to hold e on the criminal"): Roblox's own prompt, on
-- the nearest wanted player; a phone holds its finger on it. With the handcuffs out, or with empty hands: then they come out by
-- themselves. The server counts the seconds too (GunCall "hold")
local arrestKey: ProximityPrompt? = nil
local arrestOn: Player? = nil
local function bringOut()
	local character = player.Character
	local hum = character and character:FindFirstChildOfClass("Humanoid") :: Humanoid?
	local pack = player:FindFirstChildOfClass("Backpack")
	if hum and pack and gunOut() ~= "cuffs" then
		for _, t in pack:GetChildren() do
			if t:IsA("Tool") and t.ToolTip == G.Guns.cuffs.name then
				hum:EquipTool(t)
				return
			end
		end
	end
end
local function arrestPrompt(root: BasePart?)
	local out = gunOut()
	local a = if root and has.cuffs and officer(player) and (out == nil or out == "cuffs") then cuffTarget(root) else nil
	local key = arrestKey
	if not a then
		if key then
			key.Enabled = false
		end
		return
	end
	if not key or not key.Parent then
		local new = Instance.new("ProximityPrompt")
		new.Name = "Arrest"
		new.HoldDuration = G.Guns.cuffs.hold
		new.RequiresLineOfSight = false
		new.KeyboardKeyCode = Enum.KeyCode.E
		new.PromptButtonHoldBegan:Connect(function()
			bringOut()
			task.spawn(ask, "hold", arrestOn)
		end)
		new.PromptButtonHoldEnded:Connect(function()
			task.delay(0.1, function() -- (Triggered comes first)
				if arrestOn then
					ask("hold", nil)
				end
			end)
		end)
		new.Triggered:Connect(function()
			local who, me = arrestOn, myRoot()
			local r = who and rootOf(who)
			if r and me then
				arrestOn = nil
				face(r.Position - me.Position)
				shot:FireServer((r.Position - me.Position).Unit)
			end
		end)
		key, arrestKey = new, new
	end
	local p = key :: ProximityPrompt
	local who = a.key :: Player
	arrestOn = who
	p.ActionText = if who.Character then "Arrest" else "Pull out of the car"
	p.ObjectText = who.DisplayName
	p.MaxActivationDistance = if who.Character then G.Guns.cuffs.range else G.Guns.cuffs.pull
	p.Parent = a.part
	p.Enabled = true
end

-- what shows, looked at four times a second while he carries something
local function refresh()
	readBag()
	local any = hadBag ~= ""
	local inCar = Driving.isDriving()
	local id = gunOut()
	locker()
	if id then
		current = id
	end
	local clear = not RobCards.covered() and not RobCards.isLock() and not player:GetAttribute("Lockup")
	local target = if any and inCar then truckAhead() else nil
	run((not inCar and id ~= nil) or (inCar and target ~= nil))
	if not fireHolder then
		if not any then
			return
		end
		build()
	end
	local root = if OnFoot.active then myRoot() else nil
	arrestPrompt(if clear then root else nil)
	local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if any then
		itemBar(clear and root ~= nil and not (humanoid and humanoid.Sit) and (id ~= nil or not HolyPlaces.at(root.Position)))
	end
	fireClear = clear
	fireHolder.Visible = clear and ((inCar and target ~= nil) or (touch and not inCar and id ~= nil and id ~= "cuffs"))
	if touch then
		UI.fireOnFoot = fireHolder.Visible and not inCar -- (the gift rows end under it: Activities)
		UI.fireInCar = fireHolder.Visible and inCar -- (the chat opens there: Main.client)
	end
	local gun = if id then G.Guns[id] else nil
	if fireHolder.Visible then
		placeFire()
		if not fireRound then
			Pack.paint(fireButton, if inCar and firing then "pick" else "red")
		end
		fireWord.Text = if gun and gun.stun then "ZAP" else "FIRE"
	end
	if loadButton then
		loadButton.Visible = fireHolder.Visible and not inCar and gun ~= nil and not gun.cuffs and not gun.stun and workspace:GetAttribute("GunReload") == true
	end
	if inCar and not target then
		firing = false
	end
	paintCount()
end

---------------------------------------------------------------------
-- the gun store, and the police's locker room
---------------------------------------------------------------------
local function store(state: any, atLocker: boolean)
	if RobCards.covered() then
		return
	end
	GunShop.open(ask, state, atLocker, function(id: string, res: any, bought: boolean)
		if id ~= "" then -- ("" = TAKE ALL)
			current = id
		end
		if bought then
			Audio.play("GunBought", 0.8)
		else
			Audio.ui("Confirm")
		end
		if id ~= "" and res.out ~= true then
			no(res.out)
		end
	end)
end

---------------------------------------------------------------------
local function onPush(m: any)
	if type(m) ~= "table" then
		return
	end
	if m.kind == "hit" then
		local a = aim
		local key = a and a.key
		if key then
			strength[key] = { share = math.clamp(m.left / math.max(1, m.max), 0, 1), t = os.clock() }
			showMark()
		end
		if m.good and typeof(m.at) == "Vector3" then -- (from the lane behind the cash truck's lock)
			sparks(m.at, true)
			Audio.play("RobTruckHit", 0.7, 1.7)
		else
			Audio.play("tick", 0.35, 1.7 * SoundPlay.pitch("HitTick"))
		end
		local own = G.Guns[myGun].hit
		if own and not SoundPlay.play(own, 1, 1, m.at) and (Config.Sounds :: any)[own] then
			Audio.play(own, 0.5) -- (the bank's four layers are not in yet)
		end
	elseif m.kind == "first" then
		UI.popup("THE KITE IS YOURS", 0, Config.Theme.Money)
		Audio.ui("LevelUp")
		if m.out ~= true then
			no(m.out)
		end
	elseif m.kind == "store" then
		store(m.state, m.locker == true)
	elseif m.kind == "holy" or m.kind == "no" then
		no(m.kind)
	elseif m.kind == "dazed" then
		Audio.play("ShieldDown", 0.6)
		UI.toast("Your shield is down: no arrests for " .. m.seconds .. " s", Config.Theme.Danger)
	elseif m.kind == "shield" then
		Audio.play("ShieldHit", 0.4, 1.5)
		UI.toast("Shield " .. m.left .. "/" .. m.max, Config.Theme.Warning)
	elseif m.kind == "safe" then
		Audio.play("StunSafe", 0.5)
		UI.toast("No second stun for " .. m.seconds .. " s", Config.Theme.Warning)
	elseif m.kind == "stunned" then
		Audio.play("StunHit", 0.7) -- (its buzz: ToolFx)
		UI.toast("Stunned for " .. G.Guns.stungun.hold .. " s", Config.Theme.Warning)
	elseif m.kind == "cuffNo" then
		Audio.play("CuffsSlip", 0.4)
		UI.toast(if m.why == "far" then "Get closer first" else "Your shield is down", Config.Theme.Warning)
	elseif m.kind == "cuffed" then
		Audio.play("CuffsClick", 0.7)
		UI.toast("HANDCUFFS!", Config.Theme.Danger)
	elseif m.kind == "grab" then
		Audio.play("CuffsDraw", 0.7)
		UI.toast("They arrest you: RUN!", Config.Theme.Danger)
	elseif m.kind == "pulling" then
		Audio.play("CuffsDraw", 0.6)
		UI.toast("Pulling him out of the car", Config.Theme.Warning)
	elseif m.kind == "pulled" then
		Audio.play("TrolleyPolice", 0.9)
		UI.toast("They pull you out: DRIVE!", Config.Theme.Danger)
	elseif m.kind == "pullDone" then
		Audio.play("TruckDoorsOff", 0.5, 1.4)
	elseif m.kind == "out" then
		Audio.play("TruckDoorsOff", 0.5, 1.4)
		UI.toast("Out of the car: RUN!", Config.Theme.Danger)
		task.spawn(OnFoot.getOut)
	elseif m.kind == "pullLost" then
		Audio.play("CuffsSlip", 0.5)
		UI.toast(if officer(player) then "He drove off" else "Away from them: go!", if officer(player) then Config.Theme.Warning else Config.Theme.Money)
	elseif m.kind == "cuffDone" then
		Audio.play("CuffsLock", 0.8)
	elseif m.kind == "cuffLost" then
		Audio.play("CuffsSlip", 0.5)
		UI.toast(if officer(player) then "The robber got away" else "The cuffs missed: run!", if officer(player) then Config.Theme.Warning else Config.Theme.Money)
	end
end

function GunsClient.init()
	if not (Config.Guns and (Config.Guns.On or Config.Guns.Cuffs)) or Config.activeMap() ~= "Yangon" then
		return
	end
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	call = remotes:WaitForChild("GunCall", 30) :: RemoteFunction
	shot = remotes:WaitForChild("GunShot", 30) :: RemoteEvent
	local push = remotes:WaitForChild("GunPush", 30) :: RemoteEvent
	local fx = remotes:WaitForChild("GunFx", 30) :: UnreliableRemoteEvent
	if not (call and shot and push and fx) then
		return
	end
	push.OnClientEvent:Connect(onPush)
	fx.OnClientEvent:Connect(function(who: Player, id: string, from: Vector3, to: Vector3)
		if typeof(who) == "Instance" and typeof(from) == "Vector3" and typeof(to) == "Vector3" then
			looks(who, id, from, to)
			if not (G.Guns[id] and G.Guns[id].stun) then
				sparks(to, false)
			end
		end
	end)
	-- a look four times a second, as long as there is something in the bag
	local looking = false
	local function look()
		refresh()
		if looking or hadBag == "" then
			return
		end
		looking = true
		task.spawn(function()
			while hadBag ~= "" do
				task.wait(0.25)
				refresh()
			end
			looking = false
		end)
	end
	player:GetAttributeChangedSignal("Gun"):Connect(function()
		changed()
		refresh()
	end)
	player:GetAttributeChangedSignal("GunBag"):Connect(look)
	player:GetAttributeChangedSignal("Officer"):Connect(locker)
	workspace.ChildAdded:Connect(function(thing) -- (it streams in with the station)
		if thing.Name == "GunLocker" then
			task.defer(locker)
		end
	end)
	-- arrested: what he carried is gone, what he owns isn't. Said once he is out again
	local lost = false
	player:GetAttributeChangedSignal("Lockup"):Connect(function()
		if player:GetAttribute("Lockup") then
			lost = lost or G.Guns[current] ~= nil and has[current] == true and not officer(player)
		elseif lost then
			lost = false
			UI.toast("Your guns wait in the gun store", Config.Theme.Money)
		end
	end)
	ToolFx.init()
	UserInputService.InputBegan:Connect(function(input, processed)
		local k = input.KeyCode
		if processed or RobCards.covered() then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseButton1 and not touch then
			if gunOut() then
				squeeze()
			elseif Driving.isDriving() and running then
				firing = not firing
			end
		elseif k == Enum.KeyCode.ButtonR2 and gunOut() then
			squeeze()
		elseif k == Enum.KeyCode.ButtonB and Driving.isDriving() and running then
			firing = not firing
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.KeyCode == Enum.KeyCode.ButtonR2) and gunOut() then
			firing = false
		end
	end)
	look()
end

return GunsClient
