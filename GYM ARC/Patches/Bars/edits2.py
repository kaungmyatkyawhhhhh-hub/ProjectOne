# Bars part 2 (owner 10 Dec late + founder): max load per bar, bend + whip, creak refusal, faster prices, old-save bars.
E = []
def add(p, f, r, t): E.append((p, f, r, t))

CFG = "RS.Shared.Config.Bars"
add(CFG, '''	{ index = 1, id = "Iron", name = "IRON BAR", price = 15000, speed = 0.05, openAt = 0,''',
         '''	{ index = 1, id = "Iron", name = "IRON BAR", price = 1500, speed = 0.05, openAt = 0,''', "c1")
add(CFG, '''name = "TITANIUM BAR", price = 60000, speed = 0.10, openAt = 3,''', '''name = "TITANIUM BAR", price = 12000, speed = 0.10, openAt = 0,''', "c2")
add(CFG, '''name = "EMBER BAR", price = 150000, speed = 0.15, openAt = 5,''', '''name = "EMBER BAR", price = 50000, speed = 0.15, openAt = 0,''', "c3")
add(CFG, '''name = "FROST PRISM BAR", price = 350000, speed = 0.20, openAt = 7,''', '''name = "FROST PRISM BAR", price = 120000, speed = 0.20, openAt = 0,''', "c4")
add(CFG, "return Bars\n", '''-- (10 Dec late, owner: "make bars handle only a specific amount of weight like realistic") each bar has a MAX LOAD on a
-- barbell: the machine's own top weight step for the heaviest plate band the bar is made for (Steel: the 100s, Iron: up to
-- the 140s, Titanium: the 180s, Ember: the 220s, Frost Prism: everything). Past it the plate won't go on (PlateRack: creak,
-- strain, "IRON BAR MAX 591 LB · GET A STRONGER BAR"; MachineService checks it too). Nothing ever breaks. Prices from
-- Calc/bars_ladder.py: bought at ~11 / 44 / 104 / 249 min, always long before the plate that needs the bar.
Bars.BandTop = { [0] = 1, 3, 5, 7, 8 } -- [bar] = the heaviest plate tier it takes fully loaded
-- a barbell (plates on a bar: the bench / squat / deadlift / press / row and the sled machines)
function Bars.Applies(machine): boolean
	return type(machine) == "table" and machine.plateKind == "Bar" and not machine.dumbbell and machine.plateBase ~= nil and machine.tiers ~= nil
end
-- the heaviest weight step bar k takes on this machine
function Bars.LimitIndex(machine, k: number): number
	local PlateTiers = require(script.Parent.PlateTiers)
	local top = Bars.BandTop[math.clamp(math.floor(tonumber(k) or 0), 0, Bars.Count)]
	if top >= PlateTiers.Count then return #machine.tiers end
	return math.clamp(machine.plateBase + top * PlateTiers.Steps, 1, #machine.tiers)
end
function Bars.LimitWeight(machine, k: number): number
	if (tonumber(k) or 0) >= Bars.Count then return math.huge end
	local t = machine.tiers[Bars.LimitIndex(machine, k)]
	return t and t.weight or math.huge
end
-- the bar a save needs for the plates it owns (old saves get it free once: PlayerData.ApplyBar)
function Bars.NeededFor(platesOwned: number): number
	for k = 0, Bars.Count do
		if Bars.BandTop[k] >= platesOwned then return k end
	end
	return Bars.Count
end
return Bars
''', "c-limit")

# PlayerData.ApplyBar: old saves get the bar their plates need, once
PD = "SSS.Server.PlayerData"
add(PD, '''	local Bars = require(Config.Bars)
	local k = Bars.Owned(data)
	player:SetAttribute("BarTier", if k > 0 then k else nil)''', '''	local Bars = require(Config.Bars)
	-- (10 Dec late, BARS max load) a save from before the bars that already owns heavy plates gets the bar those plates
	-- need, free, once (no one loses a load they could put on before)
	if not data.barGrant then
		data.barGrant = true
		local need = Bars.NeededFor(require(Config.PlateTiers).Owned(data))
		if need > Bars.Owned(data) then
			data.bar = need
			replicate(player, { "bar" }, need)
			pcall(Analytics.EventFields, player, "BarGranted", need, { "Grant:OldSave" })
		end
	end
	local k = Bars.Owned(data)
	player:SetAttribute("BarTier", if k > 0 then k else nil)''', "pd-grant")

