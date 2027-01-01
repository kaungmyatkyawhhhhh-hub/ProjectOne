--!strict
--[[
	WorkPads2 (client, 1 Jan 2027): the plate of WorkPad for the firefighter, the cleaner, the car dealer and the valet (see
	WorkPads).
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Data = require(Shared:WaitForChild("WorkData"))
local Strings = require(Shared:WaitForChild("Strings")) :: any
local Pack = require(script.Parent:WaitForChild("PackKit")) :: any
local Audio = require(script.Parent:WaitForChild("Audio")) :: any
local UI = require(script.Parent:WaitForChild("UI")) :: any
local Pad = require(script.Parent:WaitForChild("WorkPad")) :: any
local no = (require(script.Parent:WaitForChild("WorkPads")) :: any).no

local Pads = {}
local q = Pad.q
local LEFT, RIGHT = Enum.TextXAlignment.Left, Enum.TextXAlignment.Right
type Ask = (string, any, ((any) -> ())?) -> ()

---------------------------------------------------------------------
-- the fire: first which one, then the big button that is held
---------------------------------------------------------------------
Pads.hose = false -- held now (client/WorkWorld sends where he aims and draws the jet)
local hasGas = false
local tankFill: any, tankWord: any, savedWord: any = nil, nil, nil

function Pads.fire(v: any, ask: Ask)
	Pads.hose = false
	tankFill, savedWord = nil, nil
	if v.phase ~= "fight" then
		Pad.clear()
		Pad.low(true)
		if v.phase == "drive" then
			Pad.say("work.fire.go", Pad.AMBER)
		else
			Pad.say("work.wait")
		end
		return
	end
	hasGas = v.gas ~= nil
	local body = Pad.clear()
	if not body then
		return
	end
	Pad.low(false)
	local W, H = Pad.W, Pad.H - Pad.HEAD
	local m = q(14, 7)
	local function take(tool: string)
		ask("tool", tool, function(res)
			if res.ok then
				Pad.hit("WorkTool", 0.9)
			end
		end)
	end
	if not v.tool then
		Pad.say("work.fire." .. v.what)
		for i, tool in { "water", "powder" } do
			local w = (W - 3 * m) / 2
			local b, word = Pad.button(body, "tile", Strings.get("work.fire." .. tool), q(34, 19), { Name = tool, Position = UDim2.fromOffset(m + (i - 1) * (w + m), 0), Size = UDim2.fromOffset(w, H - m) }, function()
				take(tool)
			end, if i == 1 then Enum.KeyCode.One else Enum.KeyCode.Two)
			word.Position, word.Size = UDim2.new(0.42, 0, 0, 0), UDim2.fromScale(0.56, 1)
			Pad.picture(b, if tool == "water" then "Nozzle" else "Powder", { Position = UDim2.fromOffset(4, 4), Size = UDim2.new(0.42, 0, 1, -8) })
		end
		return
	end
	Pad.say("work.fire.aim")
	local sw = q(190, 104)
	local other = if v.tool == "water" then "powder" else "water"
	Pad.button(body, "dark", Strings.get("work.fire." .. other), q(22, 12.5), { Name = "Other", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, m, 1, -m), Size = UDim2.fromOffset(sw, H * 0.44) }, function()
		take(other)
	end, if other == "water" then Enum.KeyCode.One else Enum.KeyCode.Two)
	savedWord = Pack.text("100%", q(30, 17), q(7, 4), { TextColor3 = Pad.GREEN, Position = UDim2.fromOffset(m, 0), Size = UDim2.fromOffset(sw, H * 0.4), ZIndex = 14, Parent = body })
	local x = m * 2 + sw
	local bar, fill = Pack.bar({ Position = UDim2.fromOffset(x, q(4, 2)), Size = UDim2.fromOffset(W - x - m, q(26, 14)) })
	bar.ZIndex, bar.Parent = 14, body
	fill.ZIndex = 14
	fill.Size = UDim2.fromScale(1, 1)
	tankFill = fill
	tankWord = Pack.text("", q(17, 10), 0, { ZIndex = 16, Parent = bar })
	local b = Pad.button(body, "go", Strings.get("work.fire.spray"), q(40, 22), { Name = "Spray", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -m, 1, -m), Size = UDim2.fromOffset(W - x - m, H - q(50, 28)) }, function() end)
	Pad.hold(b, function()
		Pads.hose = true
	end, function()
		Pads.hose = false
		ask("spray", nil)
	end)
