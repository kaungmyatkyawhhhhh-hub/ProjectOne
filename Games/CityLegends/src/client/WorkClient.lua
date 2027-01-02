--!strict
--[[
	WorkClient (client, 1 Jan 2027): the hands-on jobs on the player's side (server/Work.lua decides everything): hears WorkPush,
	draws the plate (WorkPad, WorkPads, WorkPads2) and the world (WorkWorld), asks through WorkCall. Nothing runs while he has
	another job. While he drives only one thin line shows, and only at a standstill (client/UI hides the rest).
]]
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Ask = require(script.Parent:WaitForChild("Ask")) :: any
local Strings = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Strings")) :: any
local UI = require(script.Parent:WaitForChild("UI")) :: any
local LowEnd = require(script.Parent:WaitForChild("LowEnd")) :: any
local Driving = require(script.Parent:WaitForChild("Driving")) :: any
local Pad = require(script.Parent:WaitForChild("WorkPad")) :: any
local Pads = require(script.Parent:WaitForChild("WorkPads")) :: any
local Pads2 = require(script.Parent:WaitForChild("WorkPads2")) :: any
local World = require(script.Parent:WaitForChild("WorkWorld")) :: any
local Shift = require(script.Parent:WaitForChild("WorkShift")) :: any
local Flames = require(script.Parent:WaitForChild("WorkFlames")) :: any
local Sprint = require(script.Parent:WaitForChild("Sprint")) :: any

local Work = {}
local player = Players.LocalPlayer
local call: RemoteFunction? = nil
local job: string? = nil
local view: any = nil
local link: RBXScriptConnection? = nil
local drawn = ""

local function ask(what: string, arg: any, answer: ((any) -> ())?)
	task.spawn(function()
		local res = Ask.table(call, what, arg)
		if answer and res then
			answer(res)
		end
	end)
end
local function spray(dir: Vector3?)
	ask("spray", dir)
end

local waitFrom: number? = nil -- since when "one moment" stands there
local function draw()
	local v = view
	if not v or v.phase ~= "go" then
		waitFrom = nil
	end
	if not job or not v then
		return
	elseif v.phase == "slip" then
		Shift.slip(job, v, ask)
		return
	elseif v.phase == "go" then
		Pad.clear()
		Pad.low(true)
		if not v.pos and waitFrom and os.clock() - waitFrom > 4 then
			Pad.visible(false)
			return -- (the server says it again and again: still only once on the screen)
		end
		Pad.say(if v.pos then "work." .. job .. ".place" else "work.wait", Pad.AMBER) -- (a job without a place of its own)
		if v.pos then
			waitFrom = nil
		else -- (2 Jan 2027, owner: "the textbox is like that forever": the next call says itself)
			waitFrom = waitFrom or os.clock()
		end
		return
	end
	-- (the cleaner's spills change five times a second: a new plate only when something on it does)
	if job == "janitor" and v.mess then
		local k = tostring(v.gum) .. tostring(v.holding) .. (if v.needle then v.needle.what .. tostring(v.needle.at) else "")
		for _, m in v.mess do
			k ..= if m.left > 0 then "1" else "0"
		end
		if k == drawn then
			return
		end
		drawn = k
	else
		drawn = ""
	end
	Pad.progress(World.share(job, v))
	local fn = Pads[job] or Pads2[job]
	if fn then
		fn(v, ask)
	end
end

-- the firefighter's tools lie in Roblox's item bar (server/WorkTools): held down = it sprays. A phone has the big button on the plate
local StarterGui = game:GetService("StarterGui")
local TOUCH = UI.isTouch
local hooked: Tool? = nil
local barAt, barOn = 0, false
local function bar(on: boolean)
	if Players.LocalPlayer:GetAttribute("PhotoOpen") then
		return
	end
	barOn = on
	pcall(function()
		if StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.Backpack) ~= on then
			StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, on)
		end
	end)
