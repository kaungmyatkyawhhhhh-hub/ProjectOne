--[[
	HumClient (1 Jan 2027): "The hum" on this player's screen (rules: shared/HumData; server/Hum decides). The floor lights up in rings
	round you while it sings, the tone climbs, and the cleaning machine drives its round: beside it nobody hears you.
	Drawn only near the Gems Museum. The machine is his own picture (the same place for everybody: D.machine of the server's clock).
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local D = require(Shared:WaitForChild("HumData"))
local UI = require(script.Parent:WaitForChild("UI"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local Pack = require(script.Parent:WaitForChild("PackKit"))
local TopRow = require(script.Parent:WaitForChild("TopRow"))

local HumClient = {}

local player = Players.LocalPlayer
local RED, AMBER, GREEN, BLUE = Color3.fromRGB(255, 62, 50), Color3.fromRGB(255, 178, 60), Color3.fromRGB(110, 255, 150), Color3.fromRGB(120, 200, 255)
local NEAR = 130
local touch = UI.isTouch
local g: any = nil -- machine, rings, sounds: only near the hall
local title: any = nil
local quiet = 0
local shown = ""
local mine = false -- he opened a case here
local cutting: Sound? = nil

local function say(words: string, color: Color3, stay: number)
	if shown ~= words then -- (never title.Text itself: it gets translated)
		shown, title.Text = words, words
		Pack.hop(title)
	end
	title.TextColor3 = color
	quiet = os.clock() + stay
end

local function part(size: Vector3, color: Color3, material: Enum.Material, shape: Enum.PartType?): Part
	local p = Instance.new("Part")
	p.Size, p.Color, p.Material, p.Shape = size, color, material, shape or Enum.PartType.Block
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Parent = g.folder
	return p
end

local function loop(key: string, parent: Instance, volume: number): Sound
	local s = Instance.new("Sound")
	s.Name, s.SoundId, s.Looped, s.Volume, s.RollOffMaxDistance = key, Config.Sounds[key], true, volume, 90
	s.Parent = parent
	s:Play()
	return s
end

-- a walk-behind floor scrubber: tank, lid, squeegee, two brushes, handle, lamp. Front = -z
local BODY: { any } = {
	{ Vector3.new(2.6, 2.1, 3.6), CFrame.new(0, 1.75, 0.2), Color3.fromRGB(34, 92, 150), Enum.Material.SmoothPlastic },
	{ Vector3.new(2.3, 0.5, 2.2), CFrame.new(0, 3.05, 0.5), Color3.fromRGB(52, 56, 62), Enum.Material.SmoothPlastic },
	{ Vector3.new(2.9, 0.6, 1.5), CFrame.new(0, 0.55, -1.5), Color3.fromRGB(60, 64, 70), Enum.Material.Metal },
	{ Vector3.new(3.6, 0.25, 0.3), CFrame.new(0, 0.2, 2.5), Color3.fromRGB(30, 30, 32), Enum.Material.Rubber },
	{ Vector3.new(2.2, 0.2, 0.2), CFrame.new(0, 3.9, 2.5), Color3.fromRGB(30, 30, 32), Enum.Material.Rubber },
	{ Vector3.new(0.18, 1.3, 0.18), CFrame.new(0.8, 3.3, 2.2) * CFrame.Angles(0.35, 0, 0), Color3.fromRGB(150, 154, 158), Enum.Material.Metal },
	{ Vector3.new(0.18, 1.3, 0.18), CFrame.new(-0.8, 3.3, 2.2) * CFrame.Angles(0.35, 0, 0), Color3.fromRGB(150, 154, 158), Enum.Material.Metal },
	{ Vector3.new(0.5, 0.4, 0.5), CFrame.new(0, 3.5, 0.3), Color3.fromRGB(255, 178, 60), Enum.Material.Neon },
}

local function start()
	local folder = Instance.new("Folder")
	folder.Name = "Hum"
	folder.Parent = workspace.CurrentCamera
	g = { folder = folder, body = {}, rings = {}, nextRing = 0, look = Vector3.zAxis }
	for _, b in BODY do
		table.insert(g.body, { p = part(b[1], b[3], b[4]), cf = b[2] })
	end
	g.cleaner = loop("HumCleaner", g.body[1].p, 0.55)
	local heart = part(Vector3.one * 0.1, BLUE, Enum.Material.SmoothPlastic)
	heart.Transparency, heart.Position = 1, D.world(0, 2, 24)
	g.tone = loop("HumFloor", heart, 0)
	g.tone.RollOffMaxDistance = 200
end

local function stop()
	if g then
		g.folder:Destroy()
		g = nil
	end
end

local function frame(dt: number)
	title.Visible = os.clock() < quiet
	local cam = workspace.CurrentCamera
	if (cam.CFrame.Position - D.world(0, 0, 20)).Magnitude > NEAR then
		stop()
		return
	elseif not g then
		start()
	end
	local now = workspace:GetServerTimeNow()
	local x, z, lx, lz = D.machine(now)
	local at = D.world(x, 0, z)
	g.look = g.look:Lerp(D.Side * lx - D.Look * lz, math.min(1, dt * 3))
	local cf = CFrame.lookAt(at, at + g.look)
	for _, b in g.body do
		b.p.CFrame = cf * b.cf
	end
	local raw = workspace:GetAttribute("HumLevel")
	local level = (if type(raw) == "number" then raw else 0) / 40
	g.tone.Volume += ((if raw then 0.15 + 0.6 * level else 0) - g.tone.Volume) * math.min(1, dt * 6)
	g.tone.PlaybackSpeed = 0.8 + 0.9 * level
	if not raw then
		mine = false
	end
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	-- rings in the floor round him: faster, redder
	if raw and root and os.clock() > g.nextRing and level > 0.05 then
		g.nextRing = os.clock() + 0.75 - 0.5 * level
		local r = part(Vector3.new(0.05, 1, 1), if level > 0.7 then RED elseif level > 0.4 then AMBER else BLUE, Enum.Material.Neon, Enum.PartType.Cylinder)
		local px, pz = D.own(root.Position)
		r.CFrame = CFrame.new(D.world(px, 0.06 + 0.055 * (#g.rings % 5), pz)) * CFrame.Angles(0, 0, math.pi / 2)
		table.insert(g.rings, { p = r, t0 = os.clock() })
	end
	for i = #g.rings, 1, -1 do
		local r = g.rings[i]
		local k = (os.clock() - r.t0) / 0.8
		if k >= 1 then
			r.p:Destroy()
			table.remove(g.rings, i)
		else
			r.p.Size = Vector3.new(0.05, 2 + 20 * k, 2 + 20 * k)
			r.p.Transparency = 0.55 + 0.45 * k
		end
	end
	if mine and root then
		local px, pz = D.own(root.Position)
		local covered = (px - x) ^ 2 + (pz - z) ^ 2 < D.Cover ^ 2
		if level > 0.72 then
			if not g.high then
				Audio.play("HumHigh", 1)
			end
			g.high = true
			say("TOO LOUD: STAND STILL", RED, 0.4)
		else
			g.high = level > 0.6 and g.high
			if covered and not cutting then
				say("THE MACHINE COVERS YOU: RUN", GREEN, 0.3)
			end
		end
	end
end

local function told(m: any)
	if m.kind == "locked" then
		Audio.play("RobSlip", 0.9)
		say("THE DOME IS LOCKED: OPEN FOUR CASES FIRST", AMBER, 3)
		return
	end
	if m.kind == "cut" then
		mine = true
		Audio.play(if m.dome then "HumDome" else "RobStart", 1)
		say(if m.dome then "THE DOME LIFTS: WALK AWAY TO STOP" else "CUTTING: STAY CLOSE", Pack.WHITE, m.time)
		if cutting then
			cutting:Destroy()
		end
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		cutting = if root then loop("RobCut", root, 0.5) else nil
		return
	end
	if cutting then
		cutting:Destroy()
		cutting = nil
	end
	if m.kind == "open" then
		Audio.play("RobGlassOut", 1)
		Audio.play("RobStone", 0.9)
		say(if m.dome then "THE LEGENDS HEART IS YOURS: GET OUT" else "WALK, DON'T RUN: THE FLOOR LISTENS", GREEN, 2)
	elseif m.kind == "stop" then
		Audio.play("RobSlip", 0.8)
	end
end

function HumClient.init()
	if Config.activeMap() ~= "Yangon" or not Config.Robberies.Hum then
		return
	end
	local push = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("HumPush", 30)
	if not push then
		return
	end
	local box = Pack.scaled({ Name = "HumTitle", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.23), Size = UDim2.fromOffset(if touch then 460 else 1000, if touch then 34 else 60), ZIndex = 3, Parent = UI.screen() })
	title = Pack.text("", if touch then 21 else 40, if touch then 4 else 7, { Name = "Title", ZIndex = 20, Visible = false, Parent = box })
	TopRow.add("Title", box, title)
	local event = push :: RemoteEvent
	event.OnClientEvent:Connect(told)
	RunService:BindToRenderStep("Hum", Enum.RenderPriority.Camera.Value + 6, frame)
end

return HumClient
