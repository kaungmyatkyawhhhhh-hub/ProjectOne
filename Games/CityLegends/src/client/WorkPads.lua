--!strict
--[[
	WorkPads (client, 1 Jan 2027): the plate of WorkPad for the cafe and the power box: one line that says what to do; the things
	themselves are tapped in the world (WorkHands: press, below). A plate only for the pour and the switch. Fire, mall, showroom,
	hotel: WorkPads2. draw(view, ask): ask(what, arg, answer) goes to server/Work.lua; the plate is drawn anew with every
	new view from there, so nothing here remembers what is right.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Data = require(Shared:WaitForChild("WorkData"))
local Rules = require(Shared:WaitForChild("WorkRules"))
local Strings = require(Shared:WaitForChild("Strings")) :: any
local Pack = require(script.Parent:WaitForChild("PackKit")) :: any
local Audio = require(script.Parent:WaitForChild("Audio")) :: any
local Pad = require(script.Parent:WaitForChild("WorkPad")) :: any

local Pads = {}
local new, q = Pack.new, Pad.q
type Ask = (string, any, ((any) -> ())?) -> ()

local function no(words: string?)
	Audio.ui("Error")
	Pad.shake()
	if words then
		Pad.say(words, Pad.RED)
	end
end

---------------------------------------------------------------------
-- the cafe
---------------------------------------------------------------------
Pads.PIECE = { tea = "Tea", coffee = "Coffee", milk = "Milk", ice = "Ice", lime = "Lime", cake = "Cake" } -- -> WorkKit
local SOUND = { tea = "WorkPut", coffee = "WorkCup", milk = "WorkPut", ice = "WorkIce", lime = "WorkPut", cake = "WorkCup" }

Pads.cafe = function(v: any, ask: Ask)
	local D = Data.cafe
	if v.phase == "carry" then
		Pad.clear()
		Pad.low(true)
		Pad.say("work.cafe.carry", Pad.GREEN)
		return
	end
	local body = Pad.clear()
	if not body then
		return
	end
	Pad.low(false)
	local W, H = Pad.W, Pad.H - Pad.HEAD
	if v.phase == "pour" then
		Pad.say("work.cafe.pour")
		-- the glass on its side of the plate: it fills, the line is the place to stop
		local gw, gh = q(130, 72), H - q(22, 12)
		local glass = Pack.bar({ AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, q(40, 22), 1, -q(12, 6)), Size = UDim2.fromOffset(gw, gh) })
		glass.ZIndex, glass.Parent = 14, body
		local fill = new("Frame", { BackgroundColor3 = Color3.fromRGB(206, 142, 84), BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.fromScale(1, 0), ZIndex = 15, Parent = glass })
		new("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(255, 236, 206), Color3.fromRGB(160, 108, 70)), Parent = fill })
		new("Frame", { Name = "Good", BackgroundColor3 = Pad.GREEN, BackgroundTransparency = 0.35, BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 1 - v.line), Size = UDim2.fromScale(1, D.Pour.best * 2), ZIndex = 16, Parent = glass })
		local loop: Sound? = nil
		Pad.every(function(now: number)
			local k = Rules.fill(now - v.pourAt, v.pourTime)
			fill.Size = UDim2.fromScale(1, math.min(1, k))
			if k > 0 and not loop then
				loop = Pad.loop("WorkPour", 0.6)
			end
		end)
		Pad.button(body, "go", Strings.get("work.stop"), q(44, 24), { Name = "Stop", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -q(20, 10), 1, -q(14, 7)), Size = UDim2.fromOffset(W - gw - q(100, 54), gh - q(10, 6)) }, function()
			if loop then
				loop.Volume = 0
			end
			ask("tap", workspace:GetServerTimeNow(), function(res)
				if res.ok then
					Pad.hit("WorkPut", 0.8)
					if res.best then
						Pad.say("work.cafe.best", Pad.GREEN)
					end
				elseif res.wrong then
					Pad.hit("WorkEmpty", 0.8)
					no("work.cafe.spill")
				end
			end)
		end, Enum.KeyCode.R)
		return
	end
	Pad.low(true)
	local drink = D.Menu[v.drink]
	if not drink then
		Pad.say("work.wait")
	elseif v.noIce then
		Pad.say("work.cafe.noIce", Pad.RED)
	elseif v.sack then
		Pad.say("work.cafe.sack", Pad.AMBER)
	else
		Pad.say("work.drink." .. drink.id, Pad.AMBER)
	end