# MachineService: never past the bar's max
MS = "SSS.Server.MachineService"
add(MS, '''	if index > Machines.LoadTier(machine, progress, level, plates, inTutorial(data)) then return end -- (6 Dec: load freely; lifting checks TOO HEAVY)
''', '''	if index > Machines.LoadTier(machine, progress, level, plates, inTutorial(data)) then return end -- (6 Dec: load freely; lifting checks TOO HEAVY)
	do -- (10 Dec late, BARS) never past your bar's max load (Config/Bars)
		local BarsC = require(game:GetService("ReplicatedStorage").Shared.Config.Bars)
		if BarsC.Applies(machine) and index > BarsC.LimitIndex(machine, BarsC.Owned(data)) then return end
	end
''', "ms-select")
add(MS, '''		local cap = Machines.PlateCap(session.machine) -- (10 Dec) body-weight stations: 3 plates, no sleeve
''', '''		local cap = Machines.PlateCap(session.machine) -- (10 Dec) body-weight stations: 3 plates, no sleeve
		-- (10 Dec late, BARS) a barbell's plates stop at your bar's max load (Config/Bars)
		local BarsC = require(game:GetService("ReplicatedStorage").Shared.Config.Bars)
		local limitW = if not cap and data and BarsC.Applies(session.machine) then BarsC.LimitWeight(session.machine, BarsC.Owned(data)) else nil
''', "ms-load1")
add(MS, '''				if not cap and not PlateLook.Fits(side) then break end
				table.insert(kept, entry)''', '''				if not cap and not PlateLook.Fits(side) then break end
				if limitW then
					local sum = 0
					for _, q in ipairs(side) do sum += q.lb end
					if session.machine.tiers[1].weight + 2 * sum > limitW + 1e-6 then break end
				end
				table.insert(kept, entry)''', "ms-load2")

# PlateRack: work/load never past the bar's max; the refusal
PR = "RS.Shared.UI.PlateRack"
add(PR, '''	local load = Machines.LoadTier(machine, progress, level, access, tutorial)
''', '''	local load = Machines.LoadTier(machine, progress, level, access, tutorial)
	-- (10 Dec late, BARS) a barbell takes up to your bar's max load (Config/Bars): LOAD BEST and the steps stop there
	local Bars = require(Shared.Config.Bars)
	local barK = Bars.Owned(ClientData.Get())
	local limit = if Bars.Applies(machine) then Bars.LimitIndex(machine, barK) else nil
	if limit and barK < Bars.Count then work, load = math.min(work, limit), math.min(load, limit) else limit = nil end
''', "pr-state")
add(PR, '''view = ctx.view(), per = if pinStack then nil else perPlate(machine) }''',
        '''view = ctx.view(), per = if pinStack then nil else perPlate(machine), barK = barK, limit = limit }''', "pr-state2")
add(PR, '''			deny("BAR FULL")
			require(Shared.UI.Notify).Toast("BAR FULL", "Tap Remove Weight to take a plate off", "lock", Colors.Gold, "plateLocked")
			return
		end
''', '''			deny("BAR FULL")
			require(Shared.UI.Notify).Toast("BAR FULL", "Tap Remove Weight to take a plate off", "lock", Colors.Gold, "plateLocked")
			return
		end
		-- (10 Dec late, owner: "make bars handle only a specific amount of weight ... or it breaks") past your bar's max load:
		-- a creak, the bar strains (a quick hot flash), the plate stays off. Nothing breaks. One line + a tap = the Plate Shop.
		if s.per == 2 and s.limit and target > s.machine.tiers[s.limit].weight + 1e-6 then
			counts[plate.key] = before
			local Bars = require(Shared.Config.Bars)
			local name = Bars.Get(s.barK or 0).name
			local maxText = name .. " MAX " .. math.floor(s.machine.tiers[s.limit].weight + 0.5) .. " LB"
			deny(maxText .. " · GET A STRONGER BAR")
			pcall(function() Audio.Play2D("TruckCreak", { volume = 0.55 }) end)
			pcall(function()
				local model = ctx.current().model
				local shaft = model and model:FindFirstChild(s.machine.load or "Bar")
				if shaft and shaft:IsA("BasePart") then
					local was = shaft.Color
					shaft.Color = Color3.fromHex("#FF5A2A")
					task.delay(0.18, function() shaft.Color = was end)
				end
			end)
			require(Shared.UI.Notify).Reward(maxText, "GET A STRONGER BAR · TAP: PLATE SHOP", "lock", Colors.Orange, nil, "barMax", function()
				if ctx and ctx.forge then ctx.forge() end
			end)
			return
		end
''', "pr-refuse")

