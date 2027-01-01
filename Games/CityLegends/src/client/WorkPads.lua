--!strict
--[[
	WorkPads (client, 1 Jan 2027): what the hands work with in the cafe and at the power box, on the plate of WorkPad. Fire, mall and
	showroom: WorkPads2. draw(view, ask): ask(what, arg, answer) goes to server/Work.lua; the plate is drawn anew with every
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
local NUM = { Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three, Enum.KeyCode.Four, Enum.KeyCode.Five, Enum.KeyCode.Six, Enum.KeyCode.Seven, Enum.KeyCode.Eight }
type Ask = (string, any, ((any) -> ())?) -> ()

local function no(words: string?)
	Audio.ui("Error")
	Pad.shake()
	if words then
		Pad.say(words, Pad.RED)
	end
end

---------------------------------------------------------------------
-- the cafe: the ticket (what goes in, in this order) over the six things on the counter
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
	local drink = D.Menu[v.drink]
	if not drink then
		Pad.say("work.wait")
		Pad.low(true)
		return
	end
	Pad.say("work.drink." .. drink.id, Pad.AMBER)
	-- the ticket: pictures in a row, done ones bright, the next one marked
	local th = q(60, 34)
	local n = #drink.parts
	for i, part in drink.parts do
		local x = W / 2 + (i - (n + 1) / 2) * (th + q(30, 16))
		local spot = Pack.card(if i <= v.done then Pack.LOOK.green elseif i == v.done + 1 then Pack.LOOK.cyan else Pack.LOOK.dark, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromOffset(x, 0), Size = UDim2.fromOffset(th, th), ZIndex = 14, Parent = body })
		Pad.picture(spot, Pads.PIECE[part], { Size = UDim2.fromScale(1, 1), ImageTransparency = if i > v.done + 1 then 0.45 else 0 })
		if i < n then
			Pack.icon("right", q(18, 10), { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(x + (th + q(30, 16)) / 2, th / 2), ZIndex = 14, Parent = body })
		end
	end
	local gap = q(8, 5)
	local tw, tall = (W - q(24, 12) - 5 * gap) / 6, H - th - q(20, 10)
	for i, part in D.Parts do
		local b, word = Pad.button(body, "tile", Strings.get("work.part." .. part), q(18, 11), { Name = part, Position = UDim2.fromOffset(q(12, 6) + (i - 1) * (tw + gap), th + q(8, 4)), Size = UDim2.fromOffset(tw, tall) }, function()
			ask("put", part, function(res)
				if res.ok then
					Pad.hit(SOUND[part], 0.8)
				elseif res.wrong then
					Pad.hit("WorkEmpty", 0.8)
					no("work.cafe.wrong")
				elseif res.say then
					no(res.say)
				end
			end)
		end, NUM[i])
		word.Size, word.Position = UDim2.new(1, -4, 0, q(24, 14)), UDim2.new(0, 2, 1, -q(28, 16))
		Pad.picture(b, Pads.PIECE[part], { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 2), Size = UDim2.new(1, -8, 1, -q(30, 17)) })
	end
end

---------------------------------------------------------------------
-- the power box: the big main switch on the left, the fuses or the wires beside it
---------------------------------------------------------------------
local WIRE = { Color3.fromRGB(222, 62, 52), Color3.fromRGB(244, 196, 56), Color3.fromRGB(70, 136, 232), Color3.fromRGB(150, 154, 160) }
local LETTER = { "R", "Y", "B", "N" } -- (not by colour alone)
local hand = "read" -- meter or pliers
local picked: number? = nil

