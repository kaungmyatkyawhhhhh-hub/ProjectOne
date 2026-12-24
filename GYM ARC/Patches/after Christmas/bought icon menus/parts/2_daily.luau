-- DAILY (switch IconDaily): the login gifts and today's tasks. DailyClient keeps every rule; the old window's buttons stay behind the new ones.
local PATCH = { { C.DailyClient, { { "game:GetService(\"ProximityPromptService\").PromptTriggered:Connect(function(prompt)\n	if prompt.Name == \"QuestPrompt\" and not modal.isOpen() then\n", [[
-- (after Christmas, switch IconDaily) Shared/UI/IconMenus/Daily draws this window
if require(Shared.Config.GlowUI).On("IconDaily") then
	local Art = require(Shared.Config.IconArt)
	local function itemArt(id) return id and (Art.Item[id] or "tub") or nil end
	local ctx = { modal = modal, close = close, short = Kit.Short, left = untilReset, state = calendarState, tab = function() return if currentTab == "Rewards" then "Rewards" else "Daily" end }
	function ctx.pickTab(id)
		REROLL.picking = false
		open(id)
	end
	function ctx.days()
		local list = {}
		for day = 1, DAYS do
			local coins, dna = Economy.LoginReward(day, dataNow())
			list[day] = { coins = coins, dna = dna or 0, item = itemArt((next(Boosts.LoginItems[day] or {}))) }
		end
		return list
	end
	function ctx.streak()
		local daily = ClientData.Get().daily or {}
		return if (daily.lastDay or 0) == today() or Economy.ContinuesStreak(daily.lastDay or 0, today()) then daily.streak or 0 else 0
	end
	function ctx.trainer()
		local trainer = Trainers.ById[Economy.WeekTrainer(dataNow())]
		return if trainer then trainer.name else "New trainer!", trainer and trainer.icon or ""
	end
	function ctx.claimLogin() remote:FireServer("ClaimLogin") end
	local function book() -- today's tasks, or nil until the server has them
		local dq = ClientData.Get().dailyQuests
		return if type(dq) == "table" and type(dq.list) == "table" and dq.day == today() then dq else nil
	end
	function ctx.tasks()
		local list, dq = {}, book()
		for i = 1, DailyQuests.PerDay do
			local entry = dq and dq.list[i]
			local quest = entry and DailyQuests.ById[entry.id]
			if quest then
				local count = DailyQuests.CountOf(quest, entry)
				local now = math.min(entry.progress or 0, count)
				table.insert(list, { index = i, text = DailyQuests.TextOf(quest, entry), art = Art.Task[quest.type] or "dumbbell", state = if entry.claimed then "done" elseif entry.done then "claim" else "go",
					share = now / math.max(count, 1), progress = progressText(quest, now, true, count), coins = DailyQuests.CoinsFor(quest, spurtsNow(), entry) })
			end
		end
		return list
	end
	function ctx.claim(i) remote:FireServer("Claim", i) end
	function ctx.go(i)
		local dq = book()
		local quest = dq and dq.list[i] and DailyQuests.ById[dq.list[i].id]
		if REROLL.picking then
			REROLL.picking = false
			remote:FireServer("Swap", i)
			REROLL.refresh()
		elseif quest then
			modal.close()
			Notify.Hint(goHint(quest), "questgo")
		end
	end
	function ctx.bonus()
		local dq, taken = book(), 0
		for _, entry in ipairs(dq and dq.list or {}) do if entry.claimed then taken += 1 end end
		local got = dq ~= nil and dq.bonus == true
		return { of = DailyQuests.PerDay, done = if got then DailyQuests.PerDay else taken, taken = got, ready = not got and dq ~= nil and #dq.list > 0 and taken >= #dq.list,
			coins = DailyQuests.BonusFor(spurtsNow()), dna = DailyQuests.BonusDna or 0 }
	end
	function ctx.claimBonus() remote:FireServer("ClaimBonus") end
	function ctx.week()
		local wg = ClientData.Get().weeklyGoal
		if type(wg) ~= "table" or not tonumber(wg.target) then return nil end
		local from, to, now = tonumber(wg.start) or 0, tonumber(wg.target) :: number, tonumber(wg.total) or 0
		return { done = wg.done == true, share = (now - from) / math.max(to - from, 1), text = "Week: " .. Kit.Short(now) .. " / " .. Kit.Short(to) .. " LB" }
	end
	function ctx.reroll()
		local any = false
		for _, task in ipairs(ctx.tasks()) do if task.state == "go" then any = true end end
		return { show = any and not ctx.bonus().ready, picking = REROLL.picking, free = REROLL.freeLeft() }
	end
	function ctx.pickReroll()
		REROLL.picking = not REROLL.picking and REROLL.freeLeft()
		REROLL.refresh()
	end
	function ctx.key()
		local day, claimed = calendarState()
		local out = { day, tostring(claimed), ctx.streak(), untilReset(), tostring(REROLL.picking), tostring(REROLL.freeLeft()), spurtsNow() }
		for _, task in ipairs(ctx.tasks()) do table.insert(out, task.text .. task.state .. task.progress .. task.coins) end
		local bonus, week = ctx.bonus(), ctx.week()
		table.insert(out, bonus.done .. tostring(bonus.taken) .. tostring(bonus.ready) .. (if week then week.text .. tostring(week.done) else ""))
		return table.concat(out, "|")
	end
	local screen = require(Shared.UI.IconMenus.Daily).Start(ctx)
	local before = refreshAll
	function refreshAll()
		before()
		screen.refresh()
	end
end
game:GetService("ProximityPromptService").PromptTriggered:Connect(function(prompt)
	if prompt.Name == "QuestPrompt" and not modal.isOpen() then
]] } } },
	{ S.Config.Guides, { { "		{ target = \"Root.Group.Panel.Body.Daily.Bonus.Claim\", line = \"New quests every day. Do all 3 for this bonus.\" },\n", "		{ target = if require(script.Parent.GlowUI).On(\"IconDaily\") then \"IconDaily.GlowRoot.Stage.Bonus\" else \"Root.Group.Panel.Body.Daily.Bonus.Claim\",\n			line = if require(script.Parent.GlowUI).On(\"IconDaily\") then \"New tasks every day. Do them all for this bonus.\" else \"New quests every day. Do all 3 for this bonus.\" },\n" },
		{ "	{ id = \"Quests\", gui = \"DailyQuests\", steps = {\n", "	{ id = \"Quests\", gui = \"DailyQuests\", tab = \"Daily\", steps = { -- (tab: the page it plays on)\n" } } },
}
