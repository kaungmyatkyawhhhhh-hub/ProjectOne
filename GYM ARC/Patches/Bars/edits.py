# Builds apply_bars_full.luau: every edit = (script path, anchor, replacement). Anchors must be unique (checked in Studio).
E = []
def add(path, find, repl, tag): E.append((path, find, repl, tag))

# DataTemplate
add("SSS.Server.DataTemplate",
"\t\tplateTiers = 0, -- (7 Nov part 9) PLATE TIERS bought (Config/PlateTiers: 0 = STANDARD only .. 6 = DIAMOND)\n",
"\t\tplateTiers = 0, -- (7 Nov part 9) PLATE TIERS bought (Config/PlateTiers: 0 = STANDARD only .. 6 = DIAMOND)\n"
"\t\tbar = 0, -- (10 Dec, BARS) the best bar owned (Config/Bars: 0 = the free Steel bar .. 4 = Frost Prism): reps go faster\n", "template")

# PlayerData: join hook + ApplyBar + BuyBar
add("SSS.Server.PlayerData",
"PlayerData.Loaded = loadedEvent.Event -- (player, data)\n",
"PlayerData.Loaded = loadedEvent.Event -- (player, data)\n"
"-- (10 Dec, BARS) the bought bar's rep speed on join (PlayerData.ApplyBar, below)\n"
"PlayerData.Loaded:Connect(function(player) task.defer(function() pcall(PlayerData.ApplyBar, player) end) end)\n", "pd-join")
add("SSS.Server.PlayerData",
"-- Adds XP to one muscle, levelling up until the Growth Spurt cap. Returns levels gained.\n",
'''-- (10 Dec, plates-vip: UPGRADEABLE BARS, founder-approved; vault "2026-12-10 Upgradeable bars - design") a bar ONLY makes
-- reps faster: the BoostService source "Bar" (repSpeed multiplies with Pre-Workout like every rep speed source; no ceiling,
-- so a paid boost never shrinks; MachineService's rep guard scales with BoostService.RepSpeed). It never gates a plate.
-- BarTier (a player attribute) = the bar's look on the lifter's barbell (PlateClient).
function PlayerData.ApplyBar(player)
	local data = PlayerData.Get(player)
	if not data or not player.Parent then return end
	local Bars = require(Config.Bars)
	local k = Bars.Owned(data)
	player:SetAttribute("BarTier", if k > 0 then k else nil)
	require(script.Parent.BoostService).SetPlayer(player, "Bar", if k > 0 then { repSpeed = Bars.Speed(k) } else nil)
end
-- buy the next bar: coins only, in order, once its plates are owned (Bars.Next). Returns ok, fail text.
function PlayerData.BuyBar(player, id): (boolean, string?)
	local data = PlayerData.Get(player)
	if not data or type(id) ~= "string" then return false, nil end
	local Bars = require(Config.Bars)
	local bar = Bars.ById[(string.gsub(id, "^Bar", ""))]
	if not bar then return false, "That bar isn't in the shop. Close the shop and open it again." end
	local owned = Bars.Owned(data)
	if bar.index <= owned then return false, "You already own the " .. bar.name .. "." end
	local nextBar, open = Bars.Next(data)
	if not nextBar or bar.index ~= nextBar.index then return false, "Buy the " .. Bars.List[owned + 1].name .. " first." end
	if not open then
		local PlateTiers = require(Config.PlateTiers)
		local need = PlateTiers.List[bar.openAt]
		return false, "The " .. bar.name .. " opens after " .. (need and need.name or "more") .. " plates."
	end
	if not PlayerData.SpendCoins(player, bar.price, "Shop:Bar") then
		return false, "Not enough coins: the " .. bar.name .. " costs " .. bar.price .. "."
	end
	data.bar = bar.index
	replicate(player, { "bar" }, bar.index)
	PlayerData.ApplyBar(player)
	pcall(Analytics.EventFields, player, "BarBought", bar.index, { "Shop:Bar", "bar=" .. bar.id, "price=" .. bar.price })
	return true, nil
end

-- Adds XP to one muscle, levelling up until the Growth Spurt cap. Returns levels gained.
''', "pd-buy")

# PumpShopService: the Bars section
add("SSS.Server.PumpShopService",
"\tif section == \"Plates\" then\n\t\t-- (5 Dec decision",
'''	if section == "Bars" then
		-- (10 Dec, plates-vip: BARS) the BARS row of Coach Dex's PLATES tab: coins only, open to everyone like the plates
		if shopId ~= "Coach" and shopId ~= "Forge" then return end
		local ok, failText = PlayerData.BuyBar(player, id)
		if ok then send(player, "Bought", { section = "Bars", id = id }) else fail(player, failText or "Couldn't buy that bar. Try again in a moment.") end
		return
	end
	if section == "Plates" then
		-- (5 Dec decision''', "shop-buy")

