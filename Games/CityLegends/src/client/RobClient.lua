--[[
	RobClient (26 Dec 2026): the robberies on this player's screen (server/Rob.lua decides; the LOOT tile is BankClient's).
	  * the hand games (client/HandGames), what a crash or a police hit took out of the bag, the shutter that caught you
	  * the pay card at the drop-off, line by line, with the next open robbery on its button: one tap sets the way there
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local CD = require(Shared:WaitForChild("CrimeData"))
local RD = require(Shared:WaitForChild("RobData"))
local UI = require(script.Parent:WaitForChild("UI"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local SoundPlay = require(script.Parent:WaitForChild("SoundPlay")) -- (silent while an event of the bank is off)
local Activities = require(script.Parent:WaitForChild("Activities"))
local Minimap = require(script.Parent:WaitForChild("Minimap"))
local RobCards = require(script.Parent:WaitForChild("RobCards"))
local HandGames = require(script.Parent:WaitForChild("HandGames"))

local RobClient = {}

local player = Players.LocalPlayer
local call: RemoteFunction

local function flat(a: Vector3, b: Vector3): number
	return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
end

---------------------------------------------------------------------
-- the way to the next one: the pin on the map and the arrow, until you are there
---------------------------------------------------------------------
local going: Vector3? = nil
local function goTo(pos: Vector3, closed: string)
	going = pos
	Minimap.setWaypoint(pos, true)
	task.spawn(function()
		while going == pos do
			local here = workspace.CurrentCamera.CFrame.Position
			-- (another pin on the map, or none: he goes somewhere else)
			if Minimap.getWaypoint() ~= pos or player:GetAttribute("Loot") or player:GetAttribute("Lockup") or workspace:GetAttribute(closed) or flat(here, pos) < 70 then
				break
			end
			-- (a delivery or a car job has the arrow for itself)
			if Activities.guideTo == nil and not Activities.getTarget() then
				Activities.guideTo = pos
			end
			task.wait(0.5)
		end
		if Activities.guideTo == pos then
			Activities.guideTo = nil
		end
		if going == pos then
			going = nil
			if Minimap.getWaypoint() == pos then
				Minimap.setWaypoint(nil)
			end
		end
	end)
end

-- the nearest place that is open
local function nextPlace(): { name: string, pos: Vector3, id: string }?
	local here = workspace.CurrentCamera.CFrame.Position
	local best, bestD = nil, math.huge
	for _, list in { CD.Atms, CD.Places } do
		for _, p in list :: { any } do
			local d = flat(here, p.pos)
			if d < bestD and not workspace:GetAttribute("Rob_" .. p.id) then
				best, bestD = p, d
			end
		end
	end
	return best
end

function RobClient.paid(cash: number, lines: any)
	local rows = { { "The bag", lines.bag } }
	if lines.crash > 0 then
		table.insert(rows, { "Crashes", -lines.crash })
	end
	if lines.shot > 0 then
		table.insert(rows, { "Police hits", -lines.shot })
	end
	if lines.late > 0 then
		table.insert(rows, { "Too slow", -lines.late })
	end
	if lines.extra > 0 then
		table.insert(rows, { "Streak x" .. string.format("%.1f", RD.Streak[math.min(lines.streak, #RD.Streak)]), lines.extra })
	end
	if (lines.limit or 0) > 0 then
		table.insert(rows, { "Enough for this hour", -lines.limit })
	end
	local place = nextPlace()
	local step = nil
	if place then
		local mult = if lines.ends then RD.Streak[math.min(lines.streak + 1, #RD.Streak)] else 1
		step = {
			words = (if mult > 1 then string.format("NEXT x%.1f: ", mult) else "NEXT: ") .. (if string.sub(place.id, 1, 3) == "atm" then "ATM, " else "") .. place.name,
			go = function()
				goTo(place.pos, "Rob_" .. place.id)
			end,
		}
	end
	RobCards.pay("BAG DELIVERED", rows, cash, step)
end

local function onPush(m: any)
	if type(m) ~= "table" then
		return
	end
	if m.kind == "lock" then
		HandGames.start(m, call)
	elseif m.kind == "unlock" then
		HandGames.stop(m.done)
	elseif m.kind == "lose" then
		UI.toast("-" .. UI.formatCash(m.amount) .. (if m.why == "shot" then " · hit by the police" else " · crash"), Config.Theme.Danger)
		Audio.play("thud", 0.4, 0.8)
	elseif m.kind == "camera" then
		UI.popup("+" .. m.seconds .. " SECONDS", 0, Config.Theme.Money)
	elseif m.kind == "noroom" then
		UI.toast("No room for a car here", Config.Theme.Warning)
	elseif m.kind == "locked" then
		Audio.ui("Error")
		UI.toast("Too late: the shutter is down and the bag is gone", Config.Theme.Danger)
	end
end

function RobClient.init()
	if Config.activeMap() ~= "Yangon" then
		return
	end
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	call = remotes:WaitForChild("RobCall", 30) :: RemoteFunction
	local push = remotes:WaitForChild("RobPush", 30) :: RemoteEvent
	-- out of the building before the shutter, with something in the bag
	player:GetAttributeChangedSignal("Trapped"):Connect(function()
		task.wait(0.15)
		if not player:GetAttribute("Trapped") and ((player:GetAttribute("Loot") :: number?) or 0) > 0 then
			Audio.play("RobAway", 0.8)
		end
	end)
	if call and push then
		push.OnClientEvent:Connect(onPush)
	end
	-- a shutter comes down (server/Rob makes it solid at that moment): its own sound, at the door
	local known = setmetatable({}, { __mode = "k" }) :: { [Instance]: boolean }
	local function listen(d: Instance)
		if d:IsA("BasePart") and string.sub(d.Name, 1, 11) == "RobShutter_" and not known[d] then
			known[d] = true
			d:GetPropertyChangedSignal("CanCollide"):Connect(function()
				if d.CanCollide then
					SoundPlay.play("Shutter", 1, 1, d)
				end
			end)
		end
	end
	workspace.ChildAdded:Connect(listen)
	for _, d in workspace:GetChildren() do
		listen(d)
	end
end

return RobClient
