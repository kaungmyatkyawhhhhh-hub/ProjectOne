--!strict
--[[
	FireLadder (client, 2 Jan 2027): every ladder truck near you raises its ladder when the server says so (the car's attributes Ladder = aim,
	LadderGo, LadderAt: server/Work.lua), slowly, and folds it again. Only the drawn body moves, on this client: no collision, no ray hits it, the
	car's real parts and weight stay as they are. Who joins late sees it where it is, by the clock. Nothing runs while every ladder is packed.
	Sounds: Config.Sounds.LadderLegs, LadderRise (a loop), LadderStop. Silent until real recordings are chosen.
]]
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Pose = require(Shared:WaitForChild("LadderPose"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local LowEnd = require(script.Parent:WaitForChild("LowEnd")) :: any

local FireLadder = {}
local FAR = 500 -- studs: farther away it moves in steps

-- packed middles of two parts on the model (metres): they tell where the model's 0 lies in the car and how big it is
local A, B = Vector3.new(-0.0600, 2.2170, 2.4165), Vector3.new(0.0000, 3.1997, -3.8528) -- Turntable, Basket

type Rig = { skin: Instance, root: BasePart, zero: Vector3, k: number, parts: { [string]: { weld: Weld, rest: CFrame } } }
type Truck = { rig: Rig?, lookAt: number, p: number, next: number, loop: Sound?, was: number }
local trucks: { [Model]: Truck } = {}

-- the body it wears now: its moving parts go from their fixed welds to welds we can turn
local function rigOf(model: Model): Rig?
	local skin, root = model:FindFirstChild("Skin"), model.PrimaryPart
	if not skin or not root then
		return nil
	end
	local got: { [string]: BasePart } = {}
	local n = 0
	for _, d in skin:GetDescendants() do
		local src = d:GetAttribute("SrcName")
		if d:IsA("BasePart") and type(src) == "string" and Pose.RIG[src] then
			got[src] = d
			n += 1
		end
	end
	local a, b = got.Turntable, got.Basket
	if n ~= 17 or not a or not b then
		return nil
	end
	local pa, pb = root.CFrame:PointToObjectSpace(a.Position), root.CFrame:PointToObjectSpace(b.Position)
	local k = (pb - pa).Magnitude / (B - A).Magnitude
	-- (the cage must lie in front: a body that came out another way is left alone)
	if ((pb - pa) - (B - A) * k).Magnitude > 0.3 then
		return nil
	end
	local rig: Rig = { skin = skin, root = root, zero = pa - A * k, k = k, parts = {} }
	for name, d in got do
		for _, w in d:GetChildren() do
			if w:IsA("WeldConstraint") or w:IsA("Weld") then
				w:Destroy()
			end
		end
		local weld = Instance.new("Weld")
		weld.Name = "Rig"
		weld.Part0, weld.Part1 = root, d
		weld.C0 = root.CFrame:ToObjectSpace(d.CFrame)
		weld.Parent = d
		rig.parts[name] = { weld = weld, rest = weld.C0 }
	end
	return rig
end

local function put(rig: Rig, p: number, aim: Vector3)
	for name, m in Pose.moves(p, aim) do
		local r = rig.parts[name]
		if r then
			r.weld.C0 = CFrame.new(rig.zero + m.Position * rig.k) * m.Rotation * CFrame.new(-rig.zero) * r.rest
		end
	end
end

local function sound(root: BasePart, key: string, loop: boolean): Sound?
	local id = Audio.pickCustom(key)
	if not id then
		return nil
	end
	local s = Instance.new("Sound")
	s.Name, s.SoundId, s.Looped, s.Volume = key, id, loop, 0.5
	s.PlaybackSpeed = 0.95 + math.random() * 0.1
	s.RollOffMinDistance, s.RollOffMaxDistance = 20, 260
	s.Parent = root
	s:Play()
	if not loop then
		game:GetService("Debris"):AddItem(s, 8)
	end
	return s
end
local function hush(t: Truck)
	if t.loop then
		t.loop:Destroy()
		t.loop = nil
	end
end

-- true while one of them moves near you
function FireLadder.step(): boolean
	local folder = workspace:FindFirstChild("PlayerCars")
	local eye, clock, now = workspace.CurrentCamera.CFrame.Position, os.clock(), workspace:GetServerTimeNow()
	local busy = false
	for _, m in if folder then folder:GetChildren() else {} do
		local aim = m:GetAttribute("Ladder")
		local t = trucks[m :: any]
		if not m:IsA("Model") or (not t and typeof(aim) ~= "Vector3") then
			continue
		end
		if not t then
			t = { rig = nil, lookAt = 0, p = 0, next = 0, loop = nil, was = 0 }
			trucks[m] = t
		end
		local rig = t.rig
		-- (a new body, after a reset or another look: again)
		if not rig or rig.skin.Parent ~= m or m:FindFirstChild("Skin") ~= rig.skin or rig.root ~= m.PrimaryPart then
			rig, t.rig = nil, nil
			if clock >= t.lookAt then
				t.lookAt = clock + 1
				rig = rigOf(m)
				t.rig, t.p = rig, -1
			end
		end
		if not rig then
			hush(t)
			continue
		end
		local p = if typeof(aim) == "Vector3" then Pose.progress(m:GetAttribute("LadderGo"), m:GetAttribute("LadderAt"), now) else 0
		local near = (rig.root.Position - eye).Magnitude < FAR
		local moving = p > 0 and p < 1
		if p ~= t.p and (near or not moving or clock >= t.next) then
			t.next = clock + 0.5
			put(rig, p, if typeof(aim) == "Vector3" then aim else Vector3.zero)
			if near then
				if t.p <= 0 and p > 0 and p < 0.1 then
					sound(rig.root, "LadderLegs", false)
				elseif not moving and t.p > 0 then
					sound(rig.root, "LadderStop", false)
				end
			end
			t.p = p
		end
		if near and moving then
			busy = true
			if not t.loop then
				t.loop = sound(rig.root, "LadderRise", true)
			end
		else
			hush(t)
		end
		if typeof(aim) ~= "Vector3" then
			trucks[m] = nil -- (packed again; its welds stay, they hold as the old ones did)
		end
	end
	for m, t in trucks do
		if m.Parent == nil then
			hush(t)
			trucks[m] = nil
		end
	end
	return busy
end

function FireLadder.init()
	task.spawn(function()
		while true do
			local ok, busy = pcall(FireLadder.step)
			if not ok then
				warn("[CityLegends] FireLadder:", busy)
				task.wait(5)
			elseif busy then
				task.wait(if LowEnd.on then 1 / 15 else 1 / 40)
			else
				task.wait(0.4)
			end
		end
	end)
end

return FireLadder