# PlateClient: the bend
PC = "SPS.PlateClient"
add(PC, '''	local legend = barLook(model) -- (9 Dec: the LEGEND BAR's colours; 10 Dec: or the lifter's bought bar, Config/Bars)
''', '''	local legend = barLook(model) -- (9 Dec: the LEGEND BAR's colours; 10 Dec: or the lifter's bought bar, Config/Bars)
	-- (10 Dec late, owner: "add the bar bending effect like powerlifters") the bar bends as the load nears its max (Config/Bars):
	-- each side droops from its collar, up to ~3.5 degrees at the max. BarFlex (0..1, local) lets MachineClient whip it at
	-- the turn of each rep.
	local theta = 0
	if (machine.load or "Bar") == "Bar" and Bars.Applies(machine) then
		local userId = model:GetAttribute("UserId")
		local who = type(userId) == "number" and Players:GetPlayerByUserId(userId)
		local k = if who then tonumber(who:GetAttribute("BarTier")) or 0 else 0
		local limit = Bars.LimitWeight(machine, k)
		local total = machine.tiers[1].weight
		for _, p in ipairs(list) do total += 2 * (p.lb or 0) end
		local flex = if limit < math.huge then math.clamp(total / limit, 0, 1) else math.clamp(total / 2525, 0, 1) * 0.6
		theta = math.rad(3.5) * flex ^ 2.5
		if model:GetAttribute("BarFlex") ~= flex then model:SetAttribute("BarFlex", flex) end
	end
''', "pc-bend")
add(PC, '''		local turn = if side < 0 then FLIP else CFrame.identity
''', '''		local turn = if side < 0 then FLIP else CFrame.identity
		local rest = if theta > 0 then rest * CFrame.new(side * sleeveStart, 0, 0) * CFrame.Angles(0, 0, -side * theta) * CFrame.new(-side * sleeveStart, 0, 0) else rest
''', "pc-bend2")

# MachineClient: the whip at the turn of each rep
MC = "SPS.MachineClient"
add(MC, '''local function placeBar(model, cframe)
	if bars.placed[model] == cframe or not cframe then return end''', '''local function placeBar(model, cframe)
	-- (10 Dec late, BARS) a whipping bar keeps moving for a moment after the bar stops
	if not cframe or (bars.placed[model] == cframe and not (bars.whip and bars.whip[model] and os.clock() - bars.whip[model].t < 0.8)) then return end''', "mc-whip0")
add(MC, '''	local list, cframes = { bar }, { cframe }
	for _, part in ipairs(parts) do
		local offset = plateOffsets[part]
		if offset and part.Parent then
			table.insert(list, part)
			table.insert(cframes, cframe * offset)
		end
	end''', '''	-- (10 Dec late, owner: "the bar bending effect like powerlifters") a heavy load (BarFlex from PlateClient: load / your
	-- bar's max) whips at the turn of each rep: the sides swing around their collars and settle in ~0.6 s
	local whip = nil
	local flex = model:GetAttribute("BarFlex")
	if type(flex) == "number" and flex > 0.55 then
		bars.whip = bars.whip or {}
		local w = bars.whip[model] or { y = cframe.Y, dir = 0, t = -1 }
		bars.whip[model] = w
		local dy = cframe.Y - w.y
		local dir = if dy > 0.002 then 1 elseif dy < -0.002 then -1 else w.dir
		if dir ~= w.dir and w.dir ~= 0 then w.t = os.clock() end
		w.y, w.dir = cframe.Y, dir
		local age = os.clock() - w.t
		if age >= 0 and age < 0.8 then whip = (flex - 0.55) / 0.45 * 0.05 * math.sin(age * 22) * math.exp(-age * 5) end
	end
	local s0 = model:GetAttribute("SleeveStart")
	s0 = if type(s0) == "number" then s0 else 3
	local list, cframes = { bar }, { cframe }
	for _, part in ipairs(parts) do
		local offset = plateOffsets[part]
		if offset and part.Parent then
			table.insert(list, part)
			if whip and math.abs(offset.X) > s0 * 0.8 then
				local side = if offset.X > 0 then 1 else -1
				table.insert(cframes, cframe * CFrame.new(side * s0, 0, 0) * CFrame.Angles(0, 0, -side * whip) * CFrame.new(-side * s0, 0, 0) * offset)
			else
				table.insert(cframes, cframe * offset)
			end
		end
	end''', "mc-whip")

