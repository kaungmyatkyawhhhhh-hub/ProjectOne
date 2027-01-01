--[[
	HeatClient (1 Jan 2027): what follows a robbery, on this player's screen (rules: shared/HeatData, server/Heat).
	  street cameras  a mast beside the road ahead; its red curtain covers half of the road and goes from side to side, the other half has
	                  a green line on the ground. Only you see yours. No new ones beside a police player, near a holy place, or close to
	                  the drop-off. Turning off into another street is fair too
	  signs           the map's picture over an open robbery near you (client/RobSigns)
	  bounty          the sum over the head (or the car) of somebody with a price on him
	Nothing here stays on the screen: it all stands in the city.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Money = require(Shared:WaitForChild("Money"))
local HolyPlaces = require(Shared:WaitForChild("HolyPlaces"))
local D = require(Shared:WaitForChild("HeatData"))
local UI = require(script.Parent:WaitForChild("UI"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local Pack = require(script.Parent:WaitForChild("PackKit"))
local Driving = require(script.Parent:WaitForChild("Driving"))
local RobSigns = require(script.Parent:WaitForChild("RobSigns"))
local Traffic = require(script.Parent:WaitForChild("Traffic"))

local HeatClient = {}

local player = Players.LocalPlayer
local RED, GREEN = Color3.fromRGB(255, 52, 42), Color3.fromRGB(86, 255, 140)
local HIGH = 17 -- studs: the curtain
local call: RemoteEvent
local eye: any = nil
local nextEye = math.huge
local taught = false
local shut: { [string]: boolean } = {}
local heads: { [Player]: any } = {}

local function num(name: string): number
	return (player:GetAttribute(name) :: number?) or 0
end

---------------------------------------------------------------------
-- a street camera
---------------------------------------------------------------------
local function part(name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material, parent: Instance): Part
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Color, p.Material = name, size, cf, color, material
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Parent = parent
	return p
end

local function beam(parent: Instance, color: Color3, clear: NumberSequence, width: number): any
	local a, b = Instance.new("Attachment"), Instance.new("Attachment")
	a.Parent, b.Parent = parent, parent
	local m = Instance.new("Beam")
	m.Attachment0, m.Attachment1, m.Width0, m.Width1 = a, b, width, width
	m.Color, m.Transparency = ColorSequence.new(color), clear
	m.FaceCamera, m.Segments, m.LightEmission, m.LightInfluence, m.Brightness = false, 2, 0.4, 0, 2
	m.Parent = parent
	return { beam = m, a = a, b = b }
end

-- (a Beam runs along its attachments' X and is as wide as their Y)
local function lay(b: any, from: Vector3, to: Vector3, wide: Vector3)
	local x = (to - from).Unit
	local z = x:Cross(wide)
	b.a.WorldCFrame = CFrame.fromMatrix(from, x, wide, z)
	b.b.WorldCFrame = CFrame.fromMatrix(to, x, wide, z)
end

local function drop(wait: number?)
	if eye then
		eye.folder:Destroy()
		eye = nil
	end
	nextEye = os.clock() + (wait or D.Every[D.stars(num("Wanted"))])
end

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude

local function put(root: BasePart, v: Vector3, stars: number): boolean
	local speed = v.Magnitude
	local at, dir, half = D.spot(Traffic.lanes, root.Position, v, math.clamp(speed * D.Ahead, D.Near, D.Far))
	if not at or HolyPlaces.at(at) then
		return false
	end
	for _, name in { "Dropoff", "Dropoff2", "Dropoff3" } do
		local p = workspace:GetAttribute(name)
		if typeof(p) == "Vector3" and (p - at).Magnitude < D.Home then
			return false
		end
	end
	rayParams.FilterDescendantsInstances = { workspace.CurrentCamera, workspace:FindFirstChild("PlayerCars") :: any }
	local hit = workspace:Raycast(at + Vector3.new(0, 5, 0), Vector3.new(0, -14, 0), rayParams)
	if hit then
		at = hit.Position
	end
	local folder = Instance.new("Folder")
	folder.Name = "StreetCamera"
	local right = Vector3.new(-dir.Z, 0, dir.X)
	local turn = D.Turn[stars]
	-- it is on its way to the other side at a different moment every time
	local e: any = { at = at, dir = dir, half = half, turn = turn, t0 = os.clock() - math.random() * turn, right = right, folder = folder, born = os.clock(), side = 0, near = false }
	local foot = CFrame.fromMatrix(at + right * (half + 2.5), right, Vector3.yAxis)
	local STEEL = Color3.fromRGB(74, 80, 88)
	part("Pole", Vector3.new(0.7, HIGH + 2, 0.7), foot * CFrame.new(0, HIGH / 2 + 1, 0), STEEL, Enum.Material.Metal, folder)
	part("Arm", Vector3.new(5, 0.5, 0.5), foot * CFrame.new(-2.9, HIGH + 1.2, 0), STEEL, Enum.Material.Metal, folder)
	local head = part("Head", Vector3.new(1.5, 1.3, 2.6), foot * CFrame.new(-6.2, HIGH + 0.9, 0), Color3.fromRGB(38, 42, 48), Enum.Material.Metal, folder)
	local lens = part("Lens", Vector3.new(1, 0.9, 0.3), head.CFrame, RED, Enum.Material.Neon, folder)
	e.head, e.lens = head, lens
	local hold = part("Hold", Vector3.one * 0.1, CFrame.new(at), RED, Enum.Material.Metal, folder)
	hold.Transparency = 1
	e.curtain = beam(hold, RED, NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(0.35, 0.62), NumberSequenceKeypoint.new(1, 1) }), half)
	e.stop = beam(hold, RED, NumberSequence.new(0.05), half)
	e.go = beam(hold, GREEN, NumberSequence.new(0.1), half)
	folder.Parent = workspace.CurrentCamera
	eye = e
	Audio.play("StreetCamUp", 0.8)
	if not taught then
		taught = true
		UI.toast("Street camera: drive through the green side", GREEN)
	end
	return true
end

local function draw(e: any, now: number)
	local s = D.side(e.turn, now - e.t0)
	local up = Vector3.new(0, 0.18, 0)
	local mid = e.at + e.right * (s * e.half / 2)
	lay(e.curtain, mid, mid + Vector3.new(0, HIGH, 0), e.right)
	lay(e.stop, mid + up - e.dir * 4, mid + up + e.dir * 4, e.right)
	local free = e.at - e.right * (s * e.half / 2)
	lay(e.go, free + up * 1.4 - e.dir * 4, free + up * 1.4 + e.dir * 4, e.right)
	-- while it slides the two halves cross: the green one goes dark, nobody drives by a line that lies
	e.go.beam.Enabled = math.abs(s) > 0.55
	e.head.CFrame = CFrame.lookAt(e.head.Position, mid)
	e.lens.CFrame = e.head.CFrame * CFrame.new(0, 0, -1.45)
	if math.abs(s) < 1 and math.abs(e.side) == 1 and e.near then
		Audio.play("StreetCamTurn", 0.5, 1, e.head)
	end
	e.side = s
end

local function eyes(now: number)
	local stars = num("Wanted")
	local root = Driving.getRoot()
	local hunted = stars > 0 and num("Loot") > 0 and root ~= nil and Driving.isDriving() and not player:GetAttribute("Officer")
	if not hunted then
		if eye then
			drop(D.First)
		end
		nextEye = math.huge
		return
	elseif nextEye == math.huge then
		nextEye = now + D.First
	end
	local r = root :: BasePart
	local e = eye
	if e then
		draw(e, now)
		local along, lat = D.own(e, r.Position)
		e.near = along > -260
		if (e.along or -1) < 0 and along >= 0 and math.abs(r.Position.Y - e.at.Y) < 10 and math.abs(lat) <= e.half + 1.5 then
			local red = D.red(e, lat, now)
			call:FireServer(if red then "red" else "clean")
			if red then
				Audio.play("StreetCamFlash", 1, 1, e.head)
				local flash = Instance.new("PointLight")
				flash.Color, flash.Range, flash.Brightness, flash.Shadows = Color3.new(1, 1, 1), 60, 8, false
				flash.Parent = e.head
				e.lens.Color = Color3.new(1, 1, 1)
			else
				Audio.play("StreetCamClean", 0.9)
				e.lens.Color = GREEN
			end
			e.curtain.beam.Enabled, e.stop.beam.Enabled, e.go.beam.Enabled = false, false, false
			eye = nil
			nextEye = now + D.Every[D.stars(stars)]
			task.delay(0.16, function()
				local l = e.head:FindFirstChildOfClass("PointLight")
				if l then
					l:Destroy()
				end
			end)
			task.delay(2.5, function()
				e.folder:Destroy()
			end)
			return
		end
		e.along = along
		if along > 30 or now - e.born > D.Life or player:GetAttribute("CopNear") and along < -140 then
			drop()
		end
	elseif now >= nextEye then
		nextEye = now + 0.7 -- (no fit place here: again in a moment)
		local v = r.AssemblyLinearVelocity
		v = Vector3.new(v.X, 0, v.Z)
		if v.Magnitude > D.Slowest and not player:GetAttribute("CopNear") then
			put(r, v, D.stars(stars))
		end
	end
end

---------------------------------------------------------------------
-- a big place opens again: one line, for a robber with empty hands (the picture over it: client/RobSigns)
---------------------------------------------------------------------
local toldAt = -math.huge
local function opensNow()
	local free = not RobSigns.quiet() and player:GetAttribute("Officer") == nil and player:GetAttribute("Criminal")
	for _, s in D.Signs do
		local till = workspace:GetAttribute("Rob_" .. s.id) ~= nil
		if shut[s.id] and not till and free and os.clock() - toldAt > 20 then
			toldAt = os.clock()
			UI.toast("OPEN AGAIN: " .. s.name, GREEN)
			Audio.play("RobOpen", 0.7)
		end
		shut[s.id] = till
	end
end

---------------------------------------------------------------------
-- the price over a head
---------------------------------------------------------------------
local function headsNow()
	local cars = workspace:FindFirstChild("PlayerCars")
	for _, p in Players:GetPlayers() do
		local sum = (p:GetAttribute("Bounty") :: number?) or 0
		local h = heads[p]
		local car = if p.Character then p.Character:FindFirstChild("Head") elseif cars then cars:FindFirstChild(p.Name) else nil
		local on = if car and car:IsA("Model") then car.PrimaryPart else car
		if p == player or sum < D.BountyShown or not on then
			if h then
				h.gui:Destroy()
				heads[p] = nil
			end
			continue
		end
		if not h then
			local g = Instance.new("BillboardGui")
			g.Name, g.Size, g.StudsOffsetWorldSpace, g.MaxDistance, g.LightInfluence = "Bounty", UDim2.fromScale(11, 2.6), Vector3.new(0, 8.5, 0), 260, 0
			h = { gui = g, words = Pack.text("", 40, 6, { Name = "Sum", TextColor3 = Color3.fromRGB(255, 190, 70), TextScaled = true, Parent = g }) }
			g.Parent = UI.screen()
			heads[p] = h
		end
		h.gui.Adornee = on
		if h.sum ~= sum then
			h.sum = sum
			-- (the Most Wanted pass: gold, bigger, read from further away. Looks only)
			local gold = p:GetAttribute("MostWanted") == true
			h.words.Text = (if gold then "MOST WANTED " else "WANTED ") .. Money.cash(sum)
			h.words.TextColor3 = if gold then Color3.fromRGB(255, 214, 90) else Color3.fromRGB(255, 120, 90)
			h.gui.Size = if gold then UDim2.fromScale(17, 4) else UDim2.fromScale(11, 2.6)
			h.gui.MaxDistance = if gold then 520 else 260
		end
	end
	for p, h in heads do
		if not p.Parent then
			h.gui:Destroy()
			heads[p] = nil
		end
	end
end

local function told(m: any)
	if m.kind == "red" then
		UI.popup("CAMERA! ONE STAR MORE", 0, Config.Theme.Danger)
		if (m.lost or 0) > 0 then
			UI.popup("-" .. Money.cash(m.lost), 0, Config.Theme.Danger)
		end
	elseif m.kind == "clean" then
		UI.popup("SLIPPED PAST THE CAMERA", 0, Config.Theme.Money)
	elseif m.kind == "bounty" then
		Audio.play("BountyUp", 0.8)
		UI.toast("Price on your head: " .. Money.cash(m.bounty), Config.Theme.Warning)
	end
end

function HeatClient.init()
	if Config.activeMap() ~= "Yangon" or not Config.Robberies.Heat then
		return
	end
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	local push = remotes:WaitForChild("HeatPush", 30)
	local back = remotes:WaitForChild("HeatCall", 30)
	if not push or not back then
		return
	end
	call = back :: RemoteEvent
	local event = push :: RemoteEvent
	event.OnClientEvent:Connect(told)
	RobSigns.init()
	RunService.Heartbeat:Connect(function()
		eyes(os.clock())
	end)
	task.spawn(function()
		while true do
			task.wait(0.5)
			opensNow()
			headsNow()
		end
	end)
end

return HeatClient
