-- CHRISTMAS (switch IconXmas): the calendar's Days screen. The four other tabs open the window they have now, so no price or product is touched. The event ends 7 January 2027, 00:00 UTC.
local PATCH = { { C.AdventClient, { { "pill.Activated:Connect(function()\n	if modal.isOpen() then modal.close() else openWindow() end\nend)\n", [[
pill.Activated:Connect(function()
	if modal.isOpen() then modal.close() else openWindow() end
end)
-- (after Christmas, switch IconXmas) Shared/UI/IconMenus/Xmas draws the Calendar tab
if require(Shared.Config.GlowUI).On("IconXmas") then
	local screen = require(Shared.UI.IconMenus.Xmas).Start({ modal = modal, days = Advent.Days, prize = (Advent.Rewards[Advent.Days].name or "Big gift") .. "!", inviteCanes = Advent.InviteCanes, canes = canesNow, openTab = openTab,
		tab = function()
			for id, p in pairs(pages) do if p.Visible then return id end end
			return "Calendar"
		end,
		state = function(day)
			local _, claimed = xmas()
			return Advent.State(day, claimed)
		end,
		left = function() return "In " .. hm(math.max(0, Advent.DateOf(Advent.Days) - Advent.Today() - 1) * 86400 + Advent.SecondsToNext()) end,
		open = function(day)
			local _, claimed = xmas()
			if Advent.State(day, claimed) == "ready" then remote:FireServer("Claim", day) return end
			Audio.Denied()
			local gift = Advent.Rewards[day]
			Notify.Reward("DAY " .. day .. (if gift and gift.name then ": " .. gift.name else ""), "Opens in " .. hm((Advent.DateOf(day) - Advent.Today() - 1) * 86400 + Advent.SecondsToNext()), "lock", Colors.Muted)
		end,
		openAll = function() remote:FireServer("ClaimAll") end,
		how = function()
			player:SetAttribute("OpenWinterLifts", nil)
			player:SetAttribute("OpenWinterLifts", os.clock())
		end,
		invite = function() UIBus.InviteFriends:Fire() end })
	calendarPage:GetPropertyChangedSignal("Visible"):Connect(screen.refresh)
	local before = refresh
	refresh = function()
		before()
		screen.refresh()
	end
end
]] } } } }
