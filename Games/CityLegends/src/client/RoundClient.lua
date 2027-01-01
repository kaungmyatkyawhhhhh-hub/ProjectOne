--[[
	RoundClient (27 Dec 2026): always a next thing to do (server/Round.lua; vault "City Legends/2026-12-27 Start of the
	round - flow.md").
	  * out of the prison without a first car (attribute PickCar): the pick of three opens by itself
	  * a new civilian's first drive is over, out of the prison in your car, or a bag paid and its NEXT not tapped: the way
	    to the next open robbery and one band of words (he can take a job instead: it comes once). A new player gets the
	    nearest cash machine; for the others the bank and the museum count double their way
	  * the police side picked: one band and the big arrow to the first patrol point (the point itself: server/Jobs.lua)
	  * quiet: with a bag, on a delivery or in a race, with a window open, for the police, and when you set your own pin
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local UI = require(script.Parent:WaitForChild("UI"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local Pack = require(script.Parent:WaitForChild("PackKit"))
local TopRow = require(script.Parent:WaitForChild("TopRow"))
local Driving = require(script.Parent:WaitForChild("Driving"))
local OnFoot = require(script.Parent:WaitForChild("OnFoot"))
local Activities = require(script.Parent:WaitForChild("Activities"))
local Minimap = require(script.Parent:WaitForChild("Minimap"))
local RobClient = require(script.Parent:WaitForChild("RobClient"))
local SidePage = require(script.Parent:WaitForChild("SidePage"))
local JailClient = require(script.Parent:WaitForChild("JailClient"))

local RoundClient = {}
local player = Players.LocalPlayer

local IN_CAR = 2 -- s in the car before the first word (the WANTED banner goes first)
local CARD = 11 -- s the pay card stays with its NEXT (client/RobCards)
local AGAIN = 40 -- s after he drove past one without robbing it
local BIG = 2 -- how much further the bank and the museum count
local WORDS = { bank = "ROB THE BANK", gems = "ROB THE MUSEUM" }

local due, notBefore = false, 0
local inCar, pickAt = 0, 0 -- seconds in the car; seconds the car pick is wanted
local picking = false
local patrol = false -- the police side was picked, its first word is due
local newHere = false -- his first drive was in this visit
local quietFor = 0 -- s left of the clean first drive (UI.setNewDriver)
local QUIET = 240 -- (at most: somebody who only drives around gets his buttons too)

local function again(seconds: number)
	due, notBefore = true, os.clock() + seconds
end

local function free(): boolean
	for _, a in { "Lockup", "Loot", "Officer", "PickCar", "Guide" } do
		if player:GetAttribute(a) then
			return false
		end
	end
	return not (UI.modalOpen or Pack.isUp() or UI.firstDrive or Activities.getTarget() or Activities.guideTo)
end

local function say(words: string, small: string, color: string)
	TopRow.add("Band", Pack.band(UI.screen(), words, small, color, if UI.isTouch then 0.365 else 0.285, 2.4))
	SidePage.sound("RoundGoal", 0.6, function()
		Audio.ui("Tab", 1.26)
	end)
end

local function goal()
	if Minimap.getWaypoint() then
		due = false -- (NEXT was tapped, or he has a pin of his own)
		return
	end
	local place = RobClient.next(if newHere then math.huge else BIG, function(why: string)
		if why == "there" then
			again(AGAIN)
		end
	end)
	if not place then
		again(15) -- (all robbed a moment ago)
		return
	end
	due = false
	say(WORDS[place.id] or "ROB THE ATM", place.name, "green")
end

local function firstPatrol()
	local pin = Minimap.getWaypoint()
	if not pin or UI.modalOpen or Pack.isUp() then
		return
	end
	patrol = false
	say("CITY POLICE", "Stop at the patrol point for the radar", "blue")
	Activities.guideTo = pin
	while Minimap.getWaypoint() == pin and Activities.guideTo == pin and player:GetAttribute("Officer") do
		task.wait(0.5)
	end
	if Activities.guideTo == pin then
		Activities.guideTo = nil
	end
end

local function tick(dt: number, MainMenu: any)
	inCar = if Driving.isDriving() and Driving.loadHold ~= true then inCar + dt else 0
	-- the first car
	if player:GetAttribute("PickCar") and not player:GetAttribute("Lockup") then
		pickAt += dt -- (2.5 s: first he sees that he is out, on his own feet)
		if pickAt >= 2.5 and not UI.modalOpen and not MainMenu.isOpen() and (OnFoot.active or Driving.isDriving()) then
			picking = true
			if newHere and quietFor == 0 then
				quietFor = QUIET
				UI.setNewDriver(true)
			end
			UI.fade(false, 0.3) -- (black since the way out: JailClient waits for a car)
			MainMenu.open(false)
			MainMenu.show("CLAIM")
		end
		return
	end
	pickAt = 0
	if picking and player:GetAttribute("Lockup") then
		MainMenu.close() -- (caught with the pick still open)
	end
	picking = false
	if quietFor > 0 then
		quietFor -= dt
		if quietFor <= 0 or player:GetAttribute("Loot") or player:GetAttribute("Lockup") or player:GetAttribute("Officer") or (player:GetAttribute("Wanted") or 0) :: number > 0 then
			quietFor = -1 -- (once in a visit)
			UI.setNewDriver(false)
		end
	end
	if due and os.clock() >= notBefore and inCar >= IN_CAR and free() then
		goal()
	elseif patrol and inCar >= IN_CAR and player:GetAttribute("Officer") then
		task.spawn(firstPatrol)
	end
end

function RoundClient.init()
	if not (Config.SideStart and Config.activeMap() == "Yangon") then
		return
	end
	local MainMenu = require(script.Parent:WaitForChild("MainMenu")) :: any
	local function guide()
		if player:GetAttribute("Guide") then
			newHere = true
			if Config.FirstCell and player:GetAttribute("Guide") == 1 and MainMenu.isOpen() then
				JailClient.getReady()
			end
		elseif newHere then
			again(CARD) -- (the first pay's card goes first)
		end
	end
	player:GetAttributeChangedSignal("Guide"):Connect(guide)
	guide()
	player:GetAttributeChangedSignal("Lockup"):Connect(function()
		if not player:GetAttribute("Lockup") then
			again(0)
		end
	end)
	player:GetAttributeChangedSignal("Side"):Connect(function()
		patrol = player:GetAttribute("Side") == "police"
	end)
	RobClient.onPaid = function()
		again(CARD)
	end
	task.spawn(function()
		while true do
			local dt = task.wait(0.5)
			local ok, err = pcall(tick, dt, MainMenu)
			if not ok then
				warn("[CityLegends] Round:", err)
				task.wait(5)
			end
		end
	end)
end

return RoundClient