end
-- (five times a second from the server)
local saidDry, filling, lastTank = false, false, 100
function Pads.flames(m: any)
	if m.tank > lastTank + 1 and not filling then
		Pad.hit("WorkTank", 0.8)
	end
	filling, lastTank = m.tank > lastTank + 1, m.tank
	if tankFill and tankFill.Parent and savedWord then
		tankFill.Size = UDim2.fromScale(m.tank / Data.fire.Tank, 1)
		tankWord.Text = Strings.get("work.fire.tank")
		savedWord.Text = Strings.get("work.fire.saved", 100 - m.burnt)
		savedWord.TextColor3 = if m.burnt > 60 then Pad.RED elseif m.burnt > 30 then Pad.AMBER else Pad.GREEN
		if m.wrong then
			Pad.say("work.fire.wrong", Pad.RED)
		elseif m.tank <= 0 then
			if not saidDry then
				Audio.ui("Error")
			end
			saidDry = true
			Pad.say("work.fire.dry", Pad.RED)
		elseif hasGas and (m.heat or 0) > 55 then
			Pad.say("work.fire.gas", Pad.RED)
		elseif m.tank > 30 then
			saidDry = false
			Pad.say("work.fire.aim")
		end
	end
end

---------------------------------------------------------------------
-- the cleaner: what is left, the clock; the needle when there is something to throw. The gum is hit where it lies (WorkHands)
---------------------------------------------------------------------
local ORDER = { "spill", "litter", "gum" }
local THING = { spill = "Spill", litter = "Litter1", gum = "Scraper" }
function Pads.janitor(v: any, ask: Ask)
	local D = Data.janitor
	if v.phase ~= "clean" then
		Pad.clear()
		Pad.low(true)
		Pad.say("work.wait")
		return
	end
	local body = Pad.clear()
	if not body then
		return
	end
	Pad.low(false)
	local W, H = Pad.W, Pad.H - Pad.HEAD
	local m = q(14, 7)
	local top = q(60, 34)
	local cw = (W - m * 2) / 4
	for i, kind in ORDER do
		local n = 0
		for _, one in v.mess do
			n += if one.kind == kind and one.left > 0 then 1 else 0
		end
		local x = m + (i - 1) * cw
		Pad.picture(body, THING[kind], { Position = UDim2.fromOffset(x, 0), Size = UDim2.fromOffset(top, top), ImageTransparency = if n == 0 then 0.6 else 0 })
		if n == 0 then
			Pack.icon("check", q(30, 17), { Position = UDim2.fromOffset(x + top + q(6, 3), top * 0.22), ZIndex = 14, Parent = body })
		else
			Pack.text(tostring(n), q(34, 19), q(8, 4), { TextXAlignment = LEFT, Position = UDim2.fromOffset(x + top + q(8, 4), 0), Size = UDim2.fromOffset(cw - top, top), ZIndex = 14, Parent = body })
		end
	end
	local clock = Pack.text("", q(36, 20), q(8, 4.5), { TextXAlignment = RIGHT, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -m, 0, 0), Size = UDim2.fromOffset(cw, top), ZIndex = 14, Parent = body })
	Pad.every(function(now: number)
		local left = math.max(0, math.ceil(v.ends - now))
		clock.Text = string.format("%d:%02d", left // 60, left % 60)
		clock.TextColor3 = if left <= 15 then Pad.RED else Pack.WHITE
	end)
	local N = v.needle
	if not N then
		Pad.low(false, Pad.HEAD + top + m)
		Pad.say(if v.holding > 0 then "work.janitor.toBin" elseif v.gum then "work.janitor.scrape" else "work.janitor.go")
		return
	end
	local C = D.Throw
	Pad.say("work.janitor.aim")
	local bw = q(250, 138)
	Pad.needle(body, { Position = UDim2.fromOffset(m, top + q(26, 14)), Size = UDim2.fromOffset(W - bw - m * 3, q(36, 21)) }, N.at, C.time, N.mid, C.half)
	Pad.button(body, "go", Strings.get("work.janitor.throwIt"), q(32, 18), { Name = "Do", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -m, 1, -m), Size = UDim2.fromOffset(bw, H - top - m) }, function()
		ask("tap", workspace:GetServerTimeNow(), function(res)
			Pad.hit("WorkThrow", 0.8)
			if res.ok then
				task.delay(0.35, Pad.hit, "WorkBin", 0.9)
			elseif res.wrong then
				task.delay(0.35, no, "work.janitor.beside")
			end
		end)
	end, Enum.KeyCode.R)
end

