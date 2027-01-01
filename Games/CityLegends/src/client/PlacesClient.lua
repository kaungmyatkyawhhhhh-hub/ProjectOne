--!strict
--[[
	PlacesClient (client, 1 Jan 2027): one prompt before every shop front with a use (shared/PlaceUses). Food and drink: into your
	hand, three sips or bites, gone. Nothing runs between two prompts. server/Places.lua decides and takes the cash.
]]
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local P = require(Shared:WaitForChild("PlaceUses"))
local Config = require(Shared:WaitForChild("Config")) :: any
local Strings = require(Shared:WaitForChild("Strings")) :: any
local Ask = require(script.Parent:WaitForChild("Ask")) :: any
local UI = require(script.Parent:WaitForChild("UI")) :: any
local Pad = require(script.Parent:WaitForChild("WorkPad")) :: any
local World = require(script.Parent:WaitForChild("WorkWorld")) :: any
local Poses = require(script.Parent:WaitForChild("Poses")) :: any

local Places = {}
local player = Players.LocalPlayer
local DRINK = { Coffee = true, Tea = true, Glass = true }
local USE = { gems = "See the gems", homes = "See the homes", work = "Work here" }
local turn = 0

local function eat(place: any)
	turn += 1
	local mine = turn
	World.hold(place.look)
	for _ = 1, 3 do
		task.wait(1.5)
		if turn ~= mine or player:GetAttribute("WorkJob") and World.busy() then
			return
		end
		Poses.sip(player)
		task.wait(0.3) -- (the sound when it is at his mouth)
		Pad.hit(if DRINK[place.look] then "WorkDrink" else "WorkBite", 0.7)
	end
	task.wait(0.8)
	if turn == mine then
		World.hold(nil)
	end
end

local function press(place: any, call: RemoteFunction, jobs: RemoteFunction?)
	if place.use == "homes" then
		(require(script.Parent:WaitForChild("HousingClient")) :: any).openCatalog()
		return
	elseif place.use == "work" then
		local res = Ask.table(jobs, "take", "cafe")
		if not res or not res.ok then
			Pad.ui("Error")
		end
		return
	end
	if World.busy() then -- (his hands are full)
		return
	end
	local res = Ask.table(call, place.id)
	if not res then
		return
	elseif res.ok and res.price then
		Pad.ui("Cash")
		eat(place)
	elseif res.poor then
		Pad.ui("Error")
		UI.toast(Strings.get("place.poor", UI.formatCash(place.price)))
	end
end

function Places.init()
	if not P.On or Config.activeMap() ~= "Yangon" then
		return
	end
	local call = Ask.remote("PlaceCall") :: RemoteFunction?
	local jobs = Ask.remote("JobCall") :: RemoteFunction?
	if not call then
		return
	end
	local folder = Instance.new("Folder")
	folder.Name = "PlacePrompts"
	local cafe: ProximityPrompt? = nil
	for _, place in P.List do
		local part = Instance.new("Part")
		part.Name, part.Transparency, part.Size = place.id, 1, Vector3.new(0.2, 0.2, 0.2)
		part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = true, false, false, false, false
		part.Position = place.pos + Vector3.new(0, 3.4, 0)
		local p = Instance.new("ProximityPrompt")
		p.ActionText = place.label or USE[place.use]
		p.ObjectText = if place.price then place.name .. "  " .. UI.formatCash(place.price) else place.name
		p.RequiresLineOfSight, p.MaxActivationDistance, p.HoldDuration = false, 8, 0
		p.Parent = part
		p.Triggered:Connect(function()
			press(place, call, jobs)
		end)
		if place.use == "work" then
			cafe = p
		end
		part.Parent = folder
	end
	folder.Parent = workspace
	local function work()
		if cafe then
			cafe.Enabled = player:GetAttribute("WorkJob") ~= "cafe"
		end
	end
	player:GetAttributeChangedSignal("WorkJob"):Connect(work)
	work()
end

return Places