# PlateForgeUI: the BARS row
add("SPS.PlateForgeUI",
"local function totalExp(): number\n",
'''-- (10 Dec, plates-vip: UPGRADEABLE BARS, founder-approved) the BARS row under the plates: your bar and the next one. A bar
-- only makes reps faster on every lift (Config/Bars); it never gates a plate. Kit card, plain text, one Kit.Button.
local Bars = require(Shared.Config.Bars)
local refreshBars
do
	local barsCard = Kit.Card({ Name = "Bars", Position = UDim2.fromOffset(236, 264), Size = UDim2.new(0, 238, 1, -264), Parent = body })
	Kit.Text({ Name = "Head", Text = "YOUR BAR", Font = "Label", TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(10, 5), Size = UDim2.new(1, -120, 0, 12), Parent = barsCard })
	local barName = Kit.Text({ Name = "BarName", Text = "", Font = "Title", TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(10, 18), Size = UDim2.new(1, -120, 0, 17), Parent = barsCard })
	barName:SetAttribute("KeepColor", true)
	Kit.Fit(barName, 14, 9)
	local barSpeed = Kit.Text({ Name = "Speed", Text = "", Font = "Strong", TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(10, 36), Size = UDim2.new(1, -120, 0, 14), Parent = barsCard })
	barSpeed:SetAttribute("KeepColor", true)
	local barNext = Kit.Text({ Name = "Next", Text = "", Font = "Label", TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(10, 54), Size = UDim2.new(1, -20, 0, 13), Parent = barsCard })
	Kit.Fit(barNext, 10, 8)
	local barBuy = Kit.Button("Green", "Buy", { Name = "BuyBar", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 8) }, { height = 34, width = 100, textSize = 13 })
	barBuy.Parent = barsCard
	local barAction, lastBarBuy = nil, -math.huge
	barBuy.Activated:Connect(function()
		if not barAction or os.clock() - lastBarBuy < 0.8 then
			if not barAction then Audio.Denied() end
			return
		end
		lastBarBuy = os.clock()
		barAction()
	end)
	local function pct(b) return math.floor(b.speed * 100 + 0.5) end
	function refreshBars()
		local d = data()
		local k = Bars.Owned(d)
		local mine = Bars.Get(k)
		barName.Text, barName.TextColor3 = mine.name, Color3.fromHex(mine.ui)
		barSpeed.Text = if k > 0 then "Reps +" .. pct(mine) .. "% faster" else "Normal rep speed"
		barSpeed.TextColor3 = if k > 0 then Colors.Green else Colors.Text
		local nb, open = Bars.Next(d)
		barAction = nil
		if not nb then
			barNext.Text = "The best bar in the gym"
			Kit.SetButton(barBuy, "Disabled", "MAX")
		else
			barNext.Text = "NEXT: " .. nb.name .. " · reps +" .. pct(nb) .. "% faster"
			if not open then
				local need = PlateTiers.List[nb.openAt]
				Kit.SetButton(barBuy, "Disabled", "After " .. (need and need.name or "more") .. " plates")
			elseif coins() < nb.price then
				Kit.SetButton(barBuy, "Disabled", "Need " .. commas(nb.price - coins()) .. " more")
			else
				Kit.SetButton(barBuy, "Green", "Buy " .. commas(nb.price))
				local id = "Bar" .. nb.id
				barAction = function() remote:FireServer("Buy", "Coach", "Bars", id) end
			end
		end
		local bl = barBuy:FindFirstChild("Label")
		if bl then Kit.Fit(bl, 13, 8) end
	end
end

local function totalExp(): number
''', "forge-row")
add("SPS.PlateForgeUI",
"\tlocal bl = buyButton:FindFirstChild(\"Label\")\n\tif bl then Kit.Fit(bl, 16, 9) end\nend\n",
"\tlocal bl = buyButton:FindFirstChild(\"Label\")\n\tif bl then Kit.Fit(bl, 16, 9) end\n\tpcall(refreshBars) -- (10 Dec, BARS)\nend\n", "forge-refresh")
add("SPS.PlateForgeUI",
'key == "growthSpurts") then refresh() end',
'key == "growthSpurts" or key == "bar") then refresh() end', "forge-changed")
add("SPS.PlateForgeUI",
'remote.OnClientEvent:Connect(function(kind, info)\n\tif kind ~= "Bought"',
'''remote.OnClientEvent:Connect(function(kind, info)
	-- (10 Dec, BARS) a bar bought: one toast (it answers your own tap), the row refreshes
	if kind == "Bought" and type(info) == "table" and info.section == "Bars" then
		local b = Bars.ById[(string.gsub(tostring(info.id), "^Bar", ""))]
		if b then Notify.Toast(b.name, "Reps +" .. math.floor(b.speed * 100 + 0.5) .. "% faster on every lift!", "dumbbell", Color3.fromHex(b.ui), "barBought") end
		if isShown() then refresh() end
		return
	end
	if kind ~= "Bought"''', "forge-bought")