---------------------------------------------------------------------
-- the car dealer: what the guest said; then his face and the two buttons
---------------------------------------------------------------------
local ICON = { class = "cars", under = "coin", over = "gem", fast = "gauge", quick = "bolt" }
local function clueText(c: any): string
	if c.k == "class" then
		return Strings.get("work.class." .. string.lower(c.v))
	elseif c.k == "under" or c.k == "over" then
		return Strings.get("work.clue." .. c.k, UI.formatCash(c.v))
	elseif c.k == "fast" then
		return Strings.get("work.clue.fast", UI.speedText(c.v))
	end
	return Strings.get("work.clue.quick", UI.sprintText(c.v))
end

-- what the guest says when he comes in: what he wants, in one breath
function Pads.wish(v: any): string
	local list = {}
	for _, c in v.clues do
		table.insert(list, clueText(c))
	end
	return table.concat(list, ", ")
end

function Pads.dealer(v: any, ask: Ask)
	if v.phase == "drive" then
		Pad.clear()
		Pad.low(true)
		Pad.say("work.dealer.drive." .. v.goal, if v.goal == "home" then Pad.GREEN else Pad.AMBER)
		return
	elseif not v.clues then
		Pad.clear()
		Pad.low(true)
		Pad.say("work.wait")
		return
	end
	local body = Pad.clear()
	if not body then
		return
	end
	Pad.low(false)
	local W, H = Pad.W, Pad.H - Pad.HEAD
	local m = q(14, 7)
	if v.phase == "find" then
		Pad.say("work.dealer.find")
		local bw = q(250, 136)
		local rh = math.min(q(50, 29), (H - m) / #v.clues)
		for i, c in v.clues do
			Pack.icon(ICON[c.k] or "info", q(28, 16), { Position = UDim2.fromOffset(m, (i - 1) * rh + q(8, 4)), ZIndex = 14, Parent = body })
			local t = Pack.text(clueText(c), q(24, 13.5), 0, { TextXAlignment = LEFT, Position = UDim2.fromOffset(m + q(44, 24), (i - 1) * rh), Size = UDim2.fromOffset(W - bw - m * 3 - q(44, 24), rh), ZIndex = 14, Parent = body })
			Pack.fitLine(t, function()
				return Pack.textSize(q(24, 13.5))
			end, 8)
		end
		Pad.button(body, "go", Strings.get("work.dealer.show"), q(28, 16), { Name = "Show", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -m, 1, -m), Size = UDim2.fromOffset(bw, H - m * 2) }, function()
			ask("show", nil, function(res)
				if res.ok then
					Pad.hit("WorkPaper", 0.9)
				elseif res.wrong then
					no("work.dealer.wrong")
				elseif res.say then
					no(res.say)
				end
			end)
		end, Enum.KeyCode.R)
		return
	end
	Pad.say("work.dealer.face" .. tostring(v.face), if v.face == 3 then Pad.GREEN elseif v.face == 2 then Pad.AMBER else Pad.RED)
	Pack.text(UI.formatCash(v.sum), q(56, 31), q(12, 6), { TextColor3 = Pack.MONEY, Size = UDim2.fromOffset(W, q(66, 38)), ZIndex = 14, Parent = body })
	local w, y = (W - 3 * m) / 2, q(72, 41)
	Pad.button(body, "orange", Strings.get("work.dealer.more", UI.formatCash(v.more)), q(28, 15.5), { Name = "More", Position = UDim2.fromOffset(m, y), Size = UDim2.fromOffset(w, H - y - m) }, function()
		ask("ask", nil, function(res)
			if res.ok then
				Pad.hit("WorkPaper", 0.9)
			end
		end)
	end, Enum.KeyCode.One)
	Pad.button(body, "go", Strings.get("work.dealer.deal"), q(34, 19), { Name = "Deal", Position = UDim2.fromOffset(m * 2 + w, y), Size = UDim2.fromOffset(w, H - y - m) }, function()
		ask("deal", nil)
	end, Enum.KeyCode.R)
end

---------------------------------------------------------------------
-- the hotel: one line
---------------------------------------------------------------------
function Pads.valet(v: any, _ask: Ask)
	Pad.clear()
	Pad.low(true)
	if v.phase == "rest" then
		Pad.say("work.wait")
	elseif v.phase == "park" then
		Pad.say(if v.ready then "work.valet.out" elseif v.what == "in" then "work.valet.park" else "work.valet.bring", if v.ready then Pad.GREEN else Pad.AMBER)
	elseif v.phase == "key" then
		Pad.say(if v.what == "in" then "work.valet.key" else "work.valet.fetchCar", Pad.AMBER)
	elseif v.phase == "fetch" then
		Pad.say(if v.fell then "work.valet.pick" else "work.valet.trolley", if v.fell then Pad.RED else Pad.AMBER)
	else
		Pad.say("work.valet.door", Pad.AMBER)
	end
end

return Pads