end

-- a thing on the counter tapped (WorkWorld): said(answer) after the sound of it
function Pads.put(part: string, ask: Ask, said: (any) -> ())
	ask("put", part, function(res)
		if res.ok then
			Pad.hit(SOUND[part], 0.8)
		elseif res.wrong then
			Pad.hit("WorkEmpty", 0.8)
			no("work.cafe.wrong")
		elseif res.say then
			no(res.say)
		end
		said(res)
	end)
end

---------------------------------------------------------------------
-- the power box: what to do now; the switch at the end is the one short plate
---------------------------------------------------------------------

Pads.epc = function(v: any, ask: Ask)
	local D = Data.epc
	if v.phase == "drive" or v.phase == "rest" then
		Pad.clear()
		Pad.low(true)
		Pad.say(if v.phase == "drive" then "work.epc.go" else "work.wait", Pad.AMBER)
		return
	elseif v.phase == "kick" then
		local body = Pad.clear()
		if body then
			local there = v.foot ~= nil and v.close == true
			Pad.low(not there)
			Pad.say("work.epc.kick", Pad.AMBER)
			if there then
				Pad.button(body, "go", Strings.get("work.epc.hit"), q(40, 22), { Name = "Hit", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromOffset(Pad.W * 0.6, Pad.H - Pad.HEAD - q(14, 7)) }, function()
					Pad.hit("WorkKick", 1)
					ask("kick", v.foot)
				end, Enum.KeyCode.R)
			end
		end
		return
	end
	local body = Pad.clear()
	if not body or not v.left then
		Pad.say("work.wait")
		Pad.low(true)
		return
	end
	Pad.low(false)
	local W, H = Pad.W, Pad.H - Pad.HEAD
	local m = q(12, 6)
	if v.phase == "on" then
		Pad.say("work.epc.on")
		Pad.needle(body, { Position = UDim2.fromOffset(m * 2, q(18, 10)), Size = UDim2.fromOffset(W - m * 4, q(40, 24)) }, v.onAt, D.On.time, v.mid, D.On.half)
		Pad.button(body, "go", Strings.get("work.epc.mainOn"), q(36, 20), { Name = "On", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -m), Size = UDim2.fromOffset(W * 0.5, H - q(84, 48)) }, function()
			ask("tap", workspace:GetServerTimeNow(), function(res)
				Pad.hit("WorkMain", 0.9)
				if res.lit then
					Pad.hit("PowerUp", 0.8)
				elseif res.wrong then
					no("work.epc.off")
				end
			end)
		end, Enum.KeyCode.R)
		return
	end
	Pad.low(true)
	local joined = 0
	for _, b in v.joined do
		joined += if b > 0 then 1 else 0
	end
	local fuses = v.fuse and not v.fused
	if fuses then
		local found = table.find(v.read, 0) ~= nil
		Pad.say(if v.main and not found then "work.epc.read" elseif v.main then "work.epc.first" else "work.epc.change")
	elseif v.wires and joined < D.Wires then
		Pad.say(if v.main then "work.epc.first" else "work.epc.wires")
	else
		Pad.say("work.epc.ready", Pad.GREEN)
	end
end

-- a thing in the open box tapped (WorkStreet)
local GOOD = { main = "WorkMain", read = "WorkMeter", fuse = "WorkFuse", wire = "WorkWire" }
function Pads.box(what: string, arg: any, ask: Ask)
	ask(what, arg, function(res)
		if res.ok then
			Pad.hit(GOOD[what], 0.8)
		elseif res.bang then
			Pad.hit("WorkBang", 1)
			no("work.epc.bang")
		elseif res.wrong then
			no("work.epc.wrong")
		elseif res.say then
			no(res.say)
		end
	end)
end

Pads.no = no
return Pads
