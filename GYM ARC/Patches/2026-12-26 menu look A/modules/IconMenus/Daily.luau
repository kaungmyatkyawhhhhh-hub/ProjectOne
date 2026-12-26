-- IconMenus.Daily: the login gifts and today's tasks. DailyClient keeps every rule; a button here sends what the old button sent.
local M = require(script.Parent)
local IconArt = require(game:GetService("ReplicatedStorage").Shared.Config.IconArt)
local C = M.Color
local LEFT = Enum.TextXAlignment.Left
local Daily = {}

-- "Clean up 10 trash or puddles" -> "Clean 10 trash": the same task in the fewest words
function Daily.Short(text: string): string
	for _, p in ipairs({ { "^Do ", "" }, { "(%d+) reps on (%a+) machines", "%1 %2 reps" }, { "^Clean up ", "Clean " }, { " or puddles", "" },
		{ " different muscle groups", " muscles" }, { " on the treadmill", "" }, { " total$", "" }, { "^Set a new PR$", "Lift a new best" } }) do text = string.gsub(text, p[1], p[2]) end
	if M.A then for _, p in ipairs({ { "shoulders reps", "shoulder reps" }, { "legs reps", "leg reps" }, { "arms reps", "arm reps" } }) do text = string.gsub(text, p[1], p[2]) end end -- (60 shoulder reps)
	return string.upper(string.sub(text, 1, 1)) .. string.sub(text, 2)
end
-- "850.5K / 1.2M LB" is too long to read on a phone: then the share
function Daily.Count(progress: string, share: number): string
	local text = string.gsub(progress, " LB$", "")
	return if #text > 11 then math.floor(share * 100) .. "%" else text
