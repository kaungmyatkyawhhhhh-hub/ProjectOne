--!strict
--[[
	FreezeCount (client, 27 Dec 2026): how often does the picture stand still on a REAL phone while driving fast?
	Studio can't tell: there the server, the editor and the game share one program (39 to 57 slow frames for one and the same
	drive). So every player's own phone counts, and the server puts it into Roblox's statistics (server/Track, event "Freezes").
	A freeze = a tenth of a second or more without a new picture. Counted only while driving over FAST; an app that was away
	(more than 5 s) is not a freeze. First report after 1 minute of fast driving, then one every 3, at most 6 a visit.
	The third number says whether freezes come together with new map pieces: more than twice as often as any other picture.
	(Pieces that arrive in nearly EVERY picture prove nothing: that mistake was made on 27 Dec with the road boxes.)
	Costs two reads and a few sums a picture. Off switch: FREEZE_COUNT = false. To read one phone at once: F9 (on a phone type
	/console in the chat), the lines that begin with [Freezes].
]]
local FREEZE_COUNT = true
if not FREEZE_COUNT then
	return
end

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")

local FAST = 60 -- studs a second
local FREEZE = 0.1 -- seconds
local PIECES = 20 -- so many new things since the last picture = the map is arriving

local remotes = ReplicatedStorage:WaitForChild("Remotes", 120)
local push: any = remotes and remotes:WaitForChild("TrackPush", 120)
if not push then
	return
end
task.wait(15) -- (the main script loads the car first, in its own order)
local Driving = require(script.Parent:WaitForChild("Driving")) :: any
local LowEnd = require(script.Parent:WaitForChild("LowEnd")) :: any

local fast = false
local seconds, pictures, freezes, worst = 0, 0, 0, 0
local withMap, freezesWithMap = 0, 0
local last, things = os.clock(), Stats.InstanceCount

RunService.PreRender:Connect(function()
	local now, n = os.clock(), Stats.InstanceCount
	local gap, map = now - last, n - things >= PIECES
	last, things = now, n
	if not fast or gap > 5 then
		return
	end
	seconds += gap
	pictures += 1
	withMap += if map then 1 else 0
	if gap >= FREEZE then
		freezes += 1
		freezesWithMap += if map then 1 else 0
		worst = math.max(worst, gap)
	end
end)

local need, sent = 60, 0
while sent < 6 do
	task.wait(0.25)
	fast = Driving.isDriving() and math.abs(Driving.getSpeed()) > FAST
	if seconds >= need then
		local fps, perMinute = pictures / seconds, freezes / seconds * 60
		local shareAll, share = withMap / pictures, if freezes > 0 then freezesWithMap / freezes else 0
		local why = if freezes == 0 then "none" elseif share > 0.5 and share > 2 * shareAll then "map" else "other"
		print(string.format("[Freezes] %.0f s of fast driving: %.0f pictures a second, %d freezes (%.1f a minute), longest %.2f s; new map pieces in %.0f%% of the freezes, in %.0f%% of all pictures",
			seconds, fps, freezes, perMinute, worst, share * 100, shareAll * 100))
		push:FireServer("freezes", perMinute, fps, why)
		-- (28 Dec) what the game takes on this device: Studio can't tell, and a phone with 2 GB free is closed at about 1,300 to 2,000
		local memory = Stats:GetTotalMemoryUsageMb()
		print(string.format("[Freezes] the game uses %.0f MB, picture quality %s", memory, LowEnd.level()))
		push:FireServer("memory", memory, fps, LowEnd.level())
		seconds, pictures, freezes, worst, withMap, freezesWithMap = 0, 0, 0, 0, 0, 0
		need = 180
		sent += 1
	end
end
