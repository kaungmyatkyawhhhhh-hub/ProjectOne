--!strict
--[[
	WorkShift (client, 1 Jan 2027): the plate every hands-on job shares (server/Work.lua): the pay slip
	at the end with the way to the next rank. Shifts begin by themselves. They go away by themselves; nothing of them stays on the screen.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Strings = require(Shared:WaitForChild("Strings")) :: any
local Pack = require(script.Parent:WaitForChild("PackKit")) :: any
local UI = require(script.Parent:WaitForChild("UI")) :: any
local Ask = require(script.Parent:WaitForChild("Ask")) :: any
local Pad = require(script.Parent:WaitForChild("WorkPad")) :: any

local Shift = {}
local q = Pad.q
local LEFT, RIGHT = Enum.TextXAlignment.Left, Enum.TextXAlignment.Right
type Ask = (string, any, ((any) -> ())?) -> ()

local function button(body: any, style: string, words: string, name: string, x: number, y: number, w: number, h: number, press: () -> (), key: Enum.KeyCode?)
	return Pad.button(body, style, words, q(30, 17), { Name = name, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h) }, press, key)
end

-- the pay slip
local read: any = nil
function Shift.slip(job: string, v: any, ask: Ask)
	local body = Pad.clear()
	if not body then
		return
	end
	if read ~= v.cash then
		read = v.cash
		Pad.hit("WorkSlip", 0.9)
	end
	Pad.low(false)
	Pad.say(if v.lost == 0 and not v.bye then "work.slip.clean" else "work.slip.title", if v.lost == 0 then Pad.GREEN else nil)
	local W, H, m = Pad.W, Pad.H - Pad.HEAD, q(14, 7)
	local left = if v.bye then W - m * 2 else W * 0.52 - m
	Pack.text(UI.formatCash(v.cash), q(52, 29), q(11, 6), { TextColor3 = Pack.MONEY, TextXAlignment = LEFT, Position = UDim2.fromOffset(m, 0), Size = UDim2.fromOffset(left * 0.62, q(64, 36)), ZIndex = 14, Parent = body })
	local t = Pack.text(Strings.get("work.slip.did", v.n, v.n + v.lost), q(24, 14), 0, { TextXAlignment = RIGHT, Position = UDim2.fromOffset(m + left * 0.6, 0), Size = UDim2.fromOffset(left * 0.4, q(34, 20)), ZIndex = 14, Parent = body })
	Pack.fit(t, Pack.textSize(q(24, 14)), 8)
	if v.bonus > 0 then
		Pack.text("+" .. UI.formatCash(v.bonus), q(22, 13), 0, { TextColor3 = Pad.AMBER, TextXAlignment = RIGHT, Position = UDim2.fromOffset(m + left * 0.6, q(32, 18)), Size = UDim2.fromOffset(left * 0.4, q(30, 17)), ZIndex = 14, Parent = body })
	end
	if v.rank then
		local names = string.split(Strings.get("jobRank." .. job), "|")
		local sign = game:GetService("Players").LocalPlayer:GetAttribute("Callsign") -- ("FIRE 07", server/Departments)
		local name = Pack.text((if sign then sign .. " · " else "") .. (names[v.rank.n] or ""), q(21, 12.5), 0, { TextXAlignment = LEFT, Position = UDim2.fromOffset(m, q(70, 40)), Size = UDim2.fromOffset(left, q(30, 17)), ZIndex = 14, Parent = body })
		Pack.fit(name, Pack.textSize(q(21, 12.5)), 8)
		local bar, fill = Pack.bar({ Position = UDim2.fromOffset(m, q(106, 60)), Size = UDim2.fromOffset(left, q(26, 14)) })
		bar.ZIndex, bar.Parent = 14, body
		fill.ZIndex = 14
		fill.Size = UDim2.fromScale(0, 1)
		Pack.fill(fill, math.clamp(v.rank.share, 0.02, 1), 0.7)
	end
	if v.bye then
		return
	end
	local x = m * 2 + left
	local h = (H - m * 2) / 2
	-- (the next shift begins by itself: 2 Jan 2027, owner: no START button)
	local soon = Pack.text("", q(24, 14), 0, { TextColor3 = Pad.AMBER, Position = UDim2.fromOffset(x, 0), Size = UDim2.fromOffset(W - x - m, h), ZIndex = 14, Parent = body })
	Pack.fit(soon, Pack.textSize(q(24, 14)), 8)
	Pad.every(function(now: number)
		soon.Text = Strings.get("work.slip.next", math.max(0, math.ceil((v.untilAt or now) - now)))
	end)
	button(body, "dark", Strings.get("work.slip.home"), "Home", x, h + m, W - x - m, h, function()
		Pad.ui("Close")
		task.spawn(function()
			local jobs = Ask.remote("JobCall") :: RemoteFunction?
			if jobs then
				Ask.table(jobs, "quit")
			end
		end)
	end, Enum.KeyCode.Two)
end

return Shift
