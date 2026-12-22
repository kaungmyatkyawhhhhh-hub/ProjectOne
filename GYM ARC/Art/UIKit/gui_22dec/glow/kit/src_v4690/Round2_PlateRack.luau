local Players = game:GetService("Players")
-- PlateRack (4 Dec 2026, owner: "no hard cap" + "a plate system ... flexible like irl"; vault: "2026-12-04 GYM ARC - Reps less
-- repetitive (POWER RING)", DECISION A + B; layout from the rival study: Gym League's plate cards, Gym Monster's "- x0 +").
-- The weight card's LOAD PLATES button (MachineHud hud.rackOpen) opens THE PLATE RACK beside REP / PUMP, in place of the
-- weight card (it folds back when you lift: MachineClient's tryLift calls Close):
--   * the total weight big, the zone line ("GOOD WEIGHT · YOUR MAX 627 LB", green / orange / red),
--   * a card per plate: the plate in its colour, its weight, "- count +" (a pair on a bar, one plate on a stack): the
--     standard 45 / 25 / 10 / 5 (free) and, once the Gem update is out, the forged PLATE TIER you're on + the next one. A
--     tier you don't own is a dark card with a padlock in its colour: a tap opens the PLATE FORGE (never sold for Robux here).
--   * LOAD BEST (green: the working max, the server's MaxWeight) and CLEAR (red: the empty bar).
-- The count's total snaps to the heaviest ladder tier <= it (the save keeps a tier index: no migration), up to
-- Gains.Zones.Max x the working max (Machines.OverTier); more = "MAX OUT IT FIRST". The server checks it all again
-- (MachineService selectTier). Off on dumbbells, the treadmill and the Strongman stations.
-- MachineClient is at Luau's 200-local limit: it only calls Bind / Refresh / Close / Reset.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Machines = require(Shared.Config.Machines)
local Gains = require(Shared.Config.Gains)
local PlateTiers = require(Shared.Config.PlateTiers)
local PlateLook = require(Shared.PlateLook)
local ClientData = require(Shared.ClientData)
local Theme = require(Shared.UI.Theme)
local Kit = require(Shared.UI.Kit)
local Pieces = require(Shared.UI.Pieces)
local UIBus = require(Shared.UI.UIBus)
local Audio = require(Shared.Audio)
local Muscles = require(Shared.Config.Muscles)
local New, Colors = Theme.New, Theme.Colors

local PlateRack = {}
local ctx = nil -- MachineClient: { hud, current = fn, view = fn, select = fn(index), forge = fn, loadBest = fn, level = fn(machine), owned = fn }
local ZONE_COLOR = { Green = Colors.Green, Orange = Colors.Orange, Red = Colors.Red }
local STANDARD = { 45, 25, 10, 5 }
local BUMPER = { [45] = "Blue", [25] = "Yellow", [10] = "Green", [5] = "Steel" }

local W, PAD, COLS = 184, 8, 3
-- (6 Dec, owner: "the plate menu being scrollable like UTG is better") ONE column of big plates that scrolls, like
-- Untitled Gym Game's plate column: a fixed height shows ~4.5 plates (the cut one says "scroll"), REMOVE under it
-- (9 Dec, founder v3: "plates as a compact row ... never a tall column in the middle of the view") one strip at the
-- bottom, left of the REP column (Gym Star / Gym Monster rows): compact plate chips, sideways scroll, REMOVE at its left
local CARD_W, CARD_H, GAP = 62, 62, 6
local REMOVE_W, STRIP_PAD = 104, 6
local COLS = 1 -- plates a row
local SHOWN_ROWS = 4.5
local LOCKED_SHOWN = 5 -- (7 Dec, owner) locked plates listed after the ones you own
local BAR = 6 -- the scroll bar's lane
local PANEL_W = CARD_W + BAR + 12
-- (9 Dec, owner chose MOCK C: "powerlifter gui is clean") ONE slim list in the right column: REMOVE on top, then every
-- owned plate as a row (a kit button in the plate's colour, its plate art at the left end, the weight in big text, "x2"
-- only when 2+), the next locked plates under them; no panel, no frame. Up to 8 rows show at once (more scroll). On a
-- phone it stands just inside REP's column, its bottom on REP's bottom; on PC it is in the column between the stamina
-- bar and REP. A row is at least 36 screen px tall (owner rule, 667x375).
local ROW_H, ROW_GAP, MAX_ROWS, GLOW_PAD = 44, 6, 8, 8
-- (10 Dec, owner sent Power Lifters' plate list: "see how these look good while being clean"; on ours: "compact and ugly
-- ... gets mixed up with the plates and remove button and also the colors arent good") flat rows in clean saturated
-- plate colours inside ONE dark rounded container (thin scrollbar), a short plain red "Remove Weight" above it with a gap
local PL = {
	fill = { [5] = Color3.fromHex("#D9D9D9"), [10] = Color3.fromHex("#1FA34A"), [25] = Color3.fromHex("#E8C51A"), [45] = Color3.fromHex("#1E6FD9") },
	dark = Color3.fromHex("#3A3A3A"), locked = Color3.fromHex("#262626"), gold = Color3.fromHex("#C9A54A"), ink = Color3.fromHex("#2A2A2A"),
	box = Color3.fromHex("#141414"), red = Color3.fromHex("#D93A3A"),
	font = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.ExtraBold, Enum.FontStyle.Normal),
	PAD = 11, GAP = 9, REMOVE_GAP = 10,
}
local ui = nil      -- the panel's parts
local counts = {}   -- [key] = plates (pairs on a bar) the player has put on
local shownKey = nil
local open = false
local needOf -- (7 Dec) a locked plate's need line (below)

------------------------------------------------------------------------ rules
-- a pair on a bar, one plate on a stack; nil = no rack (dumbbells, treadmill, Strongman)
local function perPlate(machine): number?
	if not Machines.HasZones(machine) or machine.dumbbell then return nil end
	if machine.plateKind == "Bar" then return 2 end
	-- (9 Dec, B8 live bug: the Crunch Bench and Pull-Up Bar showed the 45 / 25 LB plate strip) body-weight and stack
	-- machines have no plates to load: no strip, they keep - / + (was: Stack = one plate a card)
	-- (10 Dec, owner: "the same thing with this gui, just with a 3 plates limit") the body-weight stations: the same list,
	-- one plate each (a dip belt / on the chest), up to Machines.PlateCap
	if Machines.PlateCap(machine) then return 1 end
	return nil
end
local function staminaBudget(s)
	local stamina = require(Shared.Config.Stamina)
	local data = ClientData.Get()
	local max = game:GetService("Players").LocalPlayer:GetAttribute("MaxStamina") or stamina.Max
	local first = s.machine.tiers[1].weight
	return math.max(first, math.min(
		stamina.WeightBudget(s.machine, s.work, data.growthSpurts, max / stamina.BestReps),
		stamina.FreshLimit(s.machine, s.work, data.growthSpurts) * stamina.MaxSingle.RampStart
	))
end

local function state()
	local current = ctx and ctx.current()
	if not current then return nil end
	local machine = current.machine
	local progress = ClientData.Get().machines[machine.id]
	local level, owned = ctx.level(machine), ctx.owned()
	local tutorial = UIBus.TutorialRunning()
	local access = PlateTiers.Access(ClientData.Get(), owned) -- (10 Dec: plate steps open by the top bar's total EXP too)
	local work = Machines.UsableTier(machine, progress, level, access)
	local over = Machines.OverTier(machine, progress, level, access, tutorial)
	-- (owner, 6 Dec: "rn i cant add plates") load = the heaviest weight your own plates make (no 130% cap on LOADING: lifting
	-- past `over` is TOO HEAVY instead)
	local load = Machines.LoadTier(machine, progress, level, access, tutorial)
	-- (10 Dec late, BARS) a barbell takes up to your bar's max load (Config/Bars): LOAD BEST and the steps stop there
	local Bars = require(Shared.Config.Bars)
	local barK = if Bars.Applies(machine) then Bars.Owned(ClientData.Get()) else 0
	return { machine = machine, work = work, over = over, load = load, owned = owned, tutorial = tutorial, view = ctx.view(), per = perPlate(machine), barK = barK,
		steps = perPlate(machine) == nil and not machine.dumbbell and #machine.tiers > 1 } -- (19 Dec: cardio speeds / pin stacks pick from STEP rows)
end
-- the plates on offer: { key, lb, bumper = { Fill, Rim }, name, tier (forged k) }
local function platesFor(s)
	local list = {}
	-- (5 Dec, owner: "make the bar show exactly the plates loaded in the rack") a bar: the 100 (black, or the forged
	-- tier's metal on a forged step), 45 / 25 / 10 / 5 (PlateLook.Split loads the bar from these same plates), and the
	-- next forged tier locked (a tap = the Plate Forge)
	if s.per then -- (10 Dec: the body-weight stations' list is the bar's)
		-- (5 Dec, owner: "these plates position in the menu look random") light to heavy, the locked one last
		for i = #STANDARD, 1, -1 do
			local lb = STANDARD[i]
			table.insert(list, { key = "s" .. lb, lb = lb, bumper = Theme.Bumper[BUMPER[lb]], name = lb .. " LB" })
		end
		-- (5 Dec, owner: "decrease from 3 45 lbs to 2, it become 1 120 lb and 1 45 lb") every plate you own, always the same
		-- list: what you load is what stays on the bar
		for k = 1, math.min(s.owned, PlateTiers.Count) do
			local def = PlateTiers.List[k]
			table.insert(list, { key = "f" .. k, lb = def.plate or 100, tier = k, name = def.name,
				bumper = { Fill = Color3.fromHex(PlateLook.V6Color[k] or def.color), Rim = Color3.fromHex(def.band or def.color) } })
		end
		-- Preview upcoming tiers on the barbell rack before the player reaches their unlocks.
		if s.per == 2 then
			for nextK = s.owned + 1, math.min(PlateTiers.Count, s.owned + LOCKED_SHOWN) do
				local def = PlateTiers.List[nextK]
				table.insert(list, { key = "f" .. nextK, lb = def.plate or 100, tier = nextK, name = def.name, price = def.price or 0,
					bumper = { Fill = Color3.fromHex(def.face or def.color), Rim = Color3.fromHex(def.band or def.color) } })
			end
		end
		return list
	end
	for _, lb in ipairs(STANDARD) do
		local b = Theme.Bumper[BUMPER[lb]]
		table.insert(list, { key = "s" .. lb, lb = lb, bumper = b, name = lb .. " LB" })
	end
	local values = s.machine.plateValues
	local launched = values ~= nil and require(Shared.Config.GemMine).Launched(ClientData.Get())
	if launched and s.per == 2 then
		-- the forged tier you're on (if any) and the next one (locked until forged)
		for k = math.max(1, s.owned), math.min(PlateTiers.Count, s.owned + 1) do
			local def = PlateTiers.List[k]
			local lb = values[k]
			if def and lb then
				table.insert(list, { key = "f" .. k, lb = lb, tier = k, name = def.name,
					bumper = { Fill = Color3.fromHex(def.face or def.color), Rim = Color3.fromHex(def.band or def.color) } })
			end
		end
	end
	return list
end
-- (19 Dec, owner: "cant change how fast i go in the machine, cant change weight in cable machines") the 10 Dec lift card
-- hid the old - / + card everywhere and only bars got the plate rack: cardio and pin-stack machines had no picker left.
-- Their column lists the machine's own real steps: the last 6 you can use (light to heavy) and the next 2, locked with
-- the EXP they need. A tap picks the step (the same SelectTier as - / +; the server remembers it per machine).
local STEP_OPEN, STEP_LOCKED = 6, 2
local function stepsFor(s)
	local list, open, locked = {}, {}, {}
	local tiers = s.machine.tiers
	for t = 1, #tiers do
		if Machines.IsReal(s.machine, t) then
			if t <= s.over then table.insert(open, t) elseif #locked < STEP_LOCKED then table.insert(locked, t) end
		end
	end
	local first = math.max(1, #open - STEP_OPEN + 1)
	local function add(t, isLocked)
		local tier = tiers[t]
		local text = if tier.label and string.sub(tier.label, 1, 1) ~= "+" then tier.label else tostring(tier.weight) .. " " .. string.upper(tier.unit or "lb")
		local need = if isLocked then Muscles.FormatSmall(Muscles.Shown(tier.unlockLevel), 3) .. " EXP" else nil
		table.insert(list, { key = "t" .. t, lb = tier.weight, step = t, text = text, locked = isLocked, need = need })
	end
	for i = first, #open do add(open[i], false) end
	for _, t in ipairs(locked) do add(t, true) end
	return list
end
local function totalOf(s, list): number
	local sum = 0
	for _, plate in ipairs(list) do sum += (counts[plate.key] or 0) * plate.lb end
	return s.machine.tiers[1].weight + (s.per or 1) * sum
end
-- the heaviest pickable tier <= weight
local function snap(s, weight: number): number
	local best = 1
	for index = 1, math.max(s.load, if s.tutorial then 1 else #s.machine.tiers) do
		if s.machine.tiers[index].weight <= weight + 1e-6 then best = index else break end
	end
	return Machines.RealTier(s.machine, best) -- (9 Dec, owner: "101,102,103,104 lbs ... remove it completely": real weights only)
end
-- (8 Dec, owner: "i could keep adding plates ... the distance between plates keep decreasing") one side's plates as the
-- bar lays them (+ `extra`, a plate key about to go on) and whether they fit the sleeve (PlateLook.Fits: the same rule as
-- PlateClient and MachineService). A bar only (a stack machine's plates come from the machine).
local function fitsWith(list, order, extra: string?, barTier: number): boolean
	local byKey = {}
	for _, p in ipairs(list) do byKey[p.key] = p end
	local side = {}
	for _, key in ipairs(order) do
		local p = byKey[key]
		if p then table.insert(side, { lb = p.lb, tier = p.tier }) end
	end
	local p = extra and byKey[extra]
	if p then table.insert(side, { lb = p.lb, tier = p.tier }) end
	return PlateLook.Fits(side, barTier)
end
-- the current weight as plates (the biggest first): the counts the rack opens with
local loadTier = nil -- (5 Dec) the weight (tier index) the player's own plates add up to
local lastModel = nil -- the machine the loadout was drawn on
local loadOrder = {} -- Plate keys in load order, used when saving and restoring a loadout.
local function outerPlate(list)
	for i = #loadOrder, 1, -1 do
		for _, plate in ipairs(list) do
			if plate.key == loadOrder[i] then return plate end
		end
	end
	-- Stack machines without a manual load order keep their existing removal behavior.
	local outer
	for _, plate in ipairs(list) do
		if (counts[plate.key] or 0) > 0 and (not outer or plate.lb < outer.lb) then outer = plate end
	end
	return outer
end
-- (6 Dec, owner: "i remove my 180 lb plate and it becomes like multiple 45 lbs plates ... IT IS SUPPOSED TO BE FREELY
-- CUSTOMIZEABLE WEIGHTS") the player's own plates are the truth: kept per machine (reopening the rack keeps them), and
-- while the weight step we asked for is on its way to the server, a Refresh never rebuilds the plates from the total
local saved = {} -- [machine id] = { counts, order, tier }
local pending = nil -- { tier, t }: the step change() asked the server for
local function pendingFor(s): boolean
	if not pending then return false end
	if pending.tier == s.view or os.clock() - pending.t > 3 then pending = nil return false end
	return true
end
local function updateZone(s, hud, tiers)
		if s.machine.pose == "BenchPress" then
			hud.zoneLabel:SetAttribute("TooHeavy", false)
			hud.zoneLabel.Text = ""
			return
		end
		local zoneText, zoneColor
		local maxText = "MAX " .. tostring(tiers[s.work].weight)
		local stamina = require(Shared.Config.Stamina)
		local max = game:GetService("Players").LocalPlayer:GetAttribute("MaxStamina") or stamina.Max
		local actual = ctx.current().model:GetAttribute("LoadoutTotal") or tiers[s.view].weight
		local cost = if s.per == 2 then stamina.SingleLoad(s.machine, s.work, ClientData.Get().growthSpurts, actual, max) else nil
		local tooHeavy = if cost then actual > stamina.FreshLimit(s.machine, s.work, ClientData.Get().growthSpurts) + 1e-6
			or cost > max + 1e-6 else s.view > s.over
		if s.per == 2 then
			local _, best = PlateLook.Best(tiers[1].weight, staminaBudget(s), s.owned, s.barK)
			maxText = tostring(stamina.BestReps) .. "-REP BEST " .. tostring(best) .. " LB"
		end
		if tooHeavy then
			zoneText, zoneColor = "TOO HEAVY · " .. maxText, Colors.Red -- (6 Dec: loaded past what you can lift)
		else
			local zone = Machines.Zone(s.machine, s.view, s.work, actual)
			local word = Gains.Zones.Words[zone]
			if cost and cost > 0 then
				local reps = math.max(1, math.floor((max + 1e-6) / cost))
				word = if reps == 1 then "1 REP WHEN FULL" else tostring(reps) .. " REPS WHEN FULL"
			end
			zoneText, zoneColor = word .. " · " .. maxText, ZONE_COLOR[zone] or Colors.Text
		end
		hud.zoneLabel:SetAttribute("TooHeavy", tooHeavy)
		hud.zoneLabel.Text, hud.zoneLabel.TextColor3 = zoneText, zoneColor
		hud.zoneLabel.TextSize = 11
	end

local sentLoad = nil -- the Loadout last sent to the server
local function publish(s, list)
	-- the bar draws exactly these plates (PlateClient reads Loadout while LoadoutTier = the machine's Tier)
	local current = ctx and ctx.current()
	local model = current and current.model
	if not model then return end
	local byKey = {}
	for _, p in ipairs(list) do byKey[p.key] = p end
	local side = {}
	for _, key in ipairs(loadOrder) do
		local p = byKey[key]
		if p then table.insert(side, (if p.tier then "f" .. p.tier .. ":" else "s:") .. p.lb) end
	end
	lastModel = model
	saved[s.machine.id] = { counts = table.clone(counts), order = table.clone(loadOrder), tier = loadTier }
	local text = table.concat(side, ",")
	model:SetAttribute("Loadout", text)
	game:GetService("Players").LocalPlayer:SetAttribute("PlateRackLoad", text) -- (PlateClient redraws at once, not on its next pass)
	-- (6 Dec) the server copies it for every other player's bar (MachineService "Loadout" -> PlateLoad)
	if text ~= sentLoad then
		sentLoad = text
		local remotes = game:GetService("ReplicatedStorage"):FindFirstChild("Remotes")
		if remotes and remotes:FindFirstChild("MachineAction") then remotes.MachineAction:FireServer("Loadout", text) end
	end
	model:SetAttribute("LoadoutTier", loadTier)
	-- the card shows what is really on the bar (the gains use the weight step below it)
	local total = totalOf(s, list)
	model:SetAttribute("LoadoutTotal", total)
	if not s.tutorial and Machines.HasZones(s.machine) and s.machine.tiers[s.work].weight > 0 then
		updateZone(s, ctx.hud, s.machine.tiers)
	end
	if loadTier == s.view and ctx.hud.weightNumber then ctx.hud.weightNumber.Text = tostring(math.floor(total + 0.5)) end
end
local function fromWeight(s, list)
	counts = {}
	if s.per == 2 then
		-- (owner, 6 Dec: "completely remove that old system") the weight as your own rack plates, biggest first (no
		-- PlateLook.Split any more)
		-- (8 Dec, owner: "337lbs ... it just has no plates") the weight as your own best plates (PlateLook.Best, the same
		-- rule as LOAD BEST and the server)
		loadOrder = {}
		local side = PlateLook.Best(s.machine.tiers[1].weight, s.machine.tiers[s.view].weight, s.owned, s.barK)
		for _, p in ipairs(side) do
			local key = if p.tier then "f" .. p.tier else "s" .. p.lb
			counts[key] = (counts[key] or 0) + 1
			table.insert(loadOrder, key)
		end
		loadTier = s.view
		publish(s, list)
		return
	end
	if s.per == 1 then
		-- (10 Dec) a body-weight station: your heaviest plates first, at most PlateCap of them
		loadOrder = {}
		local left = s.machine.tiers[s.view].weight - s.machine.tiers[1].weight
		local sorted = table.clone(list)
		table.sort(sorted, function(a, b) return a.lb > b.lb end)
		local cap = Machines.PlateCap(s.machine) or 3
		for _, plate in ipairs(sorted) do
			if (not plate.tier or plate.tier <= s.owned) and plate.lb > 0 then
				while #loadOrder < cap and plate.lb <= left + 1e-6 do
					counts[plate.key] = (counts[plate.key] or 0) + 1
					table.insert(loadOrder, plate.key)
					left -= plate.lb
				end
			end
		end
		loadTier = s.view
		publish(s, list)
		return
	end
	local left = (s.machine.tiers[s.view].weight - s.machine.tiers[1].weight) / (s.per or 1)
	local sorted = table.clone(list)
	table.sort(sorted, function(a, b) return a.lb > b.lb end)
	for _, plate in ipairs(sorted) do
		if not plate.tier or plate.tier <= s.owned then
			local n = math.floor(left / plate.lb + 1e-6)
			if n > 0 then counts[plate.key] = n left -= n * plate.lb end
		end
	end
end

------------------------------------------------------------------------ the panel
local change -- (defined below: the panel's REMOVE uses it)
local function build()
	if ui or not ctx then return end
	local rep = ctx.hud.repButton
	-- (5 Dec, owner: "the ui rn look bad ... that menu is just taking up space") no box: a slim row of plate pictures above the
	-- stamina bar, like Gym Monster's / Untitled Gym Game's plate rows; the weight card stays where it was
	-- (owner: "looks messy now") ONE tidy bar: the stamina bar's own panel style, its width, sitting right on top of it
	-- (9 Dec, MOCK C) no box: a clear holder (a button, so a tap on it never lifts)
	local panel = New("TextButton", { Name = "PlateRackPanel", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 1),
		Size = UDim2.fromOffset(PANEL_W, 200), Visible = false, ZIndex = 20, Parent = rep.Parent })
	local scale = New("UIScale", { Name = "Fit", Parent = panel })
	local total = Kit.Text({ Name = "Total", Text = "", Font = "Number", TextSize = 28, Position = UDim2.fromOffset(PAD + 2, 4), Size = UDim2.new(1, -60, 0, 32),
		TextXAlignment = Enum.TextXAlignment.Left, TextTransparency = 1, ZIndex = 21, Parent = panel })
	-- (5 Dec) the total in the plate font (the Kit text stays, hidden, for anything that reads it)
	local _, setTotal = require(Shared.UI.PlateFont).Draw(panel, "0", 28, { name = "TotalArt", unit = true, anchor = Vector2.new(0, 0), position = UDim2.fromOffset(PAD + 2, 6), z = 22 })
	total:GetPropertyChangedSignal("Text"):Connect(function() setTotal((string.gsub(total.Text, "%D", ""))) end)
	local close = Kit.CloseButton({ AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -6, 0, 6), Size = UDim2.fromOffset(32, 32), ZIndex = 21, Parent = panel })
	local zone = Kit.Text({ Name = "Zone", Text = "", Font = "Title", TextSize = 11, Position = UDim2.fromOffset(PAD + 2, 38), Size = UDim2.new(1, -2 * PAD, 0, 14),
		TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 21, Parent = panel })
	zone:SetAttribute("KeepColor", true)
	Kit.Fit(zone, 11, 8)
	local grid = New("ScrollingFrame", { Name = "Grid", BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(4, 6),
		Size = UDim2.new(1, -8, 1, -54), ZIndex = 21, ScrollingDirection = Enum.ScrollingDirection.X, AutomaticCanvasSize = Enum.AutomaticSize.X,
		CanvasSize = UDim2.new(), ScrollBarThickness = 4, ScrollBarImageColor3 = Colors.Gold, ScrollBarImageTransparency = 0.2,
		HorizontalScrollBarInset = Enum.ScrollBarInset.ScrollBar, ElasticBehavior = Enum.ElasticBehavior.Always, Selectable = false, Parent = panel }, {
		New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, GAP), SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center }),
		New("UIPadding", { PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 2) }),
	})
	-- (9 Dec, MOCK C) a vertical list of rows under REMOVE (place() sizes it)
	grid.ScrollingDirection = Enum.ScrollingDirection.Y
	grid.AutomaticCanvasSize = Enum.AutomaticSize.Y
	grid.VerticalScrollBarInset = Enum.ScrollBarInset.None
	grid.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable
	do
		local layout = grid:FindFirstChildOfClass("UIListLayout")
		layout.FillDirection = Enum.FillDirection.Vertical
		layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
		layout.VerticalAlignment = Enum.VerticalAlignment.Top
		layout.Padding = UDim.new(0, ROW_GAP)
		local pad = grid:FindFirstChildOfClass("UIPadding")
		pad.PaddingLeft, pad.PaddingRight = UDim.new(0, GLOW_PAD), UDim.new(0, GLOW_PAD)
		pad.PaddingTop, pad.PaddingBottom = UDim.new(0, GLOW_PAD - 2), UDim.new(0, GLOW_PAD - 2)
	end
	local half = (W - 2 * PAD - 6) / 2
	local best = Kit.Button("Green", "Load best", { Name = "LoadBest", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, PAD, 1, -PAD), ZIndex = 21, Parent = panel },
		{ width = half, height = 30, textSize = 12 })
	-- (5 Dec, owner: "the remove plate button is just a - and it should say something so that a kid knows what it does")
	local clear = Kit.Button("Red", "REMOVE", { Name = "Clear", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, GLOW_PAD - 2), ZIndex = 21, Parent = panel },
		{ width = REMOVE_W, height = 40, icon = "minus", textSize = 16 })
	-- (the strip shows only the plates and REMOVE: the weight card above REP keeps the weight, the zone and LOAD BEST)
	total.Visible, zone.Visible, close.Visible, best.Visible = false, false, false, false
	for _, child in ipairs(panel:GetChildren()) do if child.Name == "TotalArt" then child.Visible = false end end
	ui = { panel = panel, scale = scale, total = total, zone = zone, grid = grid, cards = {}, best = best, clear = clear }
	-- (10 Dec, Power Lifters' list) the rows' dark container, and REMOVE as a short plain red button outside it
	grid.BackgroundColor3, grid.BackgroundTransparency = PL.box, 0.15
	grid.ScrollBarThickness, grid.ScrollBarImageColor3, grid.ScrollBarImageTransparency = 3, Color3.fromHex("#9A9A9A"), 0.25
	New("UICorner", { CornerRadius = UDim.new(0, 10), Parent = grid })
	New("UIStroke", { Color = Color3.fromHex("#050505"), Thickness = 1.5, Transparency = 0.2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = grid })
	do
		local pad = grid:FindFirstChildOfClass("UIPadding")
		pad.PaddingLeft, pad.PaddingRight = UDim.new(0, PL.PAD), UDim.new(0, PL.PAD)
		pad.PaddingTop, pad.PaddingBottom = UDim.new(0, PL.PAD), UDim.new(0, PL.PAD)
		grid:FindFirstChildOfClass("UIListLayout").Padding = UDim.new(0, PL.GAP)
	end
	clear.Visible = false
	local remove = New("TextButton", { Name = "RemoveWeight", Text = "", AutoButtonColor = false, BackgroundColor3 = PL.red, BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 0), Size = UDim2.fromOffset(120, 32), ZIndex = 21, Parent = panel }, {
		New("UICorner", { CornerRadius = UDim.new(0, 6) }),
		New("UIStroke", { Color = PL.red:Lerp(Color3.new(0, 0, 0), 0.4), Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
	})
	local removeText = New("TextLabel", { Name = "Text", BackgroundTransparency = 1, FontFace = PL.font, Text = "Remove Weight", TextColor3 = Color3.new(1, 1, 1),
		TextScaled = true, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, -8, 1, -6), ZIndex = 22, Parent = remove }, {
		New("UIStroke", { Color = Color3.fromHex("#3A0E0E"), Thickness = 1.2, Transparency = 0.15 }),
		New("UITextSizeConstraint", { MaxTextSize = 15, MinTextSize = 9 }),
	})
	removeText:SetAttribute("KeepColor", true)
	ui.remove = remove
	do -- (10 Dec) LOAD BEST in the plate list (it left the card): the same plain button, green
		local green = Color3.fromHex("#2ECC55")
		local best2 = New("TextButton", { Name = "LoadBestRow", Text = "", AutoButtonColor = false, BackgroundColor3 = green, BorderSizePixel = 0, Visible = false,
			Size = UDim2.fromOffset(70, 32), ZIndex = 21, Parent = panel }, {
			New("UICorner", { CornerRadius = UDim.new(0, 6) }),
			New("UIStroke", { Color = green:Lerp(Color3.new(0, 0, 0), 0.45), Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
		})
		local t = New("TextLabel", { Name = "Text", BackgroundTransparency = 1, FontFace = PL.font, Text = "Load Best", TextColor3 = Color3.new(1, 1, 1),
			TextScaled = true, TextWrapped = false, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, -8, 1, -6), ZIndex = 22, Parent = best2 }, {
			New("UIStroke", { Color = Color3.fromHex("#0E3A18"), Thickness = 1.2, Transparency = 0.15 }),
			New("UITextSizeConstraint", { MaxTextSize = 15, MinTextSize = 9 }),
		})
		t:SetAttribute("KeepColor", true)
		-- (10 Dec, founder-approved mock) the kit's star in front of the word (placed with the word in place())
		local okStar, star = pcall(function()
			return Pieces.Icon("star", Color3.new(1, 1, 1), { Name = "Star", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.3, 0.5),
				Size = UDim2.fromOffset(14, 14), ZIndex = 23, Parent = best2 })
		end)
		if okStar and star then star:SetAttribute("KeepColor", true) end
		local pop = New("UIScale", { Parent = best2 })
		best2.MouseButton1Down:Connect(function() pop.Scale = 0.94 end)
		best2.MouseButton1Up:Connect(function() Theme.Tween(pop, { Scale = 1 }, 0.12) end)
		best2.MouseLeave:Connect(function() pop.Scale = 1 end)
		best2.Activated:Connect(function()
			Audio.PlayUI("Click")
			ctx.loadBest()
			shownKey = nil
			task.defer(PlateRack.Refresh)
		end)
		ui.loadBest = best2
		local maxB = ctx.hud.maxButton
		if maxB then
			maxB:GetAttributeChangedSignal("Want"):Connect(function() task.defer(PlateRack.Refresh) end)
			maxB:GetAttributeChangedSignal("AtBest"):Connect(function() task.defer(PlateRack.Refresh) end)
		end
	end
	do
		local pop = New("UIScale", { Parent = remove })
		remove.MouseButton1Down:Connect(function() pop.Scale = 0.94 end)
		remove.MouseButton1Up:Connect(function() Theme.Tween(pop, { Scale = 1 }, 0.12) end)
		remove.MouseLeave:Connect(function() pop.Scale = 1 end)
	end
	close.Activated:Connect(function() PlateRack.Close() end)
	best.Activated:Connect(function()
		Audio.PlayUI("Click")
		ctx.loadBest()
		shownKey = nil
		task.defer(PlateRack.Refresh)
	end)
	local function removeOuter()
		local s = state()
		if not s then return end
		-- The renderer stacks plates heaviest first, so the lightest loaded plate is outside.
		local outer = outerPlate(platesFor(s))
		if not outer then Audio.PlayUI("Denied") return end
		Audio.PlayUI("Click")
		change(outer, -1)
	end
	clear.Activated:Connect(removeOuter)
	ui.remove.Activated:Connect(removeOuter)
end

local function deny(text: string)
	Audio.PlayUI("Denied")
	if not ui then return end
	ui.zone.Text = text
	ui.zone.TextColor3 = Colors.Red
	task.delay(1.6, function() if open then PlateRack.Refresh() end end)
end

function change(plate, delta: number)
	local s = state()
	if not s or not s.per then return end
	if plate.tier and plate.tier > s.owned then
		deny("LOCKED · BUY " .. string.upper(plate.name) .. " AT THE PLATE SHOP") -- (6 Dec, live test: the toast alone never showed on the rack)
		require(Shared.UI.Notify).Toast(plate.name .. " PLATE", "Buy it at the PLATE SHOP (Coach Dex's desk)", "lock", plate.bumper and plate.bumper.Fill or Colors.Gold, "plateLocked")
		return
	end
	local before = counts[plate.key] or 0
	if before + delta < 0 then return end
	counts[plate.key] = before + delta
	local list = platesFor(s)
	-- (5 Dec) the plates on the bar ARE the weight (snapped down to the nearest weight step)
	local target = totalOf(s, list)
	-- (owner, 6 Dec: "let them add more plates if its too heavy") plates go on until the sleeve is full (Machines.LoadTier,
	-- MaxPlatesPerSide); lifting more than you can says TOO HEAVY + the struggle (MachineClient)
	-- (7 Dec, owner: "BAR IS FULL when it only has 2 or 1 plate") the bar is full only when the sleeve is: the real plate
	-- thicknesses (PlateLook.Thickness, the thick forged plates included) against Machines.SleeveRoom, one side
	if delta > 0 then
		-- (8 Dec) the real sleeve (PlateLook.Fits, the bar's own layout): a full side refuses, it never squeezes
		if s.per == 2 and not fitsWith(list, loadOrder, plate.key, s.barK) then
			counts[plate.key] = before
			deny("BAR FULL")
			require(Shared.UI.Notify).Toast("BAR FULL", if s.barK < require(Shared.Config.Bars).Count then "Remove a plate or upgrade your bar at Coach Dex" else "Tap Remove Weight to take a plate off", "lock", Colors.Gold, "plateLocked")
			return
		end
		-- (10 Dec) a body-weight station holds 3 plates
		local cap = s.per == 1 and Machines.PlateCap(s.machine)
		if cap and #loadOrder >= cap then
			counts[plate.key] = before
			deny(cap .. " PLATES MAX")
			require(Shared.UI.Notify).Toast(cap .. " PLATES MAX", "Tap Remove Weight to take a plate off", "lock", Colors.Gold, "plateLocked")
			return
		end
		-- the tutorial keeps its weight (it teaches one lift)
		if s.tutorial and target > s.machine.tiers[s.load].weight + 1e-6 then
			counts[plate.key] = before
			deny("FINISH THE TUTORIAL FIRST")
			-- (8 Dec: the zone line is hidden on the strip, so the tap did nothing a kid could see)
			require(Shared.UI.Notify).Toast("TOO HEAVY FOR NOW", "Keep lifting to lift heavier plates!", "lock", Colors.Gold, "plateLocked")
			return
		end
	end
	local index = snap(s, target)
	if s.per then -- (10 Dec: body-weight stations keep their plate order too)
		if delta > 0 then
			table.insert(loadOrder, plate.key)
		else
			for i = #loadOrder, 1, -1 do if loadOrder[i] == plate.key then table.remove(loadOrder, i) break end end
		end
		loadTier = index
		publish(s, list)
		Audio.PlayUI("TabTick", { volume = 0.6 })
	end
	if index ~= s.view then
		pending = { tier = index, t = os.clock() }
		ctx.select(index)
	else
		Audio.PlayUI("TabTick", { volume = 0.6 })
		PlateRack.Refresh()
	end
end

local PlateArt = require(Shared.UI.PlateArt)
local PlateFont = require(Shared.UI.PlateFont)
-- (5 Dec, from the Untitled Gym Game study: "tap a plate to put it on, Remove takes the last one off") a card is the plate's
-- picture (Shared/UI/PlateArt: the forged plates show their grip handles), its weight under it and a "x2" badge with
-- the pairs on the bar; a tap puts one more on. REMOVE (the panel's red button) takes the outer plate off.
-- (5 Dec, owner: "make it so that u dont teleport to the plate shop when u click on that locked plate") a locked plate
-- says where to get it instead
-- (7 Dec) what a locked plate needs: "<EXP> EXP" (orange) until your total EXP reaches its gate (PlateTiers.NeedExp, the
-- PLATE SHOP's own rule), then its price "<coins> COINS" (gold)
needOf = function(plate): (string, Color3)
	local data = ClientData.Get() or {}
	-- (9 Dec, Fix A) the shop's own rule (PlateTiers.CanBuy)
	if plate.tier and plate.tier > 0 and not PlateTiers.CanBuy(data, plate.tier) then return Muscles.FormatSmall(PlateTiers.BuyNeedExp(plate.tier), 3) .. " EXP", Colors.Orange end
	local price = plate.price or 0
	if price <= 0 then return "FREE", Colors.Green end
	return Muscles.FormatExpShort(price, 3) .. " COINS", Colors.Gold
end
local function lockedTap(plate)
	Audio.PlayUI("Denied")
	local text = needOf(plate)
	require(Shared.UI.Notify).Toast(plate.name .. " PLATE", "Needs " .. text .. " · buy it at the PLATE SHOP (Coach Dex's desk)", "lock", plate.bumper and plate.bumper.Fill or Colors.Gold, "plateLocked")
end
local function makeRow(plate, order: number)
	-- (10 Dec, Power Lifters' list) a flat row in the plate's clean saturated colour: small corners, a thin darker edge of
	-- its own colour, the weight centred in upright bold white with a thin dark stroke (5 LB: dark text on light grey); no
	-- plate art, no gloss. Locked: a dark row, a small lock, muted gold. Selected: a white 2 px outline + a soft glow.
	local fill = PL.fill[plate.lb] or (plate.bumper and plate.bumper.Fill) or PL.dark
	if plate.step then fill = PL.dark end
	do local _, _, v = fill:ToHSV() if v < 0.32 then fill = PL.dark end end -- (100 LB: our real plate is black)
	local light = plate.lb == 5 and PL.fill[5] == fill
	-- (founder: PL's rows have depth without gloss) the button itself is the darker 2 px bottom edge; its Face carries the
	-- colour with a faint top-to-bottom shade (top ~8% lighter, bottom ~10% darker), no shine band
	local card = New("TextButton", { Name = plate.key, LayoutOrder = order, Text = "", AutoButtonColor = false, BackgroundTransparency = 1, BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, ROW_H), ZIndex = 22, Parent = ui.grid })
	local base = New("Frame", { Name = "Base", BackgroundColor3 = fill:Lerp(Color3.new(0, 0, 0), 0.38), BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 22, Parent = card },
		{ New("UICorner", { CornerRadius = UDim.new(0, 6) }) })
	local face = New("Frame", { Name = "Face", BackgroundColor3 = fill:Lerp(Color3.new(1, 1, 1), 0.08), BorderSizePixel = 0, Size = UDim2.new(1, 0, 1, -2), ZIndex = 23, Parent = card }, {
		New("UICorner", { CornerRadius = UDim.new(0, 6) }),
		New("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(0.83, 0.83, 0.83)) }),
	})
	local edge = New("UIStroke", { Name = "Edge", Color = fill:Lerp(Color3.new(0, 0, 0), 0.35), Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = base })
	-- the selected row's soft glow: three faint white rings fading outwards (the kit glow read as a thick grey ring here)
	local soft = New("Folder", { Name = "SoftGlow", Parent = card })
	for i, tr in ipairs({ 0.72, 0.84, 0.93 }) do
		New("Frame", { Name = "G" .. i, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, 2 + 3 * i, 1, 2 + 3 * i), Visible = false, ZIndex = 21, Parent = soft }, {
			New("UICorner", { CornerRadius = UDim.new(0, 7 + i) }),
			New("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2, Transparency = tr }),
		})
	end
	local name = New("TextLabel", { Name = "Weight", BackgroundTransparency = 1, FontFace = PL.font, Text = tostring(plate.lb) .. " LB", TextSize = 20,
		TextColor3 = if light then PL.ink else Color3.new(1, 1, 1), Size = UDim2.fromScale(1, 1), ZIndex = 25, Parent = card })
	local nameStroke = New("UIStroke", { Name = "TextStroke", Color = Color3.fromHex("#141414"), Thickness = 1.4, Transparency = if light then 1 else 0.1, Parent = name })
	name:SetAttribute("KeepColor", true)
	local count = New("TextLabel", { Name = "Count", BackgroundTransparency = 1, FontFace = PL.font, Text = "", TextSize = 14,
		TextColor3 = if light then PL.ink else Color3.new(1, 1, 1), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -5, 0.5, 0),
		Size = UDim2.new(0, 24, 1, 0), TextXAlignment = Enum.TextXAlignment.Right, Visible = false, ZIndex = 26, Parent = card },
		{ New("UIStroke", { Color = Color3.fromHex("#141414"), Thickness = 1.2, Transparency = if light then 1 else 0.1 }) })
	count:SetAttribute("KeepColor", true)
	-- (10 Dec, owner: "add some details ... make sure it doesnt look ai generated"; founder-approved mock) a small real plate
	-- picture at the row's left (our own render, PlateArt), with a clear edge so it never melts into a same-colour row: a
	-- darker copy of the same picture just behind it (the plate's rim) and a tight dark shadow under it. No rings.
	local artImage = if plate.step then "" else PlateArt.ImageFor(plate)
	local artShadow = New("ImageLabel", { Name = "ArtShadow", BackgroundTransparency = 1, Image = artImage, ImageColor3 = Color3.new(0, 0, 0), ImageTransparency = 0.45,
		ScaleType = Enum.ScaleType.Fit, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 7, 0.5, 1), Size = UDim2.fromOffset(30, 30), ZIndex = 24, Parent = card })
	local artRim = New("ImageLabel", { Name = "ArtRim", BackgroundTransparency = 1, Image = artImage, ImageColor3 = fill:Lerp(Color3.new(0, 0, 0), 0.62),
		ScaleType = Enum.ScaleType.Fit, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 22, 0.5, -1), Size = UDim2.fromOffset(32, 32), ZIndex = 24, Parent = card })
	local art = New("ImageLabel", { Name = "Art", BackgroundTransparency = 1, Image = artImage, ScaleType = Enum.ScaleType.Fit,
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 22, 0.5, -1), Size = UDim2.fromOffset(28, 28), ZIndex = 25, Parent = card })
	-- (10 Dec, owner: "it should also have a highlight on the equipped plates too ... different highlight color for latest
	-- plate and equipped plates") every plate on the bar: a gold 2 px outline + a soft gold glow; the last one added keeps
	-- the white outline + white glow (it wins when a row is both)
	local function tint(selected: boolean, dim: boolean, equipped: boolean?)
		local on = (selected or equipped == true) and not dim
		local ring = if selected then Color3.new(1, 1, 1) else Color3.fromHex("#FFC83A")
		local base = if dim then PL.locked else fill
		face.BackgroundColor3 = base:Lerp(Color3.new(1, 1, 1), 0.08)
		card:FindFirstChild("Base").BackgroundColor3 = base:Lerp(Color3.new(0, 0, 0), 0.38)
		edge.Color = if on then ring elseif dim then Color3.fromHex("#3C3C3C") else fill:Lerp(Color3.new(0, 0, 0), 0.35)
		edge.Thickness = if on then 2 else 1.5
		for _, g in ipairs(soft:GetChildren()) do
			g.Visible = on
			local st = g:FindFirstChildOfClass("UIStroke")
			if st then st.Color = ring end
		end
		name.TextColor3 = if dim then PL.gold elseif light then PL.ink else Color3.new(1, 1, 1)
		nameStroke.Transparency = if light and not dim then 1 else 0.1
		-- (a locked row shows the kit lock in the picture's place)
		local pic = not dim and not plate.step
		art.Visible, artRim.Visible, artShadow.Visible = pic, pic, pic
	end
	local pop = New("UIScale", { Name = "Pop", Parent = card })
	-- (10 Dec, owner) a pick nudges the row: 1 -> 1.06 -> 1 and a 3 px slide left and back, ~0.1 s; a new pick restarts it
	local nudge = { tween = nil, homes = nil, x = Instance.new("NumberValue") }
	nudge.x.Changed:Connect(function(x)
		if not nudge.homes then return end
		for child, home in pairs(nudge.homes) do if child.Parent then child.Position = home + UDim2.fromOffset(x, 0) end end
	end)
	local function doNudge()
		if Theme.ReducedMotion and Theme.ReducedMotion() then return end
		if not nudge.homes or nudge.x.Value == 0 then -- (10 Dec: re-read at rest: relabel moves the picture / words with the row size)
			nudge.homes = {}
			for _, child in ipairs(card:GetChildren()) do
				if child:IsA("GuiObject") then nudge.homes[child] = child.Position end
			end
			for _, g in ipairs(soft:GetChildren()) do if g:IsA("GuiObject") then nudge.homes[g] = g.Position end end
		end
		local TS = game:GetService("TweenService")
		if nudge.tween then nudge.tween:Cancel() end
		pop.Scale = 1
		nudge.x.Value = 0
		local out = TS:Create(nudge.x, TweenInfo.new(0.04, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Value = -3 })
		local grow = TS:Create(pop, TweenInfo.new(0.04, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1.06 })
		nudge.tween = out
		out.Completed:Connect(function(state)
			if state ~= Enum.PlaybackState.Completed or nudge.tween ~= out then return end
			nudge.tween = TS:Create(nudge.x, TweenInfo.new(0.06, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Value = 0 })
			nudge.tween:Play()
			TS:Create(pop, TweenInfo.new(0.06, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1 }):Play()
		end)
		out:Play()
		grow:Play()
	end
	card.Activated:Connect(function()
		if plate.step then
			if plate.locked then Audio.PlayUI("Denied") return end
			doNudge()
			Audio.PlayUI("TabTick", { volume = 0.6 })
			ctx.select(plate.step)
			task.defer(PlateRack.Refresh)
			return
		end
		if plate.tier and plate.tier > PlateTiers.Owned(ClientData.Get()) then
			return
		end
		doNudge()
		change(plate, 1)
	end)
	local lock, lockIcon = nil, nil
	if plate.tier or plate.step then
		lock = New("TextButton", { Name = "Locked", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 30,
			Visible = false, Parent = card })
		lockIcon = Pieces.Icon("lock", PL.gold, { Name = "Lock", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 8, 0.5, 0),
			Size = UDim2.fromOffset(14, 14), ZIndex = 31, Visible = false, Parent = card })
		lockIcon:SetAttribute("KeepColor", true)
		lock.Activated:Connect(function() if plate.step then Audio.PlayUI("Denied") else lockedTap(plate) end end)
	end
	local entry = { card = card, count = count, badge = count, lock = lock, lockIcon = lockIcon, plate = plate, tint = tint, name = name, light = light }
	-- a locked row: "100 LB" and, on a small line under it, what it needs ("5.29K EXP"), both muted gold
	function entry.relabel()
		local h = math.max(card.Size.Y.Offset, 20)
		if lockIcon then local k = math.floor(h * 0.3) lockIcon.Size = UDim2.fromOffset(k, k) end
		-- (10 Dec) the picture (82% of the row), the weight centred in the room between it and the count's fixed slot at the
		-- right edge ("x2", a bit smaller than the weight, never against "LB")
		local phone = require(script.Parent.Parent.MachineHud).LayoutMode() == "phone"
		local p = math.floor(h * (if phone then 0.58 else 0.74))
		local cx = math.floor(h * 0.14) + p / 2
		art.Size = UDim2.fromOffset(p, p)
		art.Position = UDim2.new(0, cx, 0.5, -1)
		artRim.Size = UDim2.fromOffset(p + 4, p + 4)
		artRim.Position = UDim2.new(0, cx, 0.5, -1)
		artShadow.AnchorPoint = Vector2.new(0.5, 0.5)
		artShadow.Size = UDim2.fromOffset(p + 2, p + 2)
		artShadow.Position = UDim2.new(0, cx, 0.5, 2)
		local leftRoom = if entry.needText then math.floor(h * 0.3) + 14 else math.floor(h * 0.14) + p + 6
		local slot = if entry.needText then 0 else math.floor(h * (if phone then 0.43 else 0.62))
		count.Size = UDim2.new(0, slot, 1, 0)
		count.Position = UDim2.new(1, -8, 0.5, 0)
		count.TextSize = math.floor(h * 0.30)
		name.Position = UDim2.fromOffset(leftRoom, 0)
		name.Size = UDim2.new(1, -(leftRoom + slot + 8), 1, 0)
		name.TextWrapped = entry.needText ~= nil
		if entry.needText then
			name.TextSize = math.floor(h * 0.34)
			name.RichText = true
			name.LineHeight = 0.95
			name.Text = (plate.text or (tostring(plate.lb) .. ' LB')) .. '<br/><font size="' .. math.max(10, math.floor(h * 0.25)) .. '">' .. entry.needText .. "</font>"
		else
			name.TextSize = math.floor(h * (if phone then 0.34 else 0.42))
			name.RichText = false
			name.LineHeight = 1
			name.Text = plate.text or (tostring(plate.lb) .. " LB")
		end
	end
	ui.cards[plate.key] = entry
end
local function makeCard(plate, order: number) -- (the old strip chip, unused since MOCK C)
	local card = New("TextButton", { Name = plate.key, Text = "", AutoButtonColor = false, BackgroundTransparency = 1, LayoutOrder = order,
		Size = UDim2.fromOffset(CARD_W, CARD_H), ZIndex = 22, Parent = ui.grid })
	Theme.BindPress(card)
	local pic = New("Frame", { Name = "Plate", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 0),
		Size = UDim2.fromOffset(CARD_W - 4, CARD_H - 4), ZIndex = 23, Parent = card })
	local paint = PlateArt.Draw(pic, CARD_W - 6, 23)
	paint({ lb = plate.lb, tier = plate.tier })
	-- (5 Dec) the weight in the plate font (Shared/UI/PlateFont)
	local name = PlateFont.Draw(card, tostring(plate.lb), 12, { name = "Lb", unit = true, anchor = Vector2.new(0.5, 1), position = UDim2.new(0.5, 0, 1, 0), z = 24 })
	name.Visible = false -- (the plate shows its own number)
	-- (5 Dec, owner: the badge "looks placeholdery") the kit's tag, like the weight card's CHEST tag: gold word on a dark gold tint
	local badge = Kit.Tag("x0", Colors.Gold, { Name = "Count", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(0, 18),
		Visible = false, ZIndex = 26, Parent = card })
	for _, d in ipairs(badge:GetDescendants()) do if d:IsA("GuiObject") then d.ZIndex = 27 end end
	local count = badge:FindFirstChild("Text")
	count:SetAttribute("KeepColor", true)
	local pop = New("UIScale", { Name = "Pop", Parent = pic })
	card.Activated:Connect(function()
		pop.Scale = 1.14
		Theme.Tween(pop, { Scale = 1 }, 0.16)
		change(plate, 1)
	end)
	-- a forged plate you don't own: dark, a padlock in its colour; the whole card opens the Plate Shop
	local lock = nil
	if plate.tier then
		-- (6 Dec, owner: "the locked look again, ugly") like UTG: the real plate stays, dimmed, with our big drawn lock on it
		lock = New("TextButton", { Name = "Locked", Text = "", AutoButtonColor = false, BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1), ZIndex = 30, Visible = false, Parent = card })
		Pieces.Icon("lock", Color3.new(1, 1, 1), { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.55), Size = UDim2.fromOffset(24, 24), ZIndex = 31, Parent = lock })
			:SetAttribute("KeepColor", true)
		local label = Kit.Text({ Name = "Name", Text = plate.name, Font = "Title", TextSize = 9, TextColor3 = plate.bumper.Fill, AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -6), Size = UDim2.new(1, -4, 0, 12), ZIndex = 31, Parent = lock })
		label:SetAttribute("KeepColor", true)
		label.Visible = false -- (the plate picture under the lock already says "140 LB")
		-- (7 Dec) what it needs, on the kit tag at the top: the EXP gate, or the coin price once the EXP is there
		local need = Kit.Tag("", Colors.Orange, { Name = "Need", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 2),
			Size = UDim2.fromOffset(0, 18), ZIndex = 32, Parent = lock })
		for _, d in ipairs(need:GetDescendants()) do if d:IsA("GuiObject") then d.ZIndex = 33 end end
		local needText = need:FindFirstChild("Text")
		if needText then needText:SetAttribute("KeepColor", true) end
		-- (9 Dec, v3 strip: the chips are small, "12.4M EXP" spilled over the next plate) the tag shrinks to the chip's width
		local needFit = New("UIScale", { Name = "Fit", Parent = need })
		-- (9 Dec: "Maximum event re-entrancy depth" when the device switched mid-Play: the new scale changed the tag's size,
		-- which ran this again) one run at a time, and only a real change is written
		local refitting = false
		local function refit()
			if refitting then return end
			local cw = card.AbsoluteSize.X
			if cw <= 0 then return end
			refitting = true
			local w = need.AbsoluteSize.X / math.max(needFit.Scale, 0.01)
			local want = math.min(1, cw * 0.96 / math.max(w, 1))
			if math.abs(want - needFit.Scale) > 0.01 then needFit.Scale = want end
			task.defer(function() refitting = false end)
		end
		-- (10 Dec, live errors ~539/day: refit re-entrancy) in the layout step, once per frame
		local LayoutStep = require(script.Parent.Parent.Layout)
		need:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() LayoutStep.Dirty(refit) end)
		card:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() LayoutStep.Dirty(refit) end)
		lock.Activated:Connect(function() lockedTap(plate) end)
	end
	ui.cards[plate.key] = { card = card, count = count, badge = badge, lock = lock, plate = plate }
end

-- the panel's place: a fixed column on the left edge (owner, 5 Dec: "it has to be in the side, like gym star / gym league")
-- (6 Dec, owner: "plate menu now looks so small, make it bigger") the plates stay BIG (scale 1, never squeezed to fit);
-- instead the column runs from under the top-left card (the SPURT strip) down to just above STOP / the boost row, and the
-- plates inside scroll (like UTG's column)
-- (6 Dec, owner: "when i move my camera around, the plate menu keep moving / resizing" + it ran up under the GROWTH
-- SPURT card) it used to measure from the REP button (whose UIScale grows on hover and pops on a tap) and from the HUD
-- group (which slides in), so every hover / slide moved and resized it. Now it only reads still things: the UIScale
-- chain, the root (never moves), the buttons' set Position/Size, and the spurt card's resting bottom.
local function unitsOf(group: GuiObject): number
	local u = 1
	local p: Instance? = group
	while p and not p:IsA("LayerCollector") do
		local sc = p:FindFirstChildOfClass("UIScale")
		if sc then u *= sc.Scale end
		p = p.Parent
	end
	return u
end
local function topCardBottom(root: GuiObject, units: number): number
	local pg = game:GetService("Players").LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local gui = pg and pg:FindFirstChild("RightColumn")
	local strip = gui and gui.Enabled and gui:FindFirstChild("Strip", true)
	local top = math.max(0, (game:GetService("GuiService").TopbarInset.Max.Y - root.AbsolutePosition.Y) / units) + 8
	-- (22 Dec, GUI redo) STOP stands in the top-right corner now
	local stop = ctx and ctx.hud.exitButton
	if stop and stop.Visible then top = math.max(top, (stop.AbsolutePosition.Y + stop.AbsoluteSize.Y - root.AbsolutePosition.Y) / units + 8) end
	local tiles = pg and pg:FindFirstChild("TopTiles")
	local row = tiles and tiles.Enabled and tiles:FindFirstChild("Row")
	if row and row.Visible then
		top = math.max(top, (row.AbsolutePosition.Y + row.AbsoluteSize.Y - root.AbsolutePosition.Y) / units + 8)
	end
	if strip and strip:IsA("GuiObject") and strip.Visible and strip.Parent.Visible and strip.AbsoluteSize.Y > 0
		and not require(script.Parent.Parent.RightColumn).IsCollapsed() then
		top = math.max(top, (strip.AbsolutePosition.Y + strip.AbsoluteSize.Y - root.AbsolutePosition.Y) / units + 8)
	end
	return top
end
local lastKey = nil
local function place()
	local rep = ctx.hud.repButton
	local group = rep.Parent :: GuiObject
	local root = (group.Parent :: any) :: GuiObject
	local units = unitsOf(group)
	if units <= 0 or root.AbsoluteSize.Y <= 0 then return end
	local MachineHud = require(script.Parent.Parent.MachineHud)
	local phone = MachineHud.LayoutMode and MachineHud.LayoutMode() == "phone"
	local groupH = root.AbsoluteSize.Y / units
	local top = topCardBottom(root, units)

	-- (7 Dec, owner drawing: "the plate menu can be extended and stop button can be moved to the side") on PC too the column
	-- runs down to just above the BOOSTS row (like the phone), and STOP moves beside it (leftInset below), its bottom on the
	-- boost row's reserve = beside the column's lower part. Still things only: the boost row's set height and resting top.
	local bottom
	do
		local boosts = game:GetService("Players").LocalPlayer:GetAttribute("BoostRowHeight")
		bottom = groupH - ((if type(boosts) == "number" and boosts > 0 then boosts else 44) + 14)
		-- (6 Dec, phone test: REMOVE sat on the PASS / x2.5 / BOOST row) stop above that row's real top (it never animates)
		local pg = game:GetService("Players").LocalPlayer:FindFirstChildOfClass("PlayerGui")
		local ab = pg and pg:FindFirstChild("ActiveBoosts")
		local row = ab and ab.Enabled and ab:FindFirstChild("Row", true)
		if row and row:IsA("GuiObject") and row.Visible and row.AbsoluteSize.Y > 0 then
			bottom = math.min(bottom, (row.AbsolutePosition.Y - root.AbsolutePosition.Y) / units - 10)
		end
	end
	-- (9 Dec, founder v2-A: "rack always open at today's size, docked just left of the right stack") its bottom sits
	-- above the REP / STOP row (REP's set Position = its spot, a still thing)
	local repRight, repBottom = -rep.Position.X.Offset, -rep.Position.Y.Offset
	bottom = groupH - (repBottom + MachineHud.RepSize.Y + MachineHud.Gap)
	-- (10 Dec, Power Lifters' list, no REP button) the column: "Remove Weight", a gap, the dark container; its right edge
	-- and bottom are REP's unseen spot (phone: right above Roblox's jump button; PC: the corner). Rows ~20% taller than
	-- MOCK C (never under 40 real px on a phone), 9 px gaps, 11 px padding; owned rows shrink to fit before they scroll.
	do
		local realUnits = units
		do
			local tp = if game:GetService("RunService"):IsStudio() then workspace:GetAttribute("TestPhoneSize") else nil
			if typeof(tp) == "Vector2" and tp.X > 100 and Kit.ScaleFor then realUnits = Kit.ScaleFor(tp) end
		end
		local function real(px: number): number return px / math.max(realUnits, 0.1) end
		local minRow = math.ceil(real(if phone then 36 else 40)) -- (10 Dec, founder: 4-5 whole rows on a phone, never under 36 px)
		local PADV, GAPV = (if phone then 8 else PL.PAD), (if phone then 7 else PL.GAP)
		local wantRow = math.max(math.floor(ROW_H * 1.2), minRow)
		local rowW = if phone then math.min(MachineHud.RepSize.X, math.floor(real(108))) else MachineHud.RepSize.X
		local edge = math.max(MachineHud.Corner, math.ceil(12 / units))
		local right = edge
		local bottomY = edge
		local listTop = top
		local rows = ui.count or 1
		local owned = 0
		local okState, st = pcall(state)
		local ownedTiers = if okState and type(st) == "table" then st.owned else 0
		for _, entry in pairs(ui.cards) do
			if not (entry.lock and entry.plate.tier and entry.plate.tier > (ownedTiers or 0)) then owned += 1 end
		end
		owned = math.max(owned, 1)
		local avail = groupH - bottomY - listTop
		local function rowsRoom(rowH: number): number -- the container's inside height for the rows
			return avail - (math.floor(rowH * 0.8) + PL.REMOVE_GAP) - PADV - GAPV
		end
		local want = math.min(owned, MAX_ROWS)
		local rowH = wantRow
		while rowH > minRow and rowsRoom(rowH) < want * rowH + (want - 1) * GAPV do rowH -= 1 end
		-- The rack uses the full height between the top cards and the safe bottom edge.
		-- Rows keep their tap targets and scroll when the plate list exceeds the viewport.
		local removeH = math.floor(rowH * 0.8)
		local listH = math.max(removeH + PL.REMOVE_GAP + minRow, avail)
		local w = rowW + 2 * PADV
		ctx.hud.plateReadoutInset = w + MachineHud.Gap + (if phone then 0 else math.max(0, right - MachineHud.Corner))
		if ctx.hud.placeReadout then ctx.hud.placeReadout() end
		local maxB = ctx.hud.maxButton
		local wantBest = maxB ~= nil and maxB:GetAttribute("Want") == true and maxB:GetAttribute("AtBest") ~= true
		local key = string.format("PL|%d|%d|%d|%d|%d|%d|%s|%d|%s", rowH, math.floor(groupH + 0.5), right, bottomY, rows, math.floor(listH), tostring(phone), owned, tostring(wantBest))
		if key == lastKey then return end
		lastKey = key
		ui.scale.Scale = 1
		ui.panel.AnchorPoint = Vector2.new(1, 1)
		ui.panel.Size = UDim2.fromOffset(w, listH)
		ui.panel.Position = UDim2.new(1, -right, 1, -bottomY)
		-- (10 Dec) LOAD BEST (when a heavier weight is ready) sits beside Remove, with the weights; one line each, never
		-- wrapped: the long words when they fit at ~80% of the row text, else the short ones
		local px = math.max(10, math.floor(rowH * 0.42 * 0.8 * units))
		local TextService = game:GetService("TextService")
		local function setLabel(button, long, short, widthUnits)
			local label = button:FindFirstChild("Text")
			if not label then return end
			label.TextWrapped = false
			local limit = label:FindFirstChildOfClass("UITextSizeConstraint")
			if limit then limit.MaxTextSize = px end
			-- (10 Dec: TextScaled drew "Best" smaller than "Remove" in the same box) one fixed size for both words
			label.TextScaled = false
			label.TextSize = math.max(9, math.floor(px / math.max(units, 0.1)))
			local need = TextService:GetTextSize(long, px, Enum.Font.MontserratBlack, Vector2.new(9999, 9999)).X
			local avail = (widthUnits - 10) * units
			label.Text = if need <= avail then long else short
			-- (19 Dec, verifier: "Working Set" spilled out of its 59 px button on a phone) when even the short words do not fit on
			-- one line: two lines, and smaller until the widest word fits
			if need > avail and TextService:GetTextSize(short, px, Enum.Font.MontserratBlack, Vector2.new(9999, 9999)).X > avail then
				label.TextWrapped = true
				local widest = 0
				for word in string.gmatch(short, "%S+") do
					widest = math.max(widest, TextService:GetTextSize(word, px, Enum.Font.MontserratBlack, Vector2.new(9999, 9999)).X)
				end
				if widest > avail then label.TextSize = math.max(8, math.floor(label.TextSize * avail / widest)) end
			end
		end
		if wantBest then
			local half = math.floor((w - 6) / 2)
			ui.remove.AnchorPoint = Vector2.new(0, 0)
			ui.remove.Position = UDim2.fromOffset(0, 0)
			ui.remove.Size = UDim2.fromOffset(half, removeH)
			ui.loadBest.Position = UDim2.fromOffset(w - half, 0)
			ui.loadBest.Size = UDim2.fromOffset(half, removeH)
			setLabel(ui.remove, "Remove", "Remove", half)
			local active = ctx.current()
			if active and active.machine.pose == "BenchPress" then
				setLabel(ui.loadBest, "Working Set · ~8 reps", "Working Set", half)
			else
				setLabel(ui.loadBest, "Load Best", "Best", half)
			end
			do -- the star + the word centred as one group
				local star = ui.loadBest:FindFirstChild("Star")
				local label = ui.loadBest:FindFirstChild("Text")
				if star and label then
					local ts = label.TextSize
					local tw = TextService:GetTextSize(label.Text, ts, Enum.Font.MontserratBlack, Vector2.new(9999, 9999)).X
					local icon = math.floor(ts * 0.95)
					local gap = math.floor(ts * 0.3)
					local fits = icon + gap + tw <= half - 10
					star.Visible = fits
					star.Size = UDim2.fromOffset(icon, icon)
					star.Position = UDim2.new(0.5, -(tw + gap + icon) / 2 + icon / 2, 0.5, -1)
					label.Position = UDim2.new(0.5, if fits then (icon + gap) / 2 else 0, 0.5, 0)
				end
			end
		else
			ui.remove.AnchorPoint = Vector2.new(0.5, 0)
			ui.remove.Position = UDim2.new(0.5, 0, 0, 0)
			ui.remove.Size = UDim2.fromOffset(math.floor(rowW * 0.94), removeH)
			setLabel(ui.remove, "Remove Weight", "Remove", math.floor(rowW * 0.94))
		end
		ui.loadBest.Visible = wantBest
		do
			local pad = ui.grid:FindFirstChildOfClass("UIPadding")
			if pad then local u = UDim.new(0, PADV) pad.PaddingTop, pad.PaddingLeft, pad.PaddingRight = u, u, u; pad.PaddingBottom = UDim.new(0, GAPV) end
			local lay = ui.grid:FindFirstChildOfClass("UIListLayout") or ui.grid:FindFirstChildOfClass("UIGridLayout")
			if lay and lay:IsA("UIListLayout") then lay.Padding = UDim.new(0, GAPV) end
		end
		ui.grid.Position = UDim2.fromOffset(0, removeH + PL.REMOVE_GAP)
		ui.grid.Size = UDim2.new(1, 0, 1, -(removeH + PL.REMOVE_GAP))
		local stepsMode = okState and type(st) == "table" and st.steps == true
		ui.remove.Visible = not stepsMode
		if stepsMode then
			ui.loadBest.Visible = false
			ui.grid.Position = UDim2.fromOffset(0, 0)
			ui.grid.Size = UDim2.fromScale(1, 1)
		end
		for _, entry in pairs(ui.cards) do
			entry.card.Size = UDim2.new(1, 0, 0, rowH)
			if entry.relabel then entry.relabel() end
			-- (10 Dec: the count's size is set in relabel: its own slot at the right edge)
		end
		ctx.hud.columnListH = 0
		if (ctx.hud.leftInset or 0) ~= 0 then
			ctx.hud.leftInset = 0
			if ctx.hud.placeForInput then ctx.hud.placeForInput() end
		end
		return
	end
	-- (9 Dec, founder v3) ONE strip on REP's bottom line, from just left of the REP column to just right of the offers
	-- (AUTO REP / 2X EXP, bottom-left, REP's width): as many chips as fit, the rest scroll sideways (a cut chip says so)
	local groupW = root.AbsoluteSize.X / units
	local stackLeft = repRight + MachineHud.RepSize.X + 14
	local room = groupW - stackLeft - (repRight + MachineHud.RepSize.X + 14)
	local full = REMOVE_W + 3 * STRIP_PAD + (ui.count or 1) * (CARD_W + GAP) + 4
	local w = math.max(REMOVE_W + 3 * STRIP_PAD + 1.5 * (CARD_W + GAP), math.min(room, full))
	local h = CARD_H + (if phone then 6 else 14)
	local key = string.format("%d|%d|%d|%d|%d", math.floor(w + 0.5), math.floor(groupW + 0.5), math.floor(groupH + 0.5), repRight, repBottom)
	if key == lastKey then return end
	lastKey = key
	ui.scale.Scale = 1
	ui.panel.AnchorPoint = Vector2.new(1, 1)
	ui.panel.Size = UDim2.fromOffset(w, h)
	ui.panel.Position = UDim2.new(1, -stackLeft, 1, -repBottom)
	-- (9 Dec, founder: on phone the glass box covered the lifter's legs) see-through glass on phone, the kit's own on PC
	ui.panel.BackgroundTransparency = if phone then 0.8 else 0.42
	ui.panel.ImageTransparency = if phone then 0.55 else 0
	local overlay = ui.panel:FindFirstChild("Overlay")
	if overlay and overlay:IsA("ImageLabel") then overlay.ImageTransparency = if phone then 0.55 else 0 end
	local inset = 0 -- (9 Dec: STOP sits at the right thumb now, nothing to step past on the left)
	if (ctx.hud.leftInset or 0) ~= inset then
		ctx.hud.leftInset = inset
		if ctx.hud.placeForInput then ctx.hud.placeForInput() end
	end
end

function PlateRack.Refresh()
	if not ctx then return end
	local hud = ctx.hud
	local s = state()
	local showZone = s ~= nil and Machines.HasZones(s.machine) and not s.tutorial and (s.machine.tiers[s.work].weight or 0) > 0
	-- (5 Dec, owner: "where the new system at?" on the tutorial's Flat Bench) the tutorial uses the plate rack too, so a
	-- new player never learns - / + first; it just doesn't open by itself there (PLATES opens it)
	local canRack = s ~= nil and (s.per ~= nil or s.steps == true)
	hud.rackOpen.Visible = canRack
	if canRack and not open then hud.rackLabel.Text = if s.machine.trains == "Stamina" then "SPEED" else "CHANGE" end
	-- (5 Dec, owner: "we have both plate rack and weight + and -", decided from the rival study: Gym Monster, Power
	-- Lifters and Gym League load plates, nobody has both) a machine with plates has no - / +: PLATES takes +'s place and
	-- a tap on the weight opens the rack too. Dumbbells, the treadmill and Strongman keep - / +.
	hud.minusButton.Visible = not canRack
	hud.plusButton.Visible = not canRack
	if hud.weightTap then hud.weightTap.Visible = false end
	-- (the rack shows the plate tiers: the tier line's plate ladder steps aside for PLATES)
	if canRack and hud.ladder then hud.ladder.Visible = false end
	if not showZone then hud.zoneLabel.TextColor3, hud.zoneLabel.TextSize = Colors.Muted, 12 end
	if not s then return end
	local tiers = s.machine.tiers
	local zoneText, zoneColor = "", Colors.Text
	if showZone then updateZone(s, hud, tiers) else hud.zoneLabel.Text = "" end
	if not canRack then PlateRack.Close() return end
	local list = if s.steps then stepsFor(s) else platesFor(s)
	if not open or not ui then
		if s.steps then return end
		if loadTier ~= s.view and not pendingFor(s) then
			local load = saved[s.machine.id]
			if load and load.tier == s.view then
				counts, loadOrder, loadTier = table.clone(load.counts), table.clone(load.order), load.tier
				publish(s, list)
			else
				fromWeight(s, list)
			end
		end
		return
	end
	-- The upcoming tiers use the same rows as owned plates with their locked treatment.
	local key = s.machine.id .. "|" .. tostring(s.owned)
	for _, plate in ipairs(list) do key ..= "|" .. plate.key end
	if key ~= shownKey then
		shownKey = key
		for _, entry in pairs(ui.cards) do entry.card:Destroy() end
		ui.cards = {}
		ui.count = 0
		for _, plate in ipairs(list) do
			ui.count += 1
			makeRow(plate, ui.count)
		end
		lastKey = nil
		local sv = saved[s.machine.id]
		if s.steps then
			-- (step rows: nothing to load)
		elseif s.per and sv and (sv.tier == s.view or pendingFor(s)) then
			counts, loadOrder, loadTier = table.clone(sv.counts), table.clone(sv.order), sv.tier
			publish(s, list)
		else
			fromWeight(s, list)
		end
		ui.grid.CanvasPosition = Vector2.zero
	elseif s.per and loadTier ~= s.view and not pendingFor(s) then
		-- (the weight changed some other way: - / +, LOAD BEST, the server) the plates follow it
		-- (8 Dec) unless the plates on the bar already make that step (the server snaps its step to your plates)
		if #loadOrder > 0 and snap(s, totalOf(s, list)) == s.view then
			loadTier = s.view
			publish(s, list)
		else
			fromWeight(s, list)
		end
	end
	local outer = outerPlate(list)
	for _, entry in pairs(ui.cards) do
		if entry.plate.step then
			local locked = entry.plate.locked == true
			entry.tint(entry.plate.step == s.view and not locked, locked, false)
			entry.count.Visible = false
			entry.needText = if locked then entry.plate.need else nil
			if entry.lock then entry.lock.Visible = locked end
			if entry.lockIcon then entry.lockIcon.Visible = locked end
			if entry.relabel then entry.relabel() end
			continue
		end
		local n = counts[entry.plate.key] or 0
		entry.count.Text = "x" .. tostring(n)
		entry.badge.Visible = n > 0 -- (10 Dec, owner: every plate on the bar shows its count, x1 too)
		entry.count.TextColor3 = if entry.light then PL.ink else Color3.new(1, 1, 1)
		-- (8 Dec) BAR FULL: a plate that no longer fits the sleeve is greyed (a tap says BAR FULL)
		local owned = not entry.plate.tier or entry.plate.tier <= s.owned
		if owned and s.per == 2 then
			local full = not fitsWith(list, loadOrder, entry.plate.key, s.barK)
			local art = entry.card:FindFirstChild("Art", true)
			if art and art:IsA("ImageLabel") then art.ImageColor3 = if full then Color3.fromRGB(92, 96, 108) else Color3.new(1, 1, 1) end
			entry.card:SetAttribute("BarFull", full or nil)
		end
		local lockedRow = entry.lock ~= nil and entry.plate.tier > s.owned
		if entry.tint then entry.tint(not lockedRow and n > 0 and outer ~= nil and outer.key == entry.plate.key, lockedRow, not lockedRow and n > 0) end
		if entry.lockIcon then entry.lockIcon.Visible = lockedRow end
		if lockedRow then
			entry.needText, entry.needColor = needOf(entry.plate)
			entry.count.Visible = false
		else
			entry.needText = nil
		end
		if entry.relabel then entry.relabel() end
		if entry.lock then
			entry.lock.Visible = entry.plate.tier > s.owned
			-- (6 Dec) a locked plate is the real plate, dimmed, under the lock glyph
			local art = entry.card:FindFirstChild("Art", true)
			if art and art:IsA("ImageLabel") then art.ImageColor3 = if entry.lock.Visible then Color3.fromRGB(92, 96, 108) else Color3.new(1, 1, 1) end
			local lb = entry.card:FindFirstChild("Lb")
			if lb then lb.Visible = false end -- (the plate shows its own number)
			local need = entry.lock:FindFirstChild("Need")
			local needText = need and need:FindFirstChild("Text")
			if needText then
				local text, color = needOf(entry.plate)
				needText.Text = text
				Kit.SetTagColor(need, color) -- (7 Dec: Kit.Tag is a colour plate now)
			end
		end
	end
	ui.total.Text = (if tiers[s.view].label and string.sub(tiers[s.view].label, 1, 1) ~= "+" then tiers[s.view].label else tostring(tiers[s.view].weight)) .. " LB"
	ui.zone.Text = if showZone then (string.gsub(zoneText, "MAX (%d+)", "YOUR MAX %1 LB")) else ""
	ui.zone.TextColor3 = zoneColor
	place()
end

function PlateRack.Open()
	local s = state()
	if not s or not (s.per or s.steps) then return end
	build()
	if not ui then return end
	open = true
	ctx.hud.rackLabel.Text = "DONE"
	Players.LocalPlayer:SetAttribute("PlateRackOpen", true)
	shownKey = nil
	ui.panel.Visible = true
	lastKey = nil
	-- (5 Dec: a slim strip: the weight card, MAX OUT and the talent bar stay)
	Audio.PlayUI("Click")
	PlateRack.Refresh()
end

-- folds back to the small card (a lift, STOP, getting off)
function PlateRack.Close()
	if not open then return end
	open = false
	if ui then ui.panel.Visible = false end
	if ctx then
		local cur = ctx.current()
		ctx.hud.rackLabel.Text = if cur and cur.machine.trains == "Stamina" then "SPEED" else "CHANGE"
		ctx.hud.plateReadoutInset = nil
		if ctx.hud.placeReadout then ctx.hud.placeReadout() end
	end
	if ctx and ctx.hud.leftInset and ctx.hud.leftInset ~= 0 then
		ctx.hud.leftInset = 0
		if ctx.hud.placeForInput then ctx.hud.placeForInput() end
	end
	game:GetService("Players").LocalPlayer:SetAttribute("PlateRackOpen", nil)
	if ctx then ctx.hud.columnListH = 0 end
	if ctx and ctx.hud.panel then ctx.hud.panel.Visible = true end
end
function PlateRack.IsOpen(): boolean return open end
-- The first bench lesson recommends a standard pair within the player's working weight.
function PlateRack.TutorialPair(): (number?, GuiObject?)
	local s = state()
	if not s or s.per ~= 2 then return nil, nil end
	local list = platesFor(s)
	local cap = s.machine.tiers[s.work].weight + 1e-6
	local now = totalOf(s, list)
	local best = nil
	for _, p in ipairs(list) do
		if not p.tier and p.lb <= 10 and now + 2 * p.lb <= cap and fitsWith(list, loadOrder, p.key, s.barK) and (not best or p.lb > best.lb) then best = p end
	end
	if not best then return nil, nil end
	return best.lb, if open and ui and ui.cards[best.key] then ui.cards[best.key].card else nil
end
function PlateRack.BestTotal(machine, index: number, owned: number): number
	local tiers = machine.tiers
	local _, total = PlateLook.Best(tiers[1].weight, tiers[math.clamp(index, 1, #tiers)].weight, owned, if require(Shared.Config.Bars).Applies(machine) then tonumber(Players.LocalPlayer:GetAttribute("BarTier")) else 0)
	return total
end

function PlateRack.StepOf(machine, total: number): number
	local best = 1
	for i, tier in ipairs(machine.tiers) do
		if tier.weight > total + 1e-6 then break end
		best = i
	end
	return Machines.RealTier(machine, best)
end

function PlateRack.IsBest(): boolean?
	local s = state()
	if not s or s.per ~= 2 or s.tutorial then return nil end
	local _, best = PlateLook.Best(s.machine.tiers[1].weight, staminaBudget(s), s.owned, s.barK)
	local actual = ctx.current().model:GetAttribute("LoadoutTotal")
	return type(actual) == "number" and math.abs(actual - best) < 1e-6
end

function PlateRack.ApplyBest(): boolean
	local s = state()
	if not s or s.per ~= 2 then return false end
	local list = platesFor(s)
	local side, total = PlateLook.Best(s.machine.tiers[1].weight, if s.tutorial then s.machine.tiers[s.work].weight else staminaBudget(s), s.owned, s.barK)
	counts, loadOrder = {}, {}
	for _, p in ipairs(side) do
		local key = if p.tier then "f" .. p.tier else "s" .. p.lb
		counts[key] = (counts[key] or 0) + 1
		table.insert(loadOrder, key)
	end
	loadTier = PlateRack.StepOf(s.machine, total)
	pending = { tier = loadTier, t = os.clock() }
	publish(s, list)
	ctx.select(loadTier)
	PlateRack.Refresh()
	return true
end

-- (15 Dec, mechanics review 2: INTENSITY) load a share of LOAD BEST (share), or the working max (workMax, the PR attempt);
-- over LOAD BEST is capped by what you can lift fresh (Stamina.FreshLimit), like the server's TOO HEAVY
local function intensityOff(s): boolean
	if not s or s.per ~= 2 then return true end
	if game:GetService("RunService"):IsStudio() and workspace:GetAttribute("TestActiveReps") == true then return false end -- (Studio test switch)
	return s.tutorial == true
end
function PlateRack.ApplyTarget(share: number?, workMax: boolean?): boolean
	local s = state()
	if intensityOff(s) then return false end
	local list = platesFor(s)
	-- (the server's WORKING line = your working max's weight, MachineService intensity: a share of it)
	local work = s.machine.tiers[s.work].weight
	local cap = if workMax then work else work * (share or 1)
	if share and share > 1 then cap = math.max(cap, work + 1) end -- (over the line by at least one plate step)
	if cap > work then
		local St = require(Shared.Config.Stamina)
		cap = math.min(cap, St.FreshLimit(s.machine, s.work, ClientData.Get().growthSpurts))
	end
	cap = math.max(cap, s.machine.tiers[1].weight)
	local side, total = PlateLook.Best(s.machine.tiers[1].weight, cap, s.owned, s.barK)
	counts, loadOrder = {}, {}
	for _, p in ipairs(side) do
		local key = if p.tier then "f" .. p.tier else "s" .. p.lb
		counts[key] = (counts[key] or 0) + 1
		table.insert(loadOrder, key)
	end
	loadTier = PlateRack.StepOf(s.machine, total)
	pending = { tier = loadTier, t = os.clock() }
	publish(s, list)
	ctx.select(loadTier)
	PlateRack.Refresh()
	return true
end

-- the load on the bar / LOAD BEST (nil off a bar or in the tutorial): Config/Intensity.Of reads it
function PlateRack.Ratio(): number?
	local s = state()
	if intensityOff(s) then return nil end
	local best = s.machine.tiers[s.work].weight
	local cur = ctx.current()
	local actual = cur and cur.model and cur.model:GetAttribute("LoadoutTotal")
	if type(actual) ~= "number" or best <= 0 then return 1 end
	return actual / best
end

-- a PR attempt is possible: your working max is above your best on this machine
function PlateRack.CanPR(): boolean
	local s = state()
	if intensityOff(s) then return false end
	local p = ClientData.Get().machines[s.machine.id]
	return s.work > ((p and p.best) or 1)
end

function PlateRack.Machine() local cur = ctx and ctx.current() return cur and cur.machine end

-- (15 Dec, Silver's Gym study #2) the numbers before the set: 1RM (the heaviest you may lift = Machines.OverTier, the same
-- line as TOO HEAVY), about how many reps your stamina gives at the loaded weight (the cost canAffordRep charges), the
-- working weight (RECOMMENDED) and whether the load is over the 1RM
function PlateRack.Numbers()
	local s = state()
	if not s or s.machine.staminaCost == nil then return nil end
	local cur = ctx.current()
	local loaded = cur and cur.model and cur.model:GetAttribute("LoadoutTotal")
	local tiers = s.machine.tiers
	local oneRM = tiers[s.over] and tiers[s.over].weight or tiers[s.work].weight
	loaded = if type(loaded) == "number" then loaded else tiers[s.work].weight
	local data = ClientData.Get()
	local reps = nil
	if s.machine.staminaCost > 0 then
		local Gains = require(Shared.Config.Gains)
		local tier = PlateRack.StepOf(s.machine, loaded)
		local cost = stamina.RepCost(s.machine.staminaCost, data.growthSpurts) * Machines.Effort(s.machine, tier, s.work, loaded) * Gains.StaminaTempo
		local max = game:GetService("Players").LocalPlayer:GetAttribute("MaxStamina") or stamina.Max
		if s.machine.plateKind == "Bar" and not s.machine.dumbbell and not s.tutorial then
			cost = stamina.SingleLoad(s.machine, s.work, data.growthSpurts, loaded, max)
		end
		cost = require(Shared.UI.ActiveRep).Cost(s.machine, cost, s.work, tier, loaded)
		reps = if cost > 0 then math.floor((data.stamina or max) / cost) else nil
	end
	return { oneRM = oneRM, loaded = loaded, reps = reps, work = tiers[s.work].weight, over = loaded > oneRM + 1e-6 }
end
-- what the intensity row sits on: the CHANGE WEIGHT button, open or closed (18 Dec, owner: "when i open the change weight,
-- the light working heavy and pr attempt went on top": it sat on the open column's top, over the growth card; the button
-- stays put when the column opens, only its label turns DONE)
function PlateRack.Panel() return ctx and ctx.hud and ctx.hud.rackOpen end

function PlateRack.BestStep(machine, work: number, owned: number): number
	return PlateRack.StepOf(machine, PlateRack.BestTotal(machine, work, owned))
end

function PlateRack.LoadBest()
	if ctx then ctx.loadBest() end
end

function PlateRack.Bind(context)
	ctx = context
	ctx.hud.rackOpen.Activated:Connect(function()
		if open then PlateRack.Close() else PlateRack.Open() end
	end)
end

function PlateRack.Reset()
	PlateRack.Close()
	counts, loadOrder = {}, {}
	loadTier, pending, shownKey, sentLoad = nil, nil, nil, nil
	if lastModel then
		for _, key in ipairs({ "Loadout", "LoadoutTier", "LoadoutTotal" }) do lastModel:SetAttribute(key, nil) end
		lastModel = nil
	end
	Players.LocalPlayer:SetAttribute("PlateRackLoad", nil)
end

return PlateRack
