-- Offline: lune run test_boss_prompt_and_new_look_faults.luau <place folder> <this folder>. Patches 6, 7 and 9 first (as in the place), then 10.
local fs, luau, process = require("@lune/fs"), require("@lune/luau"), require("@lune/process")
local D, HERE = process.args[1] .. "/", process.args[2] .. "/"
local bad = 0
local function ok(what, pass) print((if pass then "PASS " else "FAIL ") .. what) if not pass then bad += 1 end end
local byPath, before = {}, {}
for line in fs.readFile(D .. "index.txt"):gmatch("[^\r\n]+") do
	local n, path = line:match("^(%d+)\t%S+\t(.+)$")
	if path and (path:find("^StarterPlayer") or path:find("^ReplicatedStorage")) then
		local at, file = byPath, D .. "src/" .. n .. ".luau"
		for part in path:gmatch("[^%.]+") do at[part] = at[part] or { GetFullName = function() return path end } at = at[part] end
		if fs.isFile(file) then at.Source = fs.readFile(file) at.Name = path:match("[^%.]+$") end
	end
end
-- (the offline compiler has the 200-locals limit too: a script it refuses untouched cannot be judged here)
local env = { game = byPath, loadstring = function(s)
	local good, f = pcall(luau.compile, s, { optimizationLevel = 0, debugLevel = 0 })
	if good then return f end
	f = tostring(f):match("[^\n]+")
	if f:find("exceeded limit") or f:find("Out of") then print("NOT COMPILED HERE (limit, Studio must): " .. f) return true end
	return nil, f end }
local C, UI = byPath.StarterPlayer.StarterPlayerScripts, byPath.ReplicatedStorage.Shared.UI
for _, s in { C.StoryClient, UI.GlowBody, UI.GlowStore, UI.Kit } do before[s] = s.Source assert(env.loadstring(s.Source)) end -- (untouched: which ones hit the limit)
UI.FindFirstChild = function(t, n) return rawget(t, n) end
env.Instance = { new = function() return setmetatable({}, { __newindex = function(t, k, v) rawset(t, k, v) if k == "Parent" then v[t.Name] = t end end }) end }
luau.load(fs.readFile(HERE .. "4_prompts_phone_home.luau"), { environment = env })() -- (this copy is from before patches 4 to 6)
for _, name in { "7_christmas_tile_goal_phone", "8_first_trainer_card_items_tour", "9_offer_off_home_daily_words", "10_boss_prompt_and_new_look_faults" } do
	if name:sub(1, 1) == "9" then luau.load(fs.readFile(HERE .. "6_offer_and_workout_card.luau"), { environment = env })() end
	luau.load(fs.readFile(HERE .. name .. ".luau"), { environment = env })()
	print("applied " .. name)
end
assert(not pcall(function() luau.load(fs.readFile(HERE .. "10_boss_prompt_and_new_look_faults.luau"), { environment = env })() end), "a second run must stop")