# NextGoalClient: the PLATE SHOP card hint for a bar
add("SPS.NextGoalClient",
"return ok and PlateArt.Images[\"tier\" .. (owned + 1)] or nil end)() }\n\t\tend\n",
'''return ok and PlateArt.Images["tier" .. (owned + 1)] or nil end)() }
		end
		-- (10 Dec, plates-vip: BARS) the next bar once you can buy it now (the same card, other words; a plate comes first)
		local okB, Bars = pcall(require, Shared.Config.Bars)
		if okB then
			local nb, open = Bars.Next(data)
			if nb and open and (data.coins or 0) >= nb.price then
				return { kind = "forge", title = "PLATE SHOP", text = "Buy the " .. nb.name .. ": faster reps!", foot = "TAP: GO TO PLATE SHOP",
					head = nb.name, sub = "Reps +" .. math.floor(nb.speed * 100 + 0.5) .. "% faster", button = "GO TO PLATE SHOP", icon = "dumbbell" }
			end
		end
''', "goal")

# PlateClient: the bar's look
add("SPS.PlateClient",
"-- the machine's own shaft part, gold while a legend lifts (its own colour kept in PreLegendColor)\nlocal function tintShaft(model, machine, on: boolean)\n\tlocal bar = model:FindFirstChild((machine and machine.load) or \"Bar\")\n\tif not (bar and bar:IsA(\"BasePart\")) then return end\n\tlocal saved = bar:GetAttribute(\"PreLegendColor\")\n\tif on then\n\t\tif saved == nil then bar:SetAttribute(\"PreLegendColor\", bar.Color) end\n\t\tbar.Color = Color3.fromHex(LEGEND.shaft)\n\telseif typeof(saved) == \"Color3\" then\n\t\tbar.Color = saved\n\t\tbar:SetAttribute(\"PreLegendColor\", nil)\n\tend\nend\n",
'''-- (10 Dec, plates-vip: BARS) the look of the lifter's bar: the LEGEND BAR first, else their bought bar (the player attribute
-- BarTier, Config/Bars), else nil (the gym's own chrome). Returns the look table and its key part.
local Bars = require(Shared.Config.Bars)
local function barLook(model)
	if legendOn(model) then return LEGEND, "LEGEND" end
	local userId = model:GetAttribute("UserId")
	local who = type(userId) == "number" and Players:GetPlayerByUserId(userId)
	local k = if who then tonumber(who:GetAttribute("BarTier")) or 0 else 0
	local b = Bars.List[k]
	if b then return b, "BAR" .. k end
	return nil, ""
end
-- the machine's own shaft part in the bar's colour (and material) while its lifter's bar has a look (its own kept in
-- PreLegendColor / PreBarMaterial)
local function tintShaft(model, machine, look)
	local bar = model:FindFirstChild((machine and machine.load) or "Bar")
	if not (bar and bar:IsA("BasePart")) then return end
	local saved = bar:GetAttribute("PreLegendColor")
	if look then
		if saved == nil then
			bar:SetAttribute("PreLegendColor", bar.Color)
			bar:SetAttribute("PreBarMaterial", bar.Material.Name)
		end
		bar.Color = Color3.fromHex(look.shaft)
		local mat = look.shaftMaterial or bar:GetAttribute("PreBarMaterial")
		if type(mat) == "string" and Enum.Material[mat] then bar.Material = Enum.Material[mat] end
	elseif typeof(saved) == "Color3" then
		bar.Color = saved
		local mat = bar:GetAttribute("PreBarMaterial")
		if type(mat) == "string" then pcall(function() bar.Material = Enum.Material[mat] end) end
		bar:SetAttribute("PreLegendColor", nil)
		bar:SetAttribute("PreBarMaterial", nil)
	end
end
''', "pc-tint")
add("SPS.PlateClient",
"\tlocal legend = legendOn(model) -- (9 Dec: the LEGEND BAR's colours)\n",
"\tlocal legend = barLook(model) -- (9 Dec: the LEGEND BAR's colours; 10 Dec: or the lifter's bought bar, Config/Bars)\n", "pc-build")
add("SPS.PlateClient",
'\t\t\t\tlocal legend = machine.plateKind == "Bar" and legendOn(model)\n',
'\t\t\t\tlocal lookId = ""\n\t\t\t\tif machine.plateKind == "Bar" then local _, id = barLook(model) lookId = id end\n', "pc-key1")
add("SPS.PlateClient",
'if legend then "LEGEND" else "" }, "|")',
'lookId }, "|")', "pc-key2")
add("SPS.PlateClient",
'tintShaft(model, machine, key ~= nil and string.find(key, "LEGEND", 1, true) ~= nil)',
'tintShaft(model, machine, if key ~= nil then (barLook(model)) else nil)', "pc-tintcall")
for i in range(4):
    pass
