--[[
	CrimeClient (24 Dec 2026; see server/Crime.lua): the crime messages (the jail: client/JailClient.lua).
	  * CrimeEvent: atm (you), alarm, robbery (police players: where to go)
	The catch bar, police lights and sirens are in client/Police.lua.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Strings = require(Shared:WaitForChild("Strings")) :: any
local UI = require(script.Parent:WaitForChild("UI"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local SoundPlay = require(script.Parent:WaitForChild("SoundPlay")) -- (silent while an event of the bank is off)
local Minimap = require(script.Parent:WaitForChild("Minimap"))
local RobClient = require(script.Parent:WaitForChild("RobClient"))
local JailClient = require(script.Parent:WaitForChild("JailClient"))
local StreetLife = require(script.Parent:WaitForChild("YangonStreetLife"))

local Theme = Config.Theme

local CrimeClient = {}

local function onEvent(info: any)
	if type(info) ~= "table" then
		return
	end
	if info.kind == "atm" then
		-- (1 Jan 2027) it is in his cash already: the sum once, and then the way to the next one (client/RoundClient)
		local sum = tonumber(info.amount) or 0
		if sum > 0 then
			UI.popup(if info.quiet then "NO ALARM" else "ATM EMPTY", sum, Theme.Money)
			Audio.cutUp(2, "CASH")
			if RobClient.onPaid then
				RobClient.onPaid()
			end
		end
	elseif info.kind == "alarm" then
		-- (26 Dec) an ATM's alarm: the people near it run
		if typeof(info.pos) == "Vector3" and (workspace.CurrentCamera.CFrame.Position - info.pos).Magnitude < 300 then
			pcall(StreetLife.scare, info.pos, 90, Vector3.xAxis)
		end
	elseif info.kind == "stalled" then
		-- (2 Jan 2027, server/Crime) the police stayed close behind a wanted car: its engine died
		Audio.play("EngineDies", 0.9)
		UI.toast(Strings.get(if info.mine then "gun.stalled" else "gun.stalledCop"), if info.mine then Theme.Danger else Theme.Money)
	elseif info.kind == "seen" then
		-- (1 Jan 2027, server/Heat) a street camera caught a robber: police players hear where
		UI.toast("CAMERA: " .. tostring(info.name) .. " is on this road", Theme.Warning)
		SoundPlay.play("Spotted", 0.7)
		if typeof(info.pos) == "Vector3" then
			Minimap.setWaypoint(info.pos, true)
		end
	elseif info.kind == "robbery" then
		UI.toast("ROBBERY: " .. tostring(info.name), Theme.Danger)
		if not SoundPlay.play("Spotted", 1) then -- (the police radio)
			Audio.play("CameraFlash", 0.4)
		end
		if typeof(info.pos) == "Vector3" then
			Minimap.setWaypoint(info.pos, true)
		end
	end
end

function CrimeClient.init()
	if Config.activeMap() ~= "Yangon" then
		return
	end
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	local event = remotes:WaitForChild("CrimeEvent", 20) :: RemoteEvent
	event.OnClientEvent:Connect(onEvent)
	JailClient.init()
end

return CrimeClient
