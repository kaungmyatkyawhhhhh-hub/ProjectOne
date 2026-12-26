--[[
	GunsClient (26 Dec 2026): the guns on this player's screen (server/Guns.lua decides every shot; numbers: shared/GunData).
	  * on foot with a gun of your own: one tile with its picture and the bullets left, bottom right (Q, d-pad left). It goes
	    round: out, the other gun, away
	  * gun out: FIRE over Roblox's jump button on a phone (hold = keeps firing, drag = turns the camera), the mouse or R2
	    elsewhere. The best target near the middle (phone, pad) or the mouse gets an arrow and a bar with what it has left
	  * in the car behind the cash truck: one FIRE button, a tap keeps firing while the truck is in reach (the client of the
	    truck gives the target: GunsClient.extra)
	  * the gun crate's card: both guns, take or buy
	Nothing runs while no gun is out.
]]

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local G = require(Shared:WaitForChild("GunData"))
local HolyPlaces = require(Shared:WaitForChild("HolyPlaces"))
local UI = require(script.Parent:WaitForChild("UI"))
local Pack = require(script.Parent:WaitForChild("PackKit"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local SoundPlay = require(script.Parent:WaitForChild("SoundPlay"))
local Driving = require(script.Parent:WaitForChild("Driving"))
local OnFoot = require(script.Parent:WaitForChild("OnFoot"))
local Frame = require(script.Parent:WaitForChild("Frame"))
local RobCards = require(script.Parent:WaitForChild("RobCards"))
local StreetLife = require(script.Parent:WaitForChild("YangonStreetLife"))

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
	local ok, res = pcall(function()
		return call:InvokeServer(what, arg)
	end)
	return if ok then res else nil
end

local current = "kite" -- the gun last out
local ammo: { [string]: number } = {}
local nextAt, readyAt = 0, 0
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
	local range = G.Guns[gunOut() or current].range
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
		if p ~= player and not p:GetAttribute("Lockup") and ((cop and not officer(p) and wanted(p)) or (officer(p) and not cop and wanted(player))) then
			local r = rootOf(p)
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
	(a :: Attachment).WorldPosition = at;
	((a :: Attachment):FindFirstChildOfClass("ParticleEmitter") :: ParticleEmitter):Emit(if big then 14 else 7)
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

local lastScare = 0
local myGun = "kite" -- (the last one I fired: its hit has its own sound)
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
	local shot = if id == "monsoon" then "GunHeavy" else "GunLight"
	Audio.play(shot, gun.volume * (if who == player then 1 else 0.8), if SoundPlay.has(shot) then 1 else SoundPlay.pitch(shot), if who == player then nil else handle or rootOf(who))
	line(start, to)
	local flash = handle and handle:FindFirstChild("Flash") :: BasePart?
	if flash and muzzle then
		-- (the drawn flash, a new turn every shot, for two frames)
		flash.LocalTransparencyModifier = 0
		flash.Transparency = 0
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
local tile: any, tileWord: any, tilePic: any = nil, nil, nil
local fireHolder: any, fireButton: any = nil, nil

local function bullets(id: string): number
	return ammo[id] or G.Guns[id].mag
end

local function paintTile()
	if not tile then
		return
	end
	local id = gunOut() or current
	local gun = G.Guns[id]
	local loading = os.clock() < readyAt
	tileWord.Text = if gunOut() then (if loading then "..." else tostring(bullets(id))) else ""
	tileWord.TextColor3 = if bullets(id) <= 2 and not loading then Pack.RED else Pack.WHITE
	if gun.icon then
		tilePic.Image = gun.icon
	end
	Pack.paint(tile, if gunOut() then "pick" else "tile")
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

local function shoot(inCar: boolean): boolean
	local id = if inCar then current else gunOut()
	local root = myRoot()
	local t = os.clock()
	if not id or not root or t < nextAt or t < readyAt then
		return false
	end
	local from = root.Position + Vector3.new(0, 1.5, 0)
	local a = aim
	local to: Vector3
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
		readyAt = t + gun.reload
		Audio.play("GunReload", 0.4)
		task.delay(gun.reload, paintTile)
	end
	shot:FireServer(d.Unit)
	face(d)
	looks(player, id, from, to)
	if d.Magnitude <= gun.range + 8 then
		sparks(to, id == "monsoon")
	end
	kick(gun.kick)
	paintTile()
	return true
end

---------------------------------------------------------------------
-- out and away
---------------------------------------------------------------------
local busy = false
local function no(why: any)
	Audio.ui("Error")
	UI.toast(if why == "holy" then "No guns near a holy place" else "Not here", Config.Theme.Warning)
end

local function cycle()
	if busy or not player:GetAttribute("HasGun") or not OnFoot.active then
		return
	end
	busy = true
	local res: any
	if not gunOut() then
		res = ask("out")
	else
		res = if current == "kite" then ask("swap") else false
		if res ~= true then
			res = ask("away")
		end
	end
	busy = false
	if res == "no" or res == "holy" then
		no(res)
	else
		Audio.play("GunReload", 0.3, 1.2)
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

-- FIRE sits over Roblox's own jump button, wherever that is on this screen (in the car: over the steering arrows, under the car's level)
local function placeFire()
	local gui = player.PlayerGui:FindFirstChild("TouchGui")
	local jump = gui and gui:FindFirstChild("JumpButton", true)
	local k = Pack.scaleNow()
	if Driving.isDriving() then
		if touch then
			fireHolder.AnchorPoint = Vector2.new(0, 1)
			fireHolder.Position = UDim2.new(0, 16 * k, 1, -95 * k)
		else -- (over GET OUT, left of the gauge)
			fireHolder.AnchorPoint = Vector2.new(0.5, 1)
			fireHolder.Position = UDim2.new(1, -430 * k, 1, -176 * k)
		end
	elseif jump and jump:IsA("GuiObject") and jump.AbsoluteSize.X > 0 then
		fireHolder.AnchorPoint = Vector2.new(0.5, 1)
		local screen = UI.screen().AbsoluteSize
		local at = jump.AbsolutePosition + Vector2.new(jump.AbsoluteSize.X / 2, 0) - UI.screen().AbsolutePosition
		fireHolder.Position = UDim2.fromOffset(math.min(at.X, screen.X - 56 * k), at.Y - 10 * k)
	else
		fireHolder.AnchorPoint = Vector2.new(1, 1)
		fireHolder.Position = UDim2.new(1, -16 * k, 1, -104 * k)
	end
end

local function build()
	local size = q(96, 60)
	-- the gun's own tile
	local holder = Pack.scaled({ Name = "GunTile", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -q(28, 112), 1, -q(28, 98)), Size = UDim2.fromOffset(q(150, 76), q(84, 50)), Visible = false, Parent = UI.screen() })
	local b: any = Pack.piece("tile", nil, { Name = "Gun", Size = UDim2.fromScale(1, 1), Parent = holder }, "ImageButton")
	tile = b
	tilePic = new("ImageLabel", { Name = "Picture", BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, q(10, 5), 0.5, 0), Size = UDim2.new(0.66, 0, 0.86, 0), ZIndex = 2, Parent = b })
	tileWord = Pack.text("", q(34, 18), q(7, 4), { Name = "Bullets", TextXAlignment = Enum.TextXAlignment.Right, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -q(12, 7), 0, 0), Size = UDim2.fromScale(0.4, 1), ZIndex = 3, Parent = b })
	if not touch then
		local key = Pack.piece("gold", 4, { Name = "Key", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(6, 6), Size = UDim2.fromOffset(32, 32), ZIndex = 5, Parent = b })
		Pack.text("Q", 18, 0, { TextColor3 = Pack.ON_GOLD, ZIndex = 6, Parent = key })
	end
	b.Activated:Connect(cycle)

	-- FIRE
	fireHolder = Pack.scaled({ Name = "Fire", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -16, 1, -104), Size = UDim2.fromOffset(q(size, 80), q(size, 80)), Visible = false, Parent = UI.screen() })
	fireButton = Pack.piece("red", nil, { Name = "FireButton", Size = UDim2.fromScale(1, 1), Parent = fireHolder }, "ImageButton")
	Pack.text("FIRE", q(26, 19), q(6, 4.5), { Name = "Word", ZIndex = 2, Parent = fireButton })
	local held: InputObject? = nil
	local last = Vector2.zero
	local function down()
		if Driving.isDriving() then
			firing = not firing
		else
			firing = true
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
			down()
		end
	end)
	-- the same thumb turns the camera while it fires
	UserInputService.InputChanged:Connect(function(input)
		if held and input == held and not Driving.isDriving() then
			local p = Vector2.new(input.Position.X, input.Position.Y)
			local d = (p - last) * 0.0075
			last = p
			local cam = camera()
			if cam.CameraType == Enum.CameraType.Custom then
				local focus, look = cam.Focus.Position, cam.CFrame.LookVector
				local yaw = math.atan2(-look.X, -look.Z) - d.X
				local pitch = math.clamp(math.asin(math.clamp(look.Y, -1, 1)) - d.Y, -1.2, 1.2)
				cam.CFrame = CFrame.new(focus) * CFrame.fromEulerAnglesYXZ(pitch, yaw, 0) * CFrame.new(0, 0, (cam.CFrame.Position - focus).Magnitude)
			end
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if held and (input == held or (input.UserInputType == Enum.UserInputType.MouseButton1 and held.UserInputType == Enum.UserInputType.MouseButton1)) then
			held = nil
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
	paintTile()
end

-- what shows, looked at four times a second
local function refresh()
	local has = player:GetAttribute("HasGun") == true
	local inCar = Driving.isDriving()
	local id = gunOut()
	if id then
		current = id
		pcall(function() -- (a screen that closes switches Roblox's tool bar on again)
			if StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.Backpack) then
				StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
			end
		end)
	end
	local clear = not RobCards.covered() and not RobCards.isLock() and not player:GetAttribute("Lockup")
	local target = if has and inCar then truckAhead() else nil
	run((not inCar and id ~= nil) or (inCar and target ~= nil))
	if not tile then
		if not has then
			return
		end
		build()
	end
	local root = if OnFoot.active then myRoot() else nil
	local h = tile.Parent
	h.Visible = has and OnFoot.active and clear and root ~= nil and (id ~= nil or not HolyPlaces.at(root.Position))
	fireHolder.Visible = clear and ((inCar and target ~= nil) or (touch and not inCar and id ~= nil))
	if touch then
		UI.fireOnFoot = fireHolder.Visible and not inCar -- (the gift rows end under it: Activities)
		UI.fireInCar = fireHolder.Visible and inCar -- (the chat opens there: Main.client)
	end
	if fireHolder.Visible then
		placeFire()
		Pack.paint(fireButton, if inCar and firing then "pick" else "red")
	end
	if inCar and not target then
		firing = false
	end
	paintTile()
end

---------------------------------------------------------------------
-- the crate's card
---------------------------------------------------------------------
local function crate(state: any)
	if RobCards.covered() then
		return
	end
	local win: any = nil
	local function close()
		if win then
			win.back:Destroy()
			win = nil
		end
	end
	win = Pack.open(UI.screen(), "GUN CRATE", close, { w = q(820, 440), h = q(520, 270) }, { Icon = "bag" })
	local body = win.page
	local each, gap = 0.485, 0.03
	for i, id in G.Order do
		local gun = G.Guns[id]
		local card = Pack.card(Pack.LOOK.grey, { Name = id, Position = UDim2.fromScale((i - 1) * (each + gap), 0), Size = UDim2.fromScale(each, 1), ZIndex = 3, Parent = body })
		Pack.text(gun.name, q(30, 17), q(6, 3.6), { TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(q(18, 10), q(8, 5)), Size = UDim2.new(1, -q(36, 20), 0, q(40, 22)), ZIndex = 5, Parent = card })
		new("ImageLabel", { BackgroundTransparency = 1, Image = gun.icon or "", ScaleType = Enum.ScaleType.Fit, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.42), Size = UDim2.fromScale(0.74, 0.44), ZIndex = 5, Parent = card })
		Pack.text(gun.line, q(19, 11.5), 0, { AnchorPoint = Vector2.new(0.5, 1), TextWrapped = true, Position = UDim2.new(0.5, 0, 1, -q(82, 48)), Size = UDim2.new(1, -q(28, 14), 0, q(28, 16)), ZIndex = 5, Parent = card })
		local mine = state.own[id]
		local b = Pack.button(if mine then "green" else "gold", if mine then "TAKE" else UI.formatCash(gun.price), q(26, 15), { Name = "Take", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -q(14, 8)), Size = UDim2.new(1, -q(32, 18), 0, q(62, 38)), ZIndex = 5, Parent = card })
		b.Activated:Connect(function()
			if busy then
				return
			end
			busy = true
			local res = ask("pick", id)
			busy = false
			if type(res) == "table" and res.ok then
				current = id
				Audio.ui(if mine then "Confirm" else "Cash")
				close()
				if res.out ~= true then
					no(res.out)
				end
			else
				Audio.ui("Error")
				UI.toast(if type(res) == "table" and res.why == "cash" then "Not enough cash" else "Not here", Config.Theme.Warning)
			end
		end)
	end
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
		SoundPlay.play(if myGun == "monsoon" then "GunHitHeavy" else "GunHitLight", 1, 1, m.at) -- (nothing while the bank has it off)
	elseif m.kind == "first" then
		UI.popup("THE KITE IS YOURS", 0, Config.Theme.Money)
		Audio.ui("LevelUp")
		if m.out ~= true then
			no(m.out)
		end
	elseif m.kind == "crate" then
		crate(m.state)
	elseif m.kind == "holy" then
		no("holy")
	elseif m.kind == "dazed" then
		Audio.ui("Error")
		UI.toast("Your shield is down: no arrests for " .. m.seconds .. " s", Config.Theme.Danger)
	elseif m.kind == "shield" then
		Audio.play("thud", 0.4, 1.5)
		UI.toast("Shield " .. m.left .. "/" .. m.max, Config.Theme.Warning)
	end