REPLACE_ALL = [("SPS.PlateClient", "if legend then LEGEND.", "if legend then legend.", 4)]

def lb(s):
    n = 2
    while ("]" + "=" * n + "]") in s: n += 1
    return "[" + "=" * n + "[" + ("\n" if s.startswith("\n") else "") + s + "]" + "=" * n + "]"

bars_src = open("Bars.luau", encoding="utf-8").read()
out = ['''-- apply_bars_full.luau (generated by edits.py, plates-vip 10 Dec): UPGRADEABLE BARS. Run in Studio Edit.
local SES = game:GetService("ScriptEditorService")
local RS, SSS, SP = game:GetService("ReplicatedStorage"), game:GetService("ServerScriptService"), game:GetService("StarterPlayer")
local SPS = SP.StarterPlayerScripts
local paths = { ["SSS.Server.DataTemplate"] = SSS.Server.DataTemplate, ["SSS.Server.PlayerData"] = SSS.Server.PlayerData,
	["SSS.Server.PumpShopService"] = SSS.Server.PumpShopService, ["SPS.PlateForgeUI"] = SPS.PlateForgeUI,
	["SPS.NextGoalClient"] = SPS.NextGoalClient, ["SPS.PlateClient"] = SPS.PlateClient }
-- backup (once)
local SS = game:GetService("ServerStorage")
if not SS:FindFirstChild("Bars_Before10Dec") then
	local f = Instance.new("Folder") f.Name = "Bars_Before10Dec"
	for _, s in pairs(paths) do local c = s:Clone() c.Disabled = true pcall(function() c.Enabled = false end) c.Parent = f end
	f.Parent = SS
end
-- every anchor checked before anything is written
local texts = {}
for k, s in pairs(paths) do texts[k] = SES:GetEditorSource(s) end
local edits = {}
local function E(path, find, repl, tag) table.insert(edits, { path, find, repl, tag }) end
''']
for p, f, r, t in E:
    out.append(f"E({lb(p)}, {lb(f)}, {lb(r)}, {lb(t)})\n")
out.append('''for _, e in ipairs(edits) do
	local text = texts[e[1]]
	local a, b = string.find(text, e[2], 1, true)
	assert(a, e[4] .. ": anchor not found")
	assert(not string.find(text, e[2], b + 1, true), e[4] .. ": anchor twice")
	texts[e[1]] = string.sub(text, 1, a - 1) .. e[3] .. string.sub(text, b + 1)
end
''')
for p, f, r, n in REPLACE_ALL:
    out.append(f'''do
	local text, count = texts[{lb(p)}], 0
	local find, repl = {lb(f)}, {lb(r)}
	local i = 1
	while true do
		local a, b = string.find(text, find, i, true)
		if not a then break end
		text = string.sub(text, 1, a - 1) .. repl .. string.sub(text, b + 1)
		i = a + #repl
		count += 1
	end
	assert(count == {n}, "replace-all count " .. count)
	texts[{lb(p)}] = text
end
''')
out.append(f'''-- the config module
local cfg = RS.Shared.Config:FindFirstChild("Bars")
if not cfg then cfg = Instance.new("ModuleScript") cfg.Name = "Bars" cfg.Parent = RS.Shared.Config end
SES:UpdateSourceAsync(cfg, function() return {lb(bars_src)} end)
for k, s in pairs(paths) do
	local t = texts[k]
	SES:UpdateSourceAsync(s, function() return t end)
end
return "applied " .. #edits .. " edits + Config.Bars"
''')
open("apply_bars_full.luau", "w", encoding="utf-8").write("".join(out))
print(len("".join(out)))