end
-- ctx: modal, close, tab(), pickTab(id), days() -> { { coins, dna, item } x7 }, state() -> day, claimed, streak() -> number, trainer() -> name, picture; short(n), left() -> "8h 45m",
--      claimLogin(); tasks() -> { { text, type, state "go"/"claim"/"done", share, progress, coins, item } }, claim(i), go(i), bonus() -> { coins, dna, done, ready, taken }, claimBonus(),
--      week() -> nil / { done, share, text }, reroll() -> { show, picking, free }, pickReroll()
function Daily.Start(ctx)
	local function gifts(stage, api)
		local days, today, claimed = ctx.days(), ctx.state()
		M.Hint(stage, if M.A then "Miss 2 days:\nback to day 1!" else "Miss 2 days: back to day 1!", api.tabsEnd)
		-- the big card: today's gift; once taken, tomorrow's
		local show = if claimed then today % 7 + 1 else today
		local gift = days[show]
		local card = M.Card(stage, "Today", 24, 66, 206, 308, M.Of("Day"), not claimed, nil, { calm = claimed, ready = not claimed })
		M.Text(card, if claimed then "Tomorrow" else "Today", 28, 6, 12, 194)
		if show == 7 then
			local _, picture = ctx.trainer()
			M.Icon(card, if picture ~= "" then picture else "whistle", 28, 42, 150)
		elseif gift.item then
			M.Icon(card, "coins", 6, 84, 100)
			M.Icon(card, gift.item, 78, 48, 124)
			if gift.dna > 0 then M.Icon(card, "dna", 8, 44, 62) end
		elseif gift.dna > 0 then
			M.Icon(card, "coins", 6, 84, 100)
			M.Icon(card, "dna", 78, 48, 124)
		else
			M.Icon(card, "coins", 28, 42, 150)
		end
		M.Text(card, ctx.short(gift.coins), 42, 6, 190, 194, C.Coin)
		if claimed then M.Button(card, "Wait", "off", ctx.left(), 24, 14, 246, 178, 50)
		else M.Button(card, "Main", "green", "Get!", 30, 14, 246, 178, 50, function() api.once("login", ctx.claimLogin) end) end
		-- the other days of the week, day 7 big; then how long you have been coming
		local n = 0
		for day = 1, 6 do
			if day ~= show and n < 5 then
				local x, y = 244 + n % 3 * 126, 66 + n // 3 * 157
				n += 1
				local got = day < today or (day == today and claimed)
				local d = days[day]
				local extra = d.item or (if d.dna > 0 then "dna" else nil)
				local c = M.Card(stage, "Day" .. day, x, y, 116, 150, M.Of("Day"), nil, nil, { calm = got })
				M.Text(c, tostring(day), 24, 10, 9, 60, nil, LEFT)
				local clear = { ImageTransparency = if got then 0.45 else 0 }
				if extra then
					M.Icon(c, "coins", 2, 46, 64, clear)
					M.Icon(c, extra, 40, 18, 74, clear)
					if d.item and d.dna > 0 then M.Icon(c, "dna", 28, 6, 36, clear) end
				else M.Icon(c, "coins", 18, 28, 80, clear) end
				if got then M.Icon(c, "check", 34, 44, 48) end
				M.Text(c, ctx.short(d.coins), 24, 4, 116, 108, C.Coin)
			end
		end
		local streak = M.Card(stage, "Streak", 496, 223, 116, 150, M.Of("Streak"))
		local s = ctx.streak()
		if M.Skin() then M.Text(streak, tostring(s), 62, 11, 22, 94) else M.Text(streak, tostring(s), 62, 4, 22, 108) end
		M.Text(streak, if s == 1 then "day" else "days", 22, 4, 88, 108)
		M.Text(streak, "in a row", 18, 4, 116, 108, C.Coin)
		local name, picture = ctx.trainer()
		if show == 7 then -- (day 7 is the big card today: its place shows day 6)
			local six = M.Card(stage, "Day6", 622, 66, 206, 308, M.Of("Day"), nil, nil, { calm = true })
			M.Text(six, "6", 38, 12, 10, 60, nil, LEFT)
			M.Icon(six, "coins", 28, 62, 150, { ImageTransparency = 0.45 })
			M.Icon(six, "check", 58, 92, 90)
			M.Text(six, ctx.short(days[6].coins), 42, 8, 234, 190, C.Coin)
			return
		end
		local last = M.Card(stage, "Day7", 622, 66, 206, 308, M.Of("LastDay"), not (today == 7 and claimed), nil, { calm = today == 7 and claimed })
		M.Text(last, "7", 38, 12, 10, 60, nil, LEFT)
		if M.Skin() and #name > 11 then -- (a long name: two lines, clear of the card's sides)
			M.Icon(last, if picture ~= "" then picture else "whistle", 32, 28, 142)
			M.Text(last, name, 21, 18, 172, 170, nil, nil, { TextWrapped = true, Size = UDim2.fromOffset(170, 52) })
		else
			M.Icon(last, if picture ~= "" then picture else "whistle", 23, 34, 160)
			M.Text(last, name, 25, 14, 192, 178, if M.Skin() then nil else C.Coin)
		end
		M.Icon(last, "coins", 42, 224, 58)
		M.Text(last, ctx.short(days[7].coins), 34, 102, 240, 92, if M.A then nil else C.Coin, LEFT)
		if today == 7 and claimed then M.Icon(last, "check", 58, 64, 90) end
	end
	local asked = false -- (you tapped Get: the big band comes when the server says yes)
	local function workout(stage, api)
		M.Hint(stage, "New in " .. ctx.left(), api.tabsEnd)
		local re = ctx.reroll()
		for i, task in ipairs(ctx.tasks()) do
			local y = 66 + (i - 1) * 78
			local ready, done = task.state == "claim", task.state == "done"
			local card = M.Card(stage, if ready and not stage:FindFirstChild("Main") then "Main" else "Task" .. i, 24, y, 560, 72, M.Of("Task"), ready, if done then nil else function()
				if ready then api.once("task" .. i, function() ctx.claim(i) end) else
					api.click()
					ctx.go(i)
				end
				api.refresh()
			end, { calm = done, ready = ready, at = { 40, 35 } })
			local clear = { ImageTransparency = if done then 0.5 else 0 }
			M.Icon(card, task.art, 8, 3, 64, clear)
			M.Text(card, Daily.Short(task.text), 21, 84, 11, 306, if done then C.Quiet else nil, LEFT)
			local _, set = M.Bar(card, ready, 84, 41, 212, 19)
			set(if done or ready then 1 else task.share)
			if ready and M.Skin() then M.Go(card, "Get!", 22, 304, 30, 92, 34)
			elseif ready or done then
				M.Text(card, if ready then "Get!" else "Done!", 25, 304, 36, 88, if ready then Color3.fromHex("#7DFFB0") else C.Quiet)
			else
				M.Text(card, if re.picking then "Swap?" else Daily.Count(task.progress, task.share), 18, 304, 41, 92, if re.picking then C.Warm else nil)
			end
			M.Icon(card, "coins", 404, 12, 46, clear)
			M.Text(card, ctx.short(task.coins), 21, 450, 26, 50, C.Coin, LEFT)
			if task.item then M.Icon(card, task.item, 498, 9, 54, clear) end
		end
		local bonus = ctx.bonus()
		if asked and bonus.taken then
			asked = false
			if M.Skin() then require(script.Parent.Motion).Band("All done!", M.Of("best")) end
		end
		local card = M.Card(stage, if bonus.ready then "Main" else "Bonus", 598, 66, 230, 194, M.Of("AllTasks"), bonus.ready or not bonus.taken, if bonus.ready then function() api.once("bonus", function() asked = true ctx.claimBonus() end) end else nil, { calm = bonus.taken, ready = bonus.ready })
		M.Text(card, "Do all " .. bonus.of .. "!", 25, 8, 10, 214)
		M.Icon(card, "coins", 18, 42, 82)
		if bonus.dna > 0 then
			M.Icon(card, "dna", 126, 42, 82)
			M.Text(card, "x" .. bonus.dna, 28, 118, 130, 100, if M.A then nil else Color3.fromHex("#FF9AC0"))
		end
		M.Text(card, ctx.short(bonus.coins), 28, 8, 130, 100, if M.A then nil else C.Coin) -- (look A: never gold words on a gold card)
		if bonus.ready and M.Skin() then M.Go(card, "Get!", 24, 14, 150, 202, 34)
		elseif bonus.ready then M.Text(card, "Get!", 27, 8, 158, 214, Color3.fromHex("#7DFFB0"))
		else M.Text(card, if bonus.taken then "Done!" else bonus.done .. " / " .. bonus.of, 19, 8, 165, 214) end
		local week = ctx.week()
		if week then
			local face = M.Card(stage, "Week", 598, 268, 230, 46, M.Of("Week"), nil, nil, { at = false, calm = week.done })
			M.Icon(face, IconArt.Small("trophy"), 6, 2, 40)
			M.Text(face, if week.done then "Week goal: done!" else week.text, 17, 50, if week.done then 15 else 7, 162, nil, LEFT)
			if not week.done then
				local _, set = M.Bar(face, false, 50, 29, 168, 10)
				set(week.share)
			end
		end
		if re.show then
			M.Button(stage, "NewTasks", if re.free or re.picking then "green" else "off", if re.picking then "Tap a task" elseif re.free then "New task: free" else "New task: " .. ctx.left(), 21, 598, 322, 230, 50, function()
				api.click()
				ctx.pickReroll()
				api.refresh()
			end)
		end
	end
	local api
	api = M.Window(ctx.modal, { name = "Daily", title = "Daily", art = "gifts", hint = true, tabs = { { id = "Rewards", text = "Gifts", art = "coins" }, { id = "Daily", text = "Workout", art = "dumbbell" } },
		tab = ctx.tab, pick = function(id)
			ctx.pickTab(id)
			api.refresh()
		end, close = ctx.close, key = ctx.key,
		draw = function(stage, a) if ctx.tab() == "Rewards" then gifts(stage, a) else workout(stage, a) end end })
	return api
end
return Daily