# UI words: the perk you can see
FU = "SPS.PlateForgeUI"
add(FU, '''		barSpeed.Text = if k > 0 then "Reps +" .. pct(mine) .. "% faster" else "Normal rep speed"''',
        '''		barSpeed.Text = if k > 0 then "Heavier loads · reps +" .. pct(mine) .. "%" else "Takes loads up to the 100s"''', "fu1")
add(FU, '''			barNext.Text = "NEXT: " .. nb.name .. " · reps +" .. pct(nb) .. "% faster"''',
        '''			barNext.Text = "NEXT: " .. nb.name .. " · heavier loads, reps +" .. pct(nb) .. "%"''', "fu2")
add(FU, '''"Reps +" .. math.floor(b.speed * 100 + 0.5) .. "% faster on every lift!"''',
        '''"Heavier loads on every bar · reps +" .. math.floor(b.speed * 100 + 0.5) .. "% faster!"''', "fu3")
NG = "SPS.NextGoalClient"
add(NG, '''text = "Buy the " .. nb.name .. ": faster reps!"''', '''text = "Buy the " .. nb.name .. ": heavier loads!"''', "ng1")
add(NG, '''sub = "Reps +" .. math.floor(nb.speed * 100 + 0.5) .. "% faster"''', '''sub = "Heavier loads · reps +" .. math.floor(nb.speed * 100 + 0.5) .. "%"''', "ng2")

def lb(s):
    n = 2
    while ("]" + "=" * n + "]") in s or s.endswith("]" + "=" * (n - 1)): n += 1
    return "[" + "=" * n + "[" + ("\n" if s.startswith("\n") else "") + s + "]" + "=" * n + "]"
out = ['''-- apply_bars2.luau (generated by edits2.py, plates-too-heavy 10 Dec): BARS part 2. Run in Studio Edit.
local SES = game:GetService("ScriptEditorService")
local RS, SSS = game:GetService("ReplicatedStorage"), game:GetService("ServerScriptService")
local SPS = game:GetService("StarterPlayer").StarterPlayerScripts
local paths = { ["RS.Shared.Config.Bars"] = RS.Shared.Config.Bars, ["SSS.Server.PlayerData"] = SSS.Server.PlayerData,
	["SSS.Server.MachineService"] = SSS.Server.MachineService, ["RS.Shared.UI.PlateRack"] = RS.Shared.UI.PlateRack,
	["SPS.PlateClient"] = SPS.PlateClient, ["SPS.MachineClient"] = SPS.MachineClient, ["SPS.PlateForgeUI"] = SPS.PlateForgeUI,
	["SPS.NextGoalClient"] = SPS.NextGoalClient }
local SS = game:GetService("ServerStorage")
if not SS:FindFirstChild("Bars2_Before10Dec") then
	local f = Instance.new("Folder") f.Name = "Bars2_Before10Dec"
	for _, s in pairs(paths) do s:Clone().Parent = f end
	f.Parent = SS
end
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
for k, s in pairs(paths) do
	local t = texts[k]
	local f, err = loadstring(t)
	assert(f, k .. " compile: " .. tostring(err))
end
for k, s in pairs(paths) do
	local t = texts[k]
	SES:UpdateSourceAsync(s, function() return t end)
end
return "applied " .. #edits .. " edits, all compile"
''')
open("apply_bars2.luau", "w", encoding="utf-8").write("".join(out))
print(len("".join(out)))
