-- IconMenus.Xmas: the calendar's days. The other four tabs (Prizes, Climb, Present, Saturday) open the window they have now, with every price as it is.
local M = require(script.Parent)
local C = M.Color
local LEFT = Enum.TextXAlignment.Left
local Xmas = {}
Xmas.Tabs = { { id = "Calendar", text = "Days", art = "calendar" }, { id = "Rewards", text = "Prizes", art = "gifts" }, { id = "Climb", text = "Climb", art = "trophy" },
	{ id = "Present", text = "Present", art = "gift_red" }, { id = "Saturday", text = "Saturday", art = "clock" } }
-- ctx: modal, tab(), openTab(id), days, state(day), canes(), prize (day 24's name), open(day), openAll(), how(), invite(), inviteCanes
function Xmas.Start(ctx)
	local GIFT = { "gift_red", "gift_blue", "gift_green", "gift_purple" }
	if M.Skin() then M.OldFrame(ctx.modal, "Red") end
	local api
	local function ready(): number
		local n = 0
		for day = 1, ctx.days do if ctx.state(day) == "ready" then n += 1 end end
		return n
	end
	api = M.Window(ctx.modal, { name = "Xmas", title = "Xmas", art = "calendar", color = "Red", small = true, tabs = Xmas.Tabs, tab = ctx.tab,
		old = function() return ctx.tab() ~= "Calendar" end,
		pick = function(id)
			ctx.openTab(id)
			api.refresh()
		end,
		key = function()
			local out = { tostring(ctx.canes()), ctx.left() }
			for day = 1, ctx.days do table.insert(out, string.sub(ctx.state(day), 1, 1)) end
			return table.concat(out)
		end,
		draw = function(stage)
			M.Icon(stage, "cane", 684, 10, 38)
			M.Text(stage, tostring(ctx.canes()), 22, 722, 19, 54, nil, LEFT)
			local n = ready()
			for day = 1, ctx.days - 1 do
				local state = ctx.state(day)
				local hot = state == "ready"
				local x, y = 24 + (day - 1) % 6 * 88, 66 + (day - 1) // 6 * 78
				local face = M.Card(stage, "Day" .. day, x, y, 82, 72, if hot then C.Green else C.Blue, hot, if state == "claimed" then nil else function()
					if hot then api.once("day" .. day, function() ctx.open(day) end) else ctx.open(day) end
				end, { calm = not hot, at = { 43, 24 } })
				M.Icon(face, GIFT[(day - 1) % 4 + 1], 16, if hot then -3 else 7, 54, { ImageTransparency = if state == "claimed" then 0.35 else 0 })
				M.Text(face, tostring(day), 17, if M.Skin() then 9 else 7, 6, 40, nil, LEFT)
				if hot then M.Text(face, "Open!", 18, 2, 49, 78, Color3.fromHex("#7DFFB0"))
				elseif state == "claimed" then M.Icon(face, "check", 38, 30, 38) end
			end
			if n >= 2 then
				local b = M.Button(stage, "OpenAll", "green", "Open\nall " .. n, 19, 464, 304, 82, 62, function() api.once("all", ctx.openAll) end)
				local word = b:FindFirstChild("Word", true)
				word.Size = UDim2.new(1, -8, 0, 50)
			end
			local state = ctx.state(ctx.days)
			local last = M.Card(stage, "Day" .. ctx.days, 562, 66, 266, 308, C.Red, true, nil, { at = { 133, 88 } })
			M.Text(last, tostring(ctx.days), 46, 14, 10, 90, nil, LEFT)
			M.Icon(last, "gifts", 58, 14, 150)
			M.Text(last, ctx.prize, 29, 8, 166, 250, C.Sky)
			M.Button(last, "How", "glass", "?", 20, 220, 10, 36, 34, function()
				api.click()
				ctx.how()
			end)
			if state == "ready" then M.Button(last, "Main", "green", "Open!", 30, 16, 202, 234, 50, function() api.once("last", function() ctx.open(ctx.days) end) end)
			else M.Button(last, "Wait", "off", if state == "claimed" then "Opened!" else ctx.left(), 25, 16, 202, 234, 50) end
			local _, word = M.Button(last, "Invite", "glass", "Invite  +" .. ctx.inviteCanes, 18, 16, 260, 234, 40, function()
				api.click()
				ctx.invite()
			end)
			M.Icon(word.Parent, "cane", 186, 4, 32)
		end })
	return api
end
return Xmas