Pads.epc = function(v: any, ask: Ask)
	local D = Data.epc
	if v.phase == "drive" then
		hand, picked = "read", nil
		Pad.clear()
		Pad.low(true)
		Pad.say("work.epc.go", Pad.AMBER)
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
	local function answer(good: string): (any) -> ()
		return function(res)
			if res.ok then
				Pad.hit(good, 0.8)
			elseif res.bang then
				Pad.hit("WorkBang", 1)
				no("work.epc.bang")
			elseif res.wrong then
				no("work.epc.wrong")
			elseif res.say then
				no(res.say)
			end
		end
	end
	local sw = q(168, 92)
	Pad.button(body, if v.main then "red" else "off", Strings.get(if v.main then "work.epc.isOn" else "work.epc.isOff"), q(24, 13.5), { Name = "Main", Position = UDim2.fromOffset(m, 0), Size = UDim2.fromOffset(sw, H - m) }, function()
		ask("main", nil, answer("WorkMain"))
	end, Enum.KeyCode.R)
	local x0 = m * 2 + sw
	local room = W - x0 - m
	local fuses = v.fuse and not v.fused
	if fuses then
		Pad.say(if v.main and hand == "read" then "work.epc.read" elseif v.main then "work.epc.first" else "work.epc.change")
		local hh = q(48, 30)
		for i, h in { "read", "fuse" } do
			Pad.button(body, if hand == h then "pick" else "dark", Strings.get("work.epc." .. h .. "Hand"), q(20, 12), { Name = h, Position = UDim2.fromOffset(x0 + (i - 1) * (room / 2 + m / 4), 0), Size = UDim2.fromOffset(room / 2 - m / 4, hh) }, function()
				hand = h
				Audio.click()
				Pads.epc(v, ask)
			end, NUM[6 + i])
		end
		local gap = q(7, 4)
		local fw = (room - 5 * gap) / 6
		for i = 1, D.Fuses do
			local volt = v.read[i]
			local b, word = Pad.button(body, "tile", if volt < 0 then "?" else tostring(volt) .. " V", q(22, 13), { Name = "Fuse" .. i, Position = UDim2.fromOffset(x0 + (i - 1) * (fw + gap), hh + gap), Size = UDim2.fromOffset(fw, H - hh - gap - m) }, function()
				ask(hand, i, answer(if hand == "read" then "WorkMeter" else "WorkFuse"))
			end, NUM[i])
			word.Size, word.Position = UDim2.new(1, -4, 0, q(26, 15)), UDim2.new(0, 2, 1, -q(30, 17))
			word.TextColor3 = if volt == 0 then Pad.RED elseif volt > 0 then Pad.GREEN else Pack.WHITE
			Pad.picture(b, "Fuse", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 2), Size = UDim2.new(1, -6, 1, -q(32, 18)) })
		end
		return
	end
	local joined = 0
	for _, b in v.joined do
		joined += if b > 0 then 1 else 0
	end
	if not v.wires or joined == D.Wires then
		Pad.say("work.epc.ready", Pad.GREEN)
		return
	end
	Pad.say(if v.main then "work.epc.first" elseif picked then "work.epc.to" else "work.epc.wires")
	-- two rows: the box's own wires above, the cable from the street below
	local gap = q(8, 5)
	local ww, rh = (room - 3 * gap) / 4, (H - m - q(18, 10)) / 2
	for i = 1, D.Wires do
		local function stub(row: string, c: number, press: () -> (), key: Enum.KeyCode, done: boolean)
			local up = row == "L"
			local b, word = Pad.button(body, if done then "off" elseif up and picked == i then "pick" else "tile", LETTER[c], q(26, 15), { Name = row .. i, Position = UDim2.fromOffset(x0 + (i - 1) * (ww + gap), if up then 0 else H - m - rh), Size = UDim2.fromOffset(ww, rh) }, press, key)
			word.Size, word.Position = UDim2.new(1, 0, 1, -q(16, 9)), UDim2.fromOffset(0, if up then 0 else q(16, 9))
			new("Frame", { Name = "Wire", BackgroundColor3 = WIRE[c], BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, if up then 1 else 0), Position = UDim2.new(0.5, 0, if up then 1 else 0, if up then q(6, 3) else -q(6, 3)), Size = UDim2.new(0.5, 0, 0, q(20, 11)), ZIndex = 15, Parent = b })
			if done then
				Pack.icon("check", q(24, 14), { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -q(8, 4), 0.5, 0), ZIndex = 16, Parent = b })
			end
		end
		stub("L", v.left[i], function()
			if v.joined[i] == 0 then
				picked = i
				Audio.click()
				Pads.epc(v, ask)
			end
		end, NUM[i], v.joined[i] > 0)
		stub("R", v.right[i], function()
			if picked then
				local a = picked
				picked = nil
				ask("wire", { a, i }, answer("WorkWire"))
			end
		end, NUM[4 + i], table.find(v.joined, i) ~= nil)
	end
end

Pads.no = no
return Pads