end

function GunsClient.init()
	if not (Config.Guns and Config.Guns.On) or Config.activeMap() ~= "Yangon" then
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
			sparks(to, false)
		end
	end)
	player:GetAttributeChangedSignal("Gun"):Connect(refresh)
	player:GetAttributeChangedSignal("HasGun"):Connect(refresh)
	UserInputService.InputBegan:Connect(function(input, processed)
		local k = input.KeyCode
		if processed or RobCards.covered() then
			return
		end
		if (k == Enum.KeyCode.Q or (k == Enum.KeyCode.DPadLeft and not UI.screen():FindFirstChild("CarJobOffer"))) and OnFoot.active then -- (d-pad left takes a car job's offer)
			cycle()
		elseif input.UserInputType == Enum.UserInputType.MouseButton1 and not touch then
			if gunOut() then
				firing = true
			elseif Driving.isDriving() and running then
				firing = not firing
			end
		elseif k == Enum.KeyCode.ButtonR2 and gunOut() then
			firing = true
		elseif k == Enum.KeyCode.ButtonB and Driving.isDriving() and running then
			firing = not firing
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.KeyCode == Enum.KeyCode.ButtonR2) and gunOut() then
			firing = false
		end
	end)
	task.spawn(function()
		while true do
			refresh()
			task.wait(0.25)
		end
	end)
end

return GunsClient
