--[[
	CrimeClient (24 Dec 2026; see server/Crime.lua): the crime messages (the jail: client/JailClient.lua).
	  * CrimeEvent: atm (you), alarm, robbery (police players: where to go)
	The catch bar, police lights and sirens are in client/Police.lua.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local UI = require(script.Parent:WaitForChild("UI"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local SoundPlay = require(script.Parent:WaitForChild("SoundPlay")) -- (silent while an event of the bank is off)
local Minimap = require(script.Parent:WaitForChild("Minimap"))
local JailClient = require(script.Parent:WaitForChild("JailClient"))
local StreetLife = require(script.Parent:WaitForChild("YangonStreetLife"))

local Theme = Config.Theme

local CrimeClient = {}

local function onEvent(info: any)
	if type(info) ~= "table" then
		return
	end
	if info.kind == "atm" then
		UI.gotLoot(tonumber(info.amount) or 0)
		if info.quiet then
			UI.popup("NO ALARM", 0, Theme.Money)
		end
		Audio.cutUp(2, "CASH")
	elseif info.kind == "alarm" then
		-- (26 Dec) an ATM's alarm: the people near it run
		if typeof(info.pos) == "Vector3" and (workspace.CurrentCamera.CFrame.Position - info.pos).Magnitude < 300 then
			pcall(StreetLife.scare, info.pos, 90, Vector3.xAxis)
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
