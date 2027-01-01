--[[
	RedPackClient (1 Jan 2027): "The red pack" on this player's screen: the notes that fly out of a street ATM, slide in the wind and
	are gone; the red paint packs that tick (rules: shared/RedPackData; server/RedPack decides who got what). Everybody near sees
	them, only he who opened the ATM hears words. The ground is found here, by looking down: a note lies on a kerb too.
	Used pieces: ReplicatedStorage.HandKit (Note1, Note2, Bundle, Dye).
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local D = require(Shared:WaitForChild("RedPackData"))
local UI = require(script.Parent:WaitForChild("UI"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local Pack = require(script.Parent:WaitForChild("PackKit"))
local TopRow = require(script.Parent:WaitForChild("TopRow"))

local RedPackClient = {}

local player = Players.LocalPlayer
local RED, GREEN = Color3.fromRGB(255, 62, 50), Color3.fromRGB(110, 255, 150)
local FAR = 220
local touch = UI.isTouch
local runs: { [string]: any } = {}
local title: any = nil
local quiet = 0

local function say(words: string, color: Color3, stay: number)
	title.Text, title.TextColor3 = words, color
	Pack.hop(title)
	quiet = os.clock() + stay
end

local function piece(r: any, n: any, i: number): BasePart
	local name = if n.red then "Dye" elseif n.last then "Bundle" elseif i % 2 == 0 then "Note1" else "Note2"
	local box = ReplicatedStorage:FindFirstChild("HandKit")
	local from = box and box:FindFirstChild(name)
	local p: any
	if from then
		p = from:Clone()
		p.Size *= if n.red then 1.3 elseif n.last then 1.5 else 1
	else
		p = Instance.new("Part")
		p.Size = Vector3.new(2, 0.3, 1)
		p.Color = if n.red then RED else Color3.fromRGB(118, 150, 104)
	end
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Parent = r.folder
	if n.red or n.last then
		local l = Instance.new("PointLight")
		l.Color, l.Range, l.Brightness, l.Shadows = if n.red then RED else Color3.fromRGB(255, 220, 130), 9, 2, false
		l.Parent = p
	end
	return p
end

local params = RaycastParams.new()
params.RespectCanCollide = true
local function ground(at: Vector3, was: number): number
	local hit = workspace:Raycast(Vector3.new(at.X, was + 5, at.Z), Vector3.new(0, -14, 0), params)
	return if hit then hit.Position.Y else was
end

local function stop(r: any)
	runs[r.id] = nil
	r.folder:Destroy()
end

local function frame()
	title.Visible = os.clock() < quiet
	local eye = workspace.CurrentCamera.CFrame.Position
	for _, r in runs do
		local t = workspace:GetServerTimeNow() - r.t0
		if t > r.plan.ends + 1 then
			stop(r)
			continue
		end
		if (eye - r.at).Magnitude > FAR then
			continue
		end
		for i, n in r.plan.notes do
			local v = r.things[i]
			if r.gone[i] then
				continue
			end
			local kick = r.kicks[i]
			local x, z, high = D.at(r.plan, n, t)
			if kick then
				local k = math.min(1, (os.clock() - kick.t0) / 0.3)
				x, z, high = kick.x0 + (kick.x - kick.x0) * k, kick.z0 + (kick.z - kick.z0) * k, 3 * math.sin(math.pi * k)
			end
			if not x then
				if v then
					v.p:Destroy()
					r.things[i], r.gone[i] = nil, true
				end
				continue
			end
			if not v then
				v = { p = piece(r, n, i), y = r.at.Y, seen = 0 }
				r.things[i] = v
				if r.mine then
					Audio.play(if n.red then "RobRedOut" elseif n.last then "RedPackLast" else "RobNoteOut", if n.last then 1 else 0.6)
					if n.last then
						say("THE BIG BUNDLE! GET IT", GREEN, 2)
					end
				end
			end
			local where = D.world(r.at, r.face, x, 0, z :: number)
			if os.clock() > v.seen then -- (the ground under it: a few times a second)
				v.seen = os.clock() + 0.25
				v.y = ground(where, v.y)
			end
			local y = (v.y - r.at.Y) * math.min(1, (t - n.t) / D.Air)
			local flat = high == 0
			local wave = if flat then 0.1 * math.sin(t * 7 + i) else 0
			local at = Vector3.new(where.X, r.at.Y + y + (high :: number) + 0.3 + wave, where.Z)
			local tick = r.ticks[i]
			if tick then -- (it jumps and grows while it ticks)
				at += Vector3.new(0, math.abs(math.sin((os.clock() - tick) * 20)) * 0.6, 0)
			end
			v.p.CFrame = CFrame.new(at) * CFrame.Angles(if flat then wave else t * 6 + i, i * 1.7 + (if flat then t * 0.4 else t * 4), 0)
			if r.mine and tick and os.clock() > v.beep then
				v.beep = os.clock() + 0.13
				Audio.play("RobTick", 0.9, 1.5)
			end
		end
	end
end

local function told(m: any)
	if m.kind == "start" then
		if runs[m.id] then
			stop(runs[m.id])
		end
		local folder = Instance.new("Folder")
		folder.Name = "RedPack"
		folder.Parent = workspace.CurrentCamera
		local mine = m.by == player.UserId
		runs[m.id] = { id = m.id, plan = D.plan(m.seed, m.loud), t0 = m.t0, at = m.at, face = m.face, mine = mine, folder = folder, things = {}, gone = {}, ticks = {}, kicks = {} }
		if mine then
			Audio.play(if m.loud then "RedPackRip" else "RobStart", 1)
			say("RUN AFTER THE MONEY! NOT THE RED PACKS", GREEN, 3)
		end
		return
	elseif m.kind == "painted" then
		Audio.play("RobRed", 1)
		say("PAINT! THE REST IS WORTH LESS", RED, 2)
		return
	end
	local r = runs[m.id]
	if not r then
		return
	end
	local v = m.i and r.things[m.i]
	if m.kind == "took" then
		r.gone[m.i] = true
		if v then
			v.p:Destroy()
		end
		if r.mine then
			Audio.play("RobNote", 0.9, 1 + 0.04 * math.min(m.n, 12))
			if type(m.sum) == "number" then -- (his already: it counts up with every bundle)
				say("+" .. UI.formatCash(m.sum), Pack.MONEY, 1.2)
			end
		end
	elseif m.kind == "tick" then
		r.ticks[m.i] = os.clock()
		if v then
			v.beep = 0
		end
		if r.mine then
			say("IT TICKS! RUN OR KICK IT AWAY", RED, 1)
		end
	elseif m.kind == "kick" then
		local n = r.plan.notes[m.i]
		r.kicks[m.i] = { t0 = os.clock(), x0 = n.x, z0 = n.z, x = m.x, z = m.z }
		Audio.play("RedPackKick", 1, nil, v and v.p)
	elseif m.kind == "burst" then
		r.gone[m.i] = true
		if v then
			local p = v.p
			Audio.play("RedPackBurst", 1, nil, p)
			local e = Instance.new("ParticleEmitter")
			e.Texture = "rbxasset://textures/particles/smoke_main.dds"
			e.Color, e.Rate, e.Lifetime, e.Speed, e.SpreadAngle = ColorSequence.new(Color3.fromRGB(214, 30, 34)), 0, NumberRange.new(0.5, 0.9), NumberRange.new(8, 16), Vector2.new(180, 180)
			e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 4) })
			e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) })
			e.Drag, e.Parent = 5, p
			e:Emit(22)
			p.Transparency = 1
			task.delay(1, p.Destroy, p)
		end
	elseif m.kind == "end" then
		if r.mine then
			Audio.play("RedPackEnd", 0.7)
		end
		stop(r)
	end
end

function RedPackClient.init()
	if Config.activeMap() ~= "Yangon" or not Config.Robberies.RedPack then
		return
	end
	local push = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("RedPackPush", 30)
	if not push then
		return
	end
	local box = Pack.scaled({ Name = "RedPackTitle", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.23), Size = UDim2.fromOffset(if touch then 460 else 1000, if touch then 34 else 60), ZIndex = 3, Parent = UI.screen() })
	title = Pack.text("", if touch then 21 else 40, if touch then 4 else 7, { Name = "Title", ZIndex = 20, Visible = false, Parent = box })
	TopRow.add("Title", box, title)
	local event = push :: RemoteEvent
	event.OnClientEvent:Connect(told)
	RunService.Heartbeat:Connect(frame)
end

return RedPackClient
