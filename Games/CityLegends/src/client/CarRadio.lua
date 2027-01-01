--!strict
--[[
	CarRadio (client, 1 Jan 2027): plays every near car's radio from the car itself. The station is the car's attribute Radio
	(server/CarRadio), the song and its spot come from the server's clock (shared/RadioData): everybody hears the same.
	In your own car it is clear and always as loud; from outside it comes through the doors (less treble) and fades with
	the way. It plays on when you get out. A bouncing car (attribute Hop) plays its own song, out loud, until it stops.
	  CarRadio.start(base, group)   base = volume, group = the SoundGroup of the music slider (client/Audio)
	  CarRadio.station()            your car's station, 0 = off; the last one you chose when you have no car
	  CarRadio.sound()              the Sound of your own car's radio now (client/CarScreens draws its bars)
]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RadioData = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("RadioData"))

local CarRadio = {}
local FAR, MOST = 150, 3 -- studs; how many cars at once (the nearest)
local INSIDE = 45 -- studs: no fading nearer than this in your own car (the camera hangs behind it)
local player = Players.LocalPlayer
type Set = { sound: Sound, eq: EqualizerSoundEffect, id: number, hop: any, own: boolean? }
local sets: { [Instance]: Set } = {}
local chosen: number? = nil -- (a press shows at once; the server's answer follows)
local chosenAt = 0
CarRadio.driving = nil :: (() -> Instance?)? -- the car you drive or ride in (client/Audio's owner sets it)

local function myCar(): Instance?
	local cars = workspace:FindFirstChild("PlayerCars")
	local now = CarRadio.driving and CarRadio.driving()
	return now or (if cars then cars:FindFirstChild(player.Name) else nil)
end

function CarRadio.station(): number
	if chosen and os.clock() - chosenAt < 1.5 then
		return chosen
	end
	local car = myCar()
	local v = if car then car:GetAttribute("Radio") else player:GetAttribute("Radio")
	return if type(v) == "number" then v else 1
end

function CarRadio.choose(i: number)
	chosen, chosenAt = i, os.clock()
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local remote = if remotes then remotes:FindFirstChild("CarRadio") else nil
	if remote and remote:IsA("RemoteEvent") then
		remote:FireServer(i)
	end
end

function CarRadio.sound(): Sound?
	local car = myCar()
	local set = if car then sets[car] else nil
	return if set then set.sound else nil
end

local function drop(car: Instance)
	local set = sets[car]
	if set then
		sets[car] = nil
		set.sound:Destroy()
	end
end

local function newSet(car: Instance, root: BasePart, group: SoundGroup): Set
	local s = Instance.new("Sound")
	s.Name = "Music"
	s.RollOffMode = Enum.RollOffMode.InverseTapered
	s.RollOffMaxDistance = FAR
	s.SoundGroup = group
	s.Volume = 0
	local eq = Instance.new("EqualizerSoundEffect")
	eq.Parent = s
	s.Parent = root
	local set: Set = { sound = s, eq = eq, id = 0, hop = nil, own = nil }
	sets[car] = set
	return set
end

local function play(set: Set, song: RadioData.Song, at: number, hop: boolean, base: number, own: boolean)
	local s = set.sound
	if set.id ~= song[1] then
		set.id = song[1]
		s:Stop()
		s.SoundId = "rbxassetid://" .. string.format("%d", song[1])
		s.Looped = hop
		s:Play()
	end
	if s.IsLoaded and not hop then
		local long = if s.TimeLength > 0 then s.TimeLength else song[2]
		if at > long - 0.3 then
			if s.IsPlaying then
				s:Stop()
			end
		elseif not s.IsPlaying or math.abs(s.TimePosition - at) > 1.5 then
			if not s.IsPlaying then
				s:Play()
			end
			s.TimePosition = at
		end
	end
	if set.own ~= own then
		set.own = own
		s.RollOffMinDistance = if own then INSIDE else 14
	end
	local open = own or hop
	set.eq.HighGain, set.eq.MidGain = if open then 0 else -16, if open then 0 else -5
	s.Volume = base * RadioData.gain(song) * (if hop then 2.2 elseif own then 1 else 1.5)
end

function CarRadio.start(base: number, group: SoundGroup)
	local cars = workspace:WaitForChild("PlayerCars", 60)
	if not cars then
		return
	end
	cars.ChildRemoved:Connect(function(car)
		sets[car] = nil -- (the Sound went with the car)
	end)
	while true do
		task.wait(0.2)
		local cam = workspace.CurrentCamera
		local here = if cam then cam.CFrame.Position else Vector3.zero
		local mine = if CarRadio.driving then CarRadio.driving() else nil
		local clock = workspace:GetServerTimeNow()
		local near: { { car: Instance, root: BasePart, d: number } } = {}
		for _, car in cars:GetChildren() do
			local root = if car:IsA("Model") then car.PrimaryPart else nil
			local on = car:GetAttribute("Hop") or (car:GetAttribute("Radio") or 0) ~= 0
			if root and on then
				local d = if car == mine then 0 else (root.Position - here).Magnitude
				if d < FAR then
					table.insert(near, { car = car, root = root, d = d })
				end
			end
		end
		table.sort(near, function(a, b)
			return a.d < b.d
		end)
		local keep: { [Instance]: boolean } = {}
		for k = 1, math.min(MOST, #near) do
			local n = near[k]
			keep[n.car] = true
			local hop = n.car:GetAttribute("Hop") ~= nil
			local song, at = RadioData.Hop, 0
			if not hop then
				local s, t = RadioData.now(n.car:GetAttribute("Radio") :: number, clock)
				song, at = s or song, t
			end
			local set = sets[n.car]
			if not set or set.sound.Parent ~= n.root then
				drop(n.car)
				set = newSet(n.car, n.root, group)
			end
			play(set, song, at, hop, base, n.car == mine)
		end
		for car in sets do
			if not keep[car] then
				drop(car)
			end
		end
	end
end

return CarRadio
