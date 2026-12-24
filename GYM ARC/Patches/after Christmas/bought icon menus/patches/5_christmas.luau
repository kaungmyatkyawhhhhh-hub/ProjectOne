-- ONE screen of the icon menus. Run in Studio (Edit) through MCP execute_luau after 0_modules.luau. Every piece must be found exactly once, else nothing is written.
local S = game:GetService("ReplicatedStorage").Shared
local C = game:GetService("StarterPlayer").StarterPlayerScripts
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
local bad, ready = {}, {}
for _, item in ipairs(PATCH) do
	local where, src = item[1], item[1].Source
	for i, p in ipairs(item[2]) do
		local a, b = string.find(src, p[1], 1, true)
		if not a then table.insert(bad, where:GetFullName() .. " piece " .. i .. ": not found")
		elseif string.find(src, p[2], 1, true) then table.insert(bad, where:GetFullName() .. " piece " .. i .. ": already in")
		elseif string.find(src, p[1], b + 1, true) then table.insert(bad, where:GetFullName() .. " piece " .. i .. ": found twice")
		else src = string.sub(src, 1, a - 1) .. p[2] .. string.sub(src, b + 1) end
	end
	local ok, err = loadstring(src)
	if not ok then table.insert(bad, where:GetFullName() .. ": " .. tostring(err)) end
	table.insert(ready, { where, src })
end
if #bad > 0 then return "NOTHING WRITTEN\n" .. table.concat(bad, "\n") end
for _, r in ipairs(ready) do
	-- (a script over 200,000 letters cannot be set through .Source)
	if #r[2] >= 200000 then game:GetService("ScriptEditorService"):UpdateSourceAsync(r[1], function() return r[2] end) else r[1].Source = r[2] end
end
return "patched " .. #ready .. " scripts"
