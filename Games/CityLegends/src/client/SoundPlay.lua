--[[
	SoundPlay (client, 26 Dec 2026): plays an event of shared/SoundBank: all its layers at the same moment, each a random
	take, never the same take twice running, never the same pitch twice (owner: "so the same sound never plays exactly the
	same way twice"). One Sound per take, made once and played again and again. Nobody calls it but the sound scripts:
	Audio.play asks here first. Files load when an event is first asked for (today's sound stands in) and in loadAll.
]]

local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local Workspace = game:GetService("Workspace")

local SoundBank = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("SoundBank"))
local LowEnd = require(script.Parent:WaitForChild("LowEnd"))

local SoundPlay = {}

local VOICES, VOICES_LOW = 24, 12
local TAKES_LOW = 2 -- takes per layer a weak phone loads (memory); two are enough to never repeat one
local LOW, HIGH, APART = 0.92, 1.08, 0.02 -- the owner's pitch rule
local BURST, BURST_TIME = 3, 0.1
local EAR, FAR = 200, 0.4 -- studs an event is heard; past this part of it only its first two layers

SoundPlay.bed = nil :: SoundGroup? -- Audio's group for what lies under everything
SoundPlay.onKey = nil :: ((number) -> ())? -- Audio: music and Bed step back for so many seconds

type Voice = { s: any, take: any, layer: any, at: any, key: string, level: string, play: number, ends: number }
local voiceOf: { [any]: Voice } = {} -- take -> its Sound
local playing: { Voice } = {} -- oldest first
local lastTake: { [any]: any } = {} -- layer -> take
local lastPitch: { [string]: number } = {}
local starts: { [string]: { number } } = {} -- event -> when its last BURST plays began
local plays = 0

-- a pitch for the next play of this event (also used for today's sounds that are not in the bank); share: how much of the
-- change, for a sound whose own pitch tells something
function SoundPlay.pitch(key: string, share: number?): number
	local was = lastPitch[key]
	local p
	repeat
		p = LOW + math.random() * (HIGH - LOW)
	until not was or math.abs(p - was) >= APART
	lastPitch[key] = p
	return 1 + (p - 1) * (share or 1)
end

-- the bank has this event and it is switched on
function SoundPlay.has(key: string): boolean
	return SoundBank.get(key) ~= nil
end

-- the bank has recordings for this event, switched on or not
function SoundPlay.inBank(key: string): boolean
	return SoundBank.Events[key] ~= nil
end

-- the take of this event with this id, switched on or not: where to cut it and how loud, for a stand-in
function SoundPlay.cut(key: string, id: string): any
	local event = SoundBank.Events[key]
	for _, layer in if event then event.layers else {} do
		for _, take in layer do
			if id == "rbxassetid://" .. take.id then
				return take
			end
		end
	end
	return nil
end

-- makes and loads the Sounds of an event, `per` takes a layer (nil: all this device should have)
function SoundPlay.load(key: string, per: number?)
	local event = SoundBank.get(key)
	local new = {}
	for _, layer in if event then event.layers else {} do
		for i = 1, math.min(#layer, per or (if LowEnd.on then TAKES_LOW else #layer)) do
			local take = layer[i]
			local v = voiceOf[take]
			if not v or not v.s.Parent then -- (a caller may have destroyed it)
				local s = Instance.new("Sound")
				s.Name = key
				s.SoundId = "rbxassetid://" .. take.id
				if take.to then
					s.PlaybackRegionsEnabled = true
					s.PlaybackRegion = NumberRange.new(take.from or 0, take.to)
				end
				if event.level == "Bed" then
					s.SoundGroup = SoundPlay.bed
				end
				s.Parent = SoundService
				voiceOf[take] = { s = s, take = take, layer = layer, at = nil, key = key, level = event.level, play = 0, ends = 0 }
				table.insert(new, s)
			end
		end
	end
	if #new > 0 then
		task.spawn(function()
			pcall(ContentProvider.PreloadAsync, ContentProvider, new)
		end)
	end
end

-- the whole bank, a little at a time: first one take of every layer, then the rest
function SoundPlay.loadAll()
	for _, per in { 1, false } do
		for key in SoundBank.Events do
			SoundPlay.load(key, per or nil)
			task.wait(0.25)
		end
	end
end

local function silence(v: Voice)
	local i = table.find(playing, v)
	if i then
		table.remove(playing, i)
		v.s:Stop()
	end
	v.play = 0
end

-- the next take of a layer: loaded, not the last one, one that is quiet before one that has to start again
-- own: always the same one (a car keeps its horn)
local function pick(layer: { any }, own: number?): Voice?
	if own then
		local v = voiceOf[layer[(own - 1) % (if LowEnd.on then math.min(TAKES_LOW, #layer) else #layer) + 1]]
		return if v and v.s.Parent and v.s.IsLoaded then v else nil
	end
	local quiet, busy, same = {}, nil :: Voice?, nil :: Voice?
	for _, take in layer do
		local v = voiceOf[take]
		if v and v.s.Parent and v.s.IsLoaded then
			if take == lastTake[layer] then
				same = v
			elseif v.play == 0 then
				table.insert(quiet, v)
			elseif not busy or v.play < busy.play then
				busy = v
			end
		end
	end
	return if #quiet > 0 then quiet[math.random(1, #quiet)] else busy or same
end

-- (a recording cut off in the middle clicks: it fades over its last 40 ms. By its own place, not by the clock: a Sound begins a
-- few hundredths after Play, and a tick of 0.08 s was gone before it was heard, 27 Dec)
local function fade(v: Voice, play: number, to: number?)
	local s = v.s
	while to and v.play == play and s.IsPlaying and s.TimePosition < to - 0.04 * s.PlaybackSpeed do
		task.wait()
	end
	for _ = 1, 3 do
		if v.play ~= play then
			return
		end
		v.s.Volume *= 0.5
		task.wait()
	end
	if v.play == play then
		silence(v)
	end
end

--[[
	volume: how hard, on top of the bank's own (1 = as in the bank); speed: the caller's own pitch, 1 = as recorded.
	where: a part, an attachment or a place; nil or anything else = heard everywhere. own: always this take of each layer.
	true = the bank took it (the Sound of the first layer, or nil: too far, too many, too soon); false = play today's sound.
]]
function SoundPlay.play(key: string, volume: number?, speed: number?, where: any, own: number?): (boolean, any)
	local event = SoundBank.get(key)
	if not event then
		return false, nil
	end
	local now = os.clock()
	for i = #playing, 1, -1 do
		if playing[i].ends <= now then
			playing[i].play = 0
			table.remove(playing, i)
		end
	end
	local pos: Vector3? = nil
	if typeof(where) == "Vector3" then
		pos = where
	elseif where and where:IsA("BasePart") then
		pos = where.Position
	elseif where and where:IsA("Attachment") then
		pos = where.WorldPosition
	end
	local ear, count = event.ear or EAR, #event.layers
	if pos then
		local d = (Workspace.CurrentCamera.CFrame.Position - pos).Magnitude
		count = if d > ear then 0 elseif d > ear * FAR then math.min(count, 2) else count
	end
	if count == 0 then
		return true, nil
	end
	local picked: { Voice } = {}
	for i = 1, count do
		local v = pick(event.layers[i], own)
		if v then
			table.insert(picked, v)
		end
	end
	if #picked < count then
		-- (half an event sounds wrong, a crash that is only glass: today's sound until every layer is in)
		SoundPlay.load(key)
		return false, nil
	end
	local began = starts[key] or table.create(BURST, -1e9)
	if now - began[BURST] < (event.gap or 0) or now - began[1] < BURST_TIME then
		return true, nil
	end

	-- room: the oldest play of this event goes, then (for a Key) the oldest of the others; a small one drops its last layers
	for _, v in picked do
		silence(v)
	end
	local mine, oldest = 0, 0
	local seen = 0
	for _, v in playing do
		if v.key == key and v.play ~= seen then
			seen = v.play
			mine += 1
			oldest = if oldest == 0 then seen else oldest
		end
	end
	for i = #playing, 1, -1 do
		if mine >= (event.max or 3) and playing[i].play == oldest then
			task.spawn(fade, playing[i], oldest)
		end
	end
	local limit = if LowEnd.on then VOICES_LOW else VOICES
	if event.level == "Key" then
		for _, v in table.clone(playing) do
			if #playing + #picked > limit and v.level ~= "Key" then
				silence(v)
			end
		end
	end
	while #playing + #picked > limit do
		table.remove(picked)
		if #picked == 0 then
			return true, nil
		end
	end
	table.remove(began, 1)
	table.insert(began, now)
	starts[key] = began

	plays += 1
	local pitch = (speed or 1) * (if event.tune == true then 1 else SoundPlay.pitch(key, event.tune)) -- (one for all layers: they stay together)
	local loud = (volume or 1) * (event.gain or 1) * 10 ^ ((math.random() * 2 - 1) / 20) -- (1 dB up or down)
	local longest = 0
	for _, v in picked do
		local s, take = v.s, v.take
		s.Volume = (take.volume or 1) * loud
		s.PlaybackSpeed = (take.speed or 1) * pitch
		s.TimePosition = take.from or 0
		if pos then
			local at = v.at
			if not at then
				at = Instance.new("Attachment")
				at.Name = "SoundPlay"
				at.Parent = Workspace.Terrain
				v.at = at
			end
			at.WorldPosition = pos
			s.RollOffMode, s.RollOffMinDistance, s.RollOffMaxDistance = Enum.RollOffMode.InverseTapered, event.near or 10, ear
		end
		local home: Instance = if pos then v.at :: Attachment else SoundService
		if s.Parent ~= home then
			s.Parent = home
		end
		local length = ((take.to or s.TimeLength) - (take.from or 0)) / s.PlaybackSpeed
		longest = math.max(longest, length)
		v.play, v.ends = plays, now + length
		lastTake[v.layer] = take
		table.insert(playing, v)
	end
	for _, v in picked do -- (nothing between them, so they start together)
		v.s:Play()
		if v.take.to then
			task.delay(v.ends - now - 0.04, fade, v, plays, v.take.to)
		end
	end
	if event.level == "Key" and SoundPlay.onKey then
		SoundPlay.onKey(math.min(longest, 4))
	end
	return true, picked[1].s
end

-- (for tests: how many Sounds are at it now)
function SoundPlay.voices(): number
	return #playing
end

return SoundPlay
