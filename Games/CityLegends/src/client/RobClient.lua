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
local Driving = require(script.Parent:WaitForChild("Driving"))

local RobClient = {}

local player = Players.LocalPlayer
local call: RemoteFunction

local function flat(a: Vector3, b: Vector3): number
	return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
end

---------------------------------------------------------------------
-- the way to the next one: the pin on the map and the arrow, until you are there
---------------------------------------------------------------------
-- ended (client/RoundClient): "there" = he came close, or somebody else robbed it; "other" = he went his own way
local going: Vector3? = nil
local function goTo(pos: Vector3, closed: string, ended: ((string) -> ())?)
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
			if ended then
				ended(if workspace:GetAttribute(closed) or flat(workspace.CurrentCamera.CFrame.Position, pos) < 90 then "there" else "other")
			end
		end
	end)
end

RobClient.goTo = goTo -- (1 Jan 2027: the board in the base, client/BaseClient)

-- the nearest place that is open. big: how much further away the bank and the museum count (math.huge: only ATMs)
local function nextPlace(big: number?): { name: string, pos: Vector3, id: string }?
	local here = workspace.CurrentCamera.CFrame.Position
	local best, bestD = nil, math.huge
	for _, list in { CD.Atms, CD.Places } do
		for _, p in list :: { any } do
			local d = flat(here, p.pos) * (if list == CD.Places then big or 1 else 1)
			if d < bestD and not workspace:GetAttribute("Rob_" .. p.id) then
				best, bestD = p, d
			end
		end
	end
	return best
end

-- (27 Dec, Config.Robberies.Jump) the next one NEXT can bring you to: the bank when it is open, else the nearest far one
RobClient.travel = nil :: ((string) -> any)? -- (Main.client: the world map's fast travel)
local function jumpPlace(): { name: string, pos: Vector3, id: string }?
	if not (Config.Robberies.Jump and RobClient.travel and Driving.isDriving()) then
		return nil
	end
	local here = workspace.CurrentCamera.CFrame.Position
	local best, bestD = nil, math.huge
	for _, list in { CD.Atms, CD.Places } do
		for _, p in list :: { any } do
			local d = if p.id == "bank" then 0 else flat(here, p.pos)
			if RD.Jump[p.id] and d < bestD and not workspace:GetAttribute("Rob_" .. p.id) then
				best, bestD = p, d
			end
		end
	end
	return if best and flat(here, best.pos) > RD.JumpFar then best else nil
end

-- (27 Dec, client/RoundClient) the way to the next one without a tap
function RobClient.next(big: number, ended: (string) -> ()): { name: string, id: string }?
	local place = nextPlace(big)
	if place then
		goTo(place.pos, "Rob_" .. place.id, ended)
	end
	return place
end
RobClient.onPaid = nil :: (() -> ())?

function RobClient.paid(cash: number, lines: any)
	if RobClient.onPaid then
		RobClient.onPaid()
	end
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
	if (lines.home or 0) > 0 then
		table.insert(rows, { "Hideout", lines.home })
	end
	if (lines.limit or 0) > 0 then
		table.insert(rows, { "Enough for this hour", -lines.limit })
	end
	local jump = jumpPlace()
	local place = jump or nextPlace()
	if jump then
		task.spawn(RobClient.travel :: any, "near:" .. jump.id) -- (the streets there start to load while he reads the card)
	end
	local step = nil
	if place then
		local mult = if lines.ends then RD.Streak[math.min(lines.streak + 1, #RD.Streak)] else 1
		step = {
			words = (if mult > 1 then string.format("NEXT x%.1f: ", mult) else "NEXT: ") .. (if string.sub(place.id, 1, 3) == "atm" then "ATM, " else "") .. place.name,
			go = function()
				goTo(place.pos, "Rob_" .. place.id)
				if jump then
					task.spawn(UI.fade, true, 0.25)
					Driving.loadHold = true -- (nobody drives on behind the black)
					local r = (RobClient.travel :: any)("rob:" .. jump.id)
					Driving.loadHold = false
					local root = Driving.getRoot()
					-- (refused, or no ground there yet: the way to the nearest one, as before)
					if not (r and r.ok and root and flat(root.Position, place.pos) < RD.JumpFar) then
						UI.fade(false, 0.3)
						if r and not r.ok then
							UI.toast(tostring(r.message), Config.Theme.Warning)
						end
						local other = nextPlace()
						if other and other.id ~= place.id then
							goTo(other.pos, "Rob_" .. other.id)
						end
					end
				end
			end,
		}
	end
	RobCards.pay("BAG DELIVERED", rows, cash, step)
	if lines.full then
		(require(script.Parent:WaitForChild("OffersClient")) :: any).bagFull()
	end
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
