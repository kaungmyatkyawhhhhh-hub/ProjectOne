-- heard.luau (27 Dec 2026, Studio Play, CLIENT, about 25 s): is every event of the bank really heard, and how late does it begin?
-- Written after two events of the first recording came out silent. No recording needed: Sound.PlaybackLoudness.
-- One line per take: event, layer, take | begins after (ms) | loudest 0..1000 | sounds for / should sound for (s)
-- Bad: loudest under 5, or it sounds for less than half of what it should.
local RS, SS = game:GetService("ReplicatedStorage"), game:GetService("SoundService")
local client = game.Players.LocalPlayer.PlayerScripts:FindFirstChild("Client")
local SP = require(client.SoundPlay)
local Bank = require(RS.Shared.SoundBank)
Bank.force("new")
local names = {}
for name in Bank.Events do table.insert(names, name) SP.load(name) end
table.sort(names)
local mine = {} -- the Sounds this copy of SoundPlay made
local t0 = os.clock()
local function find()
	table.clear(mine)
	for _, root in { SS, workspace.Terrain } do
		for _, s in root:GetDescendants() do
			if s:IsA("Sound") and Bank.Events[s.Name] then mine[s] = true end
		end
	end
end
repeat
	task.wait(0.25) find()
	local n = 0
	for s in mine do if not s.IsLoaded then n += 1 end end
until n == 0 or os.clock() - t0 > 20
local rows, bad = {}, 0
local seen = {}
local function watch(name)
	local at = os.clock()
	SP.play(name, 1, 1)
	local now = {}
	for s in mine do if s.Name == name and s.IsPlaying then now[s] = { first = nil, last = nil, top = 0 } end end
	while os.clock() - at < 1.5 do
		for s, r in now do
			local l = s.PlaybackLoudness
			if l > 3 then
				r.first = r.first or os.clock() - at
				r.last = os.clock() - at
				r.top = math.max(r.top, l)
			end
		end
		task.wait()
	end
	for s, r in now do
		local want = (s.PlaybackRegion.Max - s.PlaybackRegion.Min) / math.max(s.PlaybackSpeed, 0.1)
		want = math.min(want, 1.5)
		local heard = if r.first then r.last - r.first + 0.017 else 0
		local id = name .. s.SoundId
		local wrong = r.top < 5 or heard < want / 2
		if not seen[id] then
			seen[id] = true
			if wrong then bad += 1 end
			table.insert(rows, string.format("%s%-15s %s | %4d ms | %4d | %.2f / %.2f", if wrong then "BAD " else "    ", name, s.SoundId:match("%d+"), (r.first or 9.999) * 1000, r.top, heard, want))
		end
	end
end
local STEP = 5
for round = 1, 2 do
	for i = 1, #names, STEP do
		local left = 0
		for k = i, math.min(i + STEP - 1, #names) do
			left += 1
			task.spawn(function()
				local ok, why = pcall(watch, names[k])
				if not ok then bad += 1 table.insert(rows, "BAD the tool itself: " .. names[k] .. " " .. tostring(why)) end
				left -= 1
			end)
		end
		repeat task.wait() until left == 0
	end
end
Bank.force(nil)
table.sort(rows)
return string.format("%d takes heard, %d BAD, fps about %d\n", #rows, bad, 1 / task.wait()) .. table.concat(rows, "\n")