-- every boss, with his real needs: the table's words against the match's rule (ArmWrestle's server check is Story.NeedMet)
do
	local story = byPath.ReplicatedStorage.Shared.Config.Story.Source
	local bosses, totals = {}, {}
	for name, n in story:match("Story.GateTotals = (%b{})"):gmatch("(%a+) = (%d+)") do totals[name] = tonumber(n) end
	for spurts, name in story:gmatch('need = { spurts = (%d+) }[^\n]-statId = "beat(%a+)"') do table.insert(bosses, { id = name, need = { spurts = tonumber(spurts), total = totals[name] } }) end
	assert(#bosses == 6, #bosses)
	for name, src in { before = before[C.StoryClient], after = C.StoryClient.Source } do
		local a = src:find("for _, bully in ipairs(Story.Bullies) do\n\t\t\t\tlocal r = roamerOf(bully.id)", 1, true)
		local _, b = src:find("\t\t\t\tlocal glow = r:FindFirstChild(\"NextBossGlow\")\n", a, true)
		local wrong, n = {}, 0
		for _, boss in bosses do for _, hidden in { true, false } do for _, beaten in { true, false } do for _, sp in { boss.need.spurts - 1, boss.need.spurts } do for _, tot in { 0, 5000 } do
			local met = sp >= boss.need.spurts and tot >= (boss.need.total or 0)
			local tablePrompt = { ActionText = "Arm Wrestle", Parent = 1 }
			local hrp = { FindFirstChild = function() return { ActionText = "" } end }
			local r = { FindFirstChild = function(_, k) return if k == "HumanoidRootPart" then hrp else nil end, GetPivot = function() return { Position = 0 } end }
			luau.load(src:sub(a, b) .. "\tend", { environment = setmetatable({ Story = { Bullies = { boss }, Beaten = function() return beaten end, NeedMet = function() return met end, TotalOf = function() return tot end },
				d = {}, lockedNow = {}, roamerHidden = { [boss.id] = hidden }, mine = { [boss.id] = { prompt = tablePrompt } }, roamerOf = function() return r end, tagGui = { FindFirstChild = function() return nil end },
				Color3 = { fromHex = function() return 1 end }, player = {}, Shared = { Config = {} }, tauntAt = {}, require = function() return { Commas = tostring } end }, { __index = getfenv() }) })()
			n += 1
			if (tablePrompt.ActionText == "Arm Wrestle") ~= met then wrong[boss.id] = (wrong[boss.id] or 0) + 1 end
		end end end end end
		local list, sum = {}, 0
		for id, c in wrong do table.insert(list, id .. " " .. c) sum += c end
		table.sort(list)
		print(name, n .. " cases, wrong: " .. (if sum > 0 then table.concat(list, ", ") else "none"))
		if name == "before" then ok("some tables lied before", sum > 0) else ok("all six tables tell the match's rule", sum == 0) end
	end
end

-- the boss: his roaming body is hidden (he waits at his table), Growth Spurt 1 is done
for name, src in { before = before[C.StoryClient], after = C.StoryClient.Source } do
	local a = src:find("for _, bully in ipairs(Story.Bullies) do\n\t\t\t\tlocal r = roamerOf(bully.id)", 1, true)
	local _, b = src:find("\t\t\t\t\tcontinue\n\t\t\t\tend\n", a, true)
	for _, body in { true, false } do
		for spurts = 0, 1 do
			local atTable, roaming = { ActionText = "Locked · Growth Spurt 1", Parent = 1 }, { ActionText = "" }
			local hrp = { FindFirstChild = function(_, n) return if n == "BossPrompt" then roaming else nil end }
			local r = if body then { FindFirstChild = function(_, n) return if n == "HumanoidRootPart" then hrp else nil end } else nil
			luau.load(src:sub(a, b) .. "\tend", { environment = setmetatable({ Story = { Bullies = { { id = "Sam", need = { spurts = 1 } } }, Beaten = function() return false end,
				NeedMet = function() return spurts >= 1 end, TotalOf = function() return 0 end }, d = {}, lockedNow = {}, roamerHidden = { Sam = true }, mine = { Sam = { prompt = atTable } },
				roamerOf = function() return r end, tagGui = { FindFirstChild = function() return nil end } }, { __index = getfenv() }) })()
			local want = if spurts >= 1 then "Arm Wrestle" else "Locked · Growth Spurt 1"
			local case = name .. ", spurt " .. spurts .. (if body then "" else ", no roaming body") .. ": table says " .. atTable.ActionText
			if name == "before" and spurts == 1 then ok(case .. " (the fault)", atTable.ActionText ~= want) else ok(case, atTable.ActionText == want) end
		end
	end
end

-- My Body, phone: the cards' last edge against the green button's top (355 - 25 = 330), the height's right end against the hair (body centre - 36)
for name, src in { before = before[UI.GlowBody], after = UI.GlowBody.Source } do
	local ch = tonumber(src:match("236 else 302, if ph then (%d+) else 166"))
	local y0, step = src:match("%(if ph then (%d+) %+ i %% 3 %* (%d+) else")
	local last = tonumber(y0) + 2 * tonumber(step) + ch
	local tag, tagH = src:match('Name = "Next", Position = UDim2.fromOffset%(12, (%d+)%), Size = UDim2.fromOffset%(88, (%d+)%)')
	local pic = tonumber(src:match("Vector2.new%(pw, if ph then (%d+) else 130%)"))
	print(("%s: cards end at %d, button starts at 330; tag ends %d, bar starts %d; picture top %d"):format(name, last, tonumber(tag) + tonumber(tagH), ch - 16, ch - 22 - pic))
	if name == "before" then ok("the button covered the last cards before", last > 330) continue end
	ok("the cards end above the button", last < 330) ok("cards do not touch", tonumber(step) > ch) ok("tag clear of the bar", tonumber(tag) + tonumber(tagH) <= ch - 16) ok("picture inside its card", ch - 22 - pic >= 0)
	ok("numbers have a %", src:find('1e-4) .. "%"', 1, true) ~= nil)
	ok("height sits under the title, above the cards", src:find("UDim2.fromOffset(titleX, 31)", 1, true) ~= nil and 31 + 16 * 1.22 <= tonumber(y0))
end
-- the Arm Wrestling window (330 + 10, may grow to 400 + 10) on a phone 844x390, real scale 1, bar 58: a switched-off screen reads 600 high
for name, src in { before = before[UI.Kit], after = UI.Kit.Source } do
	local a = src:find("\tlocal function fitHeight()\n", 1, true)
	local _, b = src:find("\n\tend\n", a, true)
	local group, gui = {}, { Enabled = false }
	local root = { AbsoluteSize = { X = 800, Y = 600 }, Size = { Y = { Scale = 1, Offset = 0 } } }
	local e = setmetatable({ spec = { maxHeight = 400 }, height = 340, width = 740, root = root, gui = gui, group = group, shade = {}, UDim2 = { fromOffset = function(_, y) return y end },
		Kit = { Scale = function() return 1 end, UnderTopbar = function() return 58 end, PanelScale = 0.9, HeaderExtra = 10, Base = { Y = 390 } },
		Layout = { Screen = function() return { X = 844, Y = 390 } end, Set = function(o, k, v) o[k] = v end } }, { __index = getfenv() })
	luau.load(src:sub(a, b) .. "\tfitHeight()", { environment = e })()
	local bottom = 195 + 29 + group.Size * 0.9 / 2
	print(("%s: window %d high, its bottom at %d of 390"):format(name, group.Size, bottom))
	if name == "before" then ok("it hung off the bottom before", bottom > 390) else ok("it fits", bottom <= 390) end
end
print(if bad == 0 then "TEST PASS" else "TEST FAIL " .. bad)
