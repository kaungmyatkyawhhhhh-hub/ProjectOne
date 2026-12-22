--!strict
-- Music: our own joropo (art/music.py). One file, three loops. Which one plays follows from the match, so nothing has to start or stop it.
local LTD = game:GetService("ReplicatedStorage"):WaitForChild("LTD")
local State, me = LTD:WaitForChild("State"), game:GetService("Players").LocalPlayer
local Boss = require(LTD:WaitForChild("BossScene")) :: any
local Music = { File = "rbxassetid://123603493684423" } :: any
Music.Loops = { home = { 0.4, 46.1143 }, waves = { 46.9143, 108.8498 }, boss = { 109.6498, 160.0498 } }
Music.Volume = { home = 0.24, waves = 0.3, rest = 0.19, boss = 0.36 }
Music.tracks = {} :: any
for name, r in Music.Loops do
	local s = Instance.new("Sound")
	s.Name, s.SoundId, s.Volume, s.Looped = "LTD_music_" .. name, Music.File, 0, true
	s.PlaybackRegionsEnabled, s.PlaybackRegion, s.LoopRegion = true, NumberRange.new(r[1], r[2]), NumberRange.new(r[1], r[2])
	s.Parent = game:GetService("SoundService")
	Music.tracks[name] = s
end
local fought, dip = false, 0
-- the music steps back for a moment (his whistle)
function Music.duck(seconds: number)
	dip = os.clock() + seconds
end
local function want(): (string?, number)
	local p = State:GetAttribute("Phase")
	local boss = State:GetAttribute("Boss") or -1
	if p == "Ready" or p == "Count" then
		fought = false
	elseif boss >= 0 then
		fought = true
	end
	if me:GetAttribute("Gold") == nil or me:GetAttribute("NoMusic") or Boss.Playing or p == "Result" then
		return nil, 0 -- quiet for his entrance and for the win or lose tune
	elseif p == "Ready" or p == "Count" then
		return "home", Music.Volume.home
	elseif boss >= 0 then
		return "boss", Music.Volume.boss
	elseif fought then
		return nil, 0 -- he fell: let it be quiet
	end
	return "waves", if p == "Rest" then Music.Volume.rest else Music.Volume.waves
end
function Music.step(dt: number)
	local name, volume = want()
	if os.clock() < dip then
		volume *= 0.3
	end
	for n, s in Music.tracks do
		local goal = if n == name then volume else 0
		if goal > 0 and not s.IsPlaying and s.IsLoaded then
			s.Volume = if n == "boss" then goal else 0 -- his music starts with a hit, the others fade in
			s.TimePosition = Music.Loops[n][1]
			s:Play()
		end
		local step = dt * (if goal > s.Volume then 0.25 else 0.55)
		s.Volume = if math.abs(goal - s.Volume) <= step then goal else s.Volume + math.sign(goal - s.Volume) * step
		if s.IsPlaying and goal == 0 and s.Volume == 0 then
			s:Stop()
		end
	end
end
return Music