end
local function tools()
	if os.clock() < barAt then
		return
	end
	barAt = os.clock() + 0.2
	local character = player.Character
	bar(character ~= nil and not Driving.isDriving() and not UI.modalOpen)
	local out: Tool? = nil
	for _, t in if character then character:GetChildren() else {} do
		if t:IsA("Tool") and t:GetAttribute("WorkTool") then
			out = t
		end
	end
	if out == hooked then
		return
	end
	hooked = out
	Sprint.shoulder = out ~= nil
	Pads2.hose = false
	if out then
		Pad.hit("WorkTool", 0.9)
		if not TOUCH then
			out.Activated:Connect(function()
				Pads2.hose = true
			end)
			out.Deactivated:Connect(function()
				Pads2.hose = false
				ask("spray", nil)
			end)
		end
	end
end

local function step(dt: number)
	if job == "fire" then
		tools()
	end
	-- (at the wheel a line under the top edge, only for the two tasks that are driven)
	local wheel = Driving.isDriving() and view ~= nil and (view.phase == "park" or view.phase == "drive" and job == "dealer")
	Pad.top(wheel, job == "fire" and barOn)
	local waited = waitFrom ~= nil and os.clock() - waitFrom > 4
	Pad.visible(not waited and not UI.modalOpen and (wheel or not Driving.isDriving() or Driving.getSpeed() < 6), not waited and not UI.modalOpen and ((player:GetAttribute("Wanted") :: number?) or 0) == 0)
	Pad.step()
	World.step(dt, spray)
end

local byes = 0
local function setTask(m: any)
	byes += 1
	if not m.job then
		local was = job
		job, view, drawn = nil, nil, ""
		if link then
			link:Disconnect()
			link = nil
		end
		Pads2.hose = false
		hooked, Sprint.shoulder = nil, false
		if barOn then
			bar(player:GetAttribute("HasGun") == true)
		end
		Pad.clear()
		Pad.visible(false)
		World.clear()
		if m.bye and was then -- (gone home in the middle: the slip for a few seconds)
			Shift.slip(was, m.bye, ask)
			Pad.top(false)
			Pad.visible(true)
			local mine = byes
			task.delay(6, function()
				if byes == mine then
					Pad.clear()
					Pad.visible(false)
				end
			end)
		end
		return
	end
	if m.job ~= job then
		drawn = ""
		ask("low", LowEnd.on == true) -- (a weak phone shows three cars in a showroom)
	end
	job, view = m.job, m.view
	World.show(m.job, m.view)
	draw()
	if not link then
		link = RunService.RenderStepped:Connect(step)
	end
end

local HEAR: { [string]: (any) -> () } = {
	task = setTask,
	flames = function(m)
		if job == "fire" then
			Flames.hear(m)
		end
	end,
	over = function()
		Pad.hit("WorkEmpty", 0.8)
		Pads.no("work.cafe.spill")
	end,
	lost = function()
		Pads.no("work.fire.lost")
	end,
	late = function()
		Pads.no("work.janitor.late")
	end,
	away = function()
		Pad.hit("WorkEmpty", 0.9)
		Pads.no("work.valet.away")
	end,
	fell = function()
		Pad.hit("WorkFall", 1)
		Pads.no("work.valet.fell")
	end,
	bump = function()
		Pad.hit("WorkKick", 0.9)
		Pads.no("work.valet.bump")
	end,
	dropped = function()
		Pad.hit("WorkEmpty", 1)
		Pads.no("work.janitor.dropped")
	end,
	gasbang = function()
		Flames.bang()
		Pads.no("work.fire.gasbang")
	end,
	team = function(m)
		UI.toast(Strings.get("crew.team", m.people, m.more), Color3.fromRGB(96, 230, 130))
	end,
	walked = function()
		Pads.no("work.dealer.left")
	end,
}

function Work.init()
	World.ask, World.redraw = ask, draw
	local push = Ask.remote("WorkPush") :: RemoteEvent?
	call = Ask.remote("WorkCall") :: RemoteFunction?
	if not push or not call then
		return
	end
	push.OnClientEvent:Connect(function(m: any)
		local fn = type(m) == "table" and HEAR[m.kind]
		if fn then
			fn(m)
		end
	end)
	local fires = require(script.Parent:WaitForChild("CityFires")) :: any
	fires.start()
	if player:GetAttribute("WorkJob") then -- (the first push may have come before this line)
		ask("again", nil)
	end
end

return Work
