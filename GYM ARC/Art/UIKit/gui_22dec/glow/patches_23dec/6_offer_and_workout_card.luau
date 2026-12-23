-- 6. Two faults onboarding saw on v4752 (old look, PC). Run in Edit, once. All or nothing.
-- a) GYM BUDDY, COME BACK and "Your friend is lifting" step away while a window is open and come back afterwards.
-- b) The goal card (TODAY'S WORKOUT): its words stop before the minus and arrow buttons; long objectives take two lines.
local UI = game.ReplicatedStorage.Shared.UI
local C = game.StarterPlayer.StarterPlayerScripts
local function waits(name) return { '{ name = "' .. name .. '",', '{ name = "' .. name .. '", waits = true,' } end
local EDITS = {
	[C.FriendClient] = { waits("GymBuddyOffer") },
	[C.ComeBackClient] = { waits("ComeBackOffer") },
	[C.JoinFriendClient] = { waits("JoinFriendOffer") },
	[UI.MiniOffer] = { { "\tfunction api.IsShowing() return showing end\n", [[
	function api.IsShowing() return showing end
	-- (23 Dec, GYM BUDDY sat on the dumbbell window) waits = true: a card nobody asked for steps away while a window is open, and
	-- comes back ONCE, when no window, machine, moment or other card has the screen (dropped after 5 minutes)
	if spec.waits then
		local show, pending, endsAt, cameBack = api.Show, nil, 0, false
		local function windowUp(): boolean return player:GetAttribute("WindowOpen") == true end
		local function busy(): boolean
			return windowUp() or player:GetAttribute("OnMachine") == true or require(script.Parent.UIBus).MomentOn() or MiniOffer.AnyShowing()
		end
		local function waitFor(seconds: number)
			local mine = { seconds = seconds }
			pending = mine
			task.spawn(function()
				local clear = 0
				for _ = 1, 300 do
					task.wait(1)
					if pending ~= mine then return end
					clear = if busy() then 0 else clear + 1
					if clear >= 2 then
						pending, endsAt = nil, os.clock() + mine.seconds
						show(mine.seconds)
						return
					end
				end
				if pending == mine then pending = nil end
			end)
		end
		function api.Show(seconds: number?)
			local time = seconds or spec.seconds or 14
			cameBack = false
			if windowUp() then waitFor(time) return end
			pending, endsAt = nil, os.clock() + time
			show(time)
		end
		function api.Hide() pending = nil hide() end
		player:GetAttributeChangedSignal("WindowOpen"):Connect(function()
			if windowUp() and showing then
				local rest = math.max(endsAt - os.clock(), 6)
				hide()
				if not cameBack then cameBack = true waitFor(rest) end
			end
		end)
	end
]] } },
	[C.NextGoalClient] = {
		{ "Position = UDim2.fromOffset(49, 2), Size = UDim2.new(1, -49, 0, 14), Parent = top })\nlabelText:SetAttribute(\"AllowSmall\", true)\n",
			"Position = UDim2.fromOffset(45, 2), Size = UDim2.new(1, -45 - BUTTONS, 0, 14), Parent = top })\nlabelText:SetAttribute(\"AllowSmall\", true)\nKit.Fit(labelText, 12, 10)\n" },
		{ "Position = UDim2.fromOffset(49, 17), Size = UDim2.new(1, -49, 0, 22), Parent = top })\nKit.Fit(headText, 18, 12)",
			"TextYAlignment = Enum.TextYAlignment.Top, Position = UDim2.fromOffset(45, 17), Size = UDim2.new(1, -45 - BUTTONS, 0, 30), Parent = top })\nheadText:SetAttribute(\"AllowSmall\", true)\nKit.Fit(headText, 14, 10, 2)" },
		{ "local top = New(\"Frame\", { Name = \"Top\", LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 42),",
			"local BUTTONS = 24 -- (23 Dec: the words ran under the fold and next buttons) the room RightColumn's two small buttons take on the right\nlocal top = New(\"Frame\", { Name = \"Top\", LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 47)," },
		{ "\tlabelText.Text = goal.title\n", "\tlabelText.Text = (string.gsub(string.gsub(string.gsub(goal.title, \"TODAY'S WORKOUT\", \"WORKOUT\"), \"PR READY\", \"PR\"), \"NEXT LIFT RECORD\", \"LIFT RECORD\"):gsub(\"NEXT OPPONENT\", \"OPPONENT\"))\n" },
	},
}
local todo, out, problems = {}, {}, {}
for s, list in pairs(EDITS) do
	local src = s.Source
	for n, pair in ipairs(list) do
		local a, b = src:find(pair[1], 1, true)
		if not a or src:find(pair[1], b + 1, true) then table.insert(problems, s:GetFullName() .. " edit " .. n .. " matches " .. (if a then "twice" else "never"))
		else src = src:sub(1, a - 1) .. pair[2] .. src:sub(b + 1) end
	end
	local ok, err = loadstring(src)
	if not ok then table.insert(problems, s:GetFullName() .. " does not compile: " .. tostring(err)) end
	table.insert(todo, { s, src })
end
assert(#problems == 0, "nothing was changed:\n" .. table.concat(problems, "\n"))
for _, t in ipairs(todo) do t[1].Source = t[2] table.insert(out, t[1]:GetFullName()) end
return table.concat(out, "\n")
