-- GlowWalk (23 Dec 2026, "same look, more fun"): the walking screen's ONE goal. Config/GlowUI switch Hud.
--  * the goal pill at the top: the muscle's picture, the place, one short order, its count. A joke when it's done. Tap = go there.
--  * the world's one goal light: GuidePath's path of light to a spotlight on the machine. Nothing else points at a goal.
--  * boss bubbles only within 10 studs and for 3 seconds (the pill steps aside); two floating labels never share a spot.
-- It decides NO goal: the tutorial (UIBus.CoachStep), the goal card (UIBus.CoachGoal) and the growth bar (UIBus.GrowPlace) do.
-- Words: GYM ARC/Progress/2026-12-23 Coach lines - every order and joke.md
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = script.Parent.Parent
local Glow = require(script.Parent.Glow)
local Layout = require(script.Parent.Layout)
local UIBus = require(script.Parent.UIBus)
local GuidePath = require(script.Parent.GuidePath)
local ClientData = require(Shared.ClientData)
local Machines = require(Shared.Config.Machines)
local Muscles = require(Shared.Config.Muscles)
local Onboarding = require(Shared.Config.Onboarding)
local Bars = require(Shared.Config.Bars)
local New = Glow.New
local GREEN = Color3.fromHex("#45E08A")
local player = Players.LocalPlayer

local GlowWalk = {}
local SET = 10 -- (SetPay.SetSize: the game's own "set done" beat)
local setReps, setMachine = 0, nil
UIBus.TutorialRep.Event:Connect(function(machine, reps)
	local id = if type(machine) == "table" then machine.id elseif typeof(machine) == "Instance" then machine:GetAttribute("MachineId") else machine
	setMachine, setReps = id, tonumber(reps) or 0
end)
ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("MachineState").OnClientEvent:Connect(function(state) if state == "Exit" then setReps, setMachine = 0, nil end end)

------------------------------------------------------------------------ the words
local JOKE = {
	Bench = "The bar says ouch!", Record = "That bar needs a nap!", Grow = "Doors, watch your heads!", Bar = "The old bar is crying!", Plates = "Dex can't lift the box!",
	Ned = "Ned blames his shoelaces!", Sam = "Sam is extra sulky now!", Roll = "Your trainer brought snacks!", Arms = "The table wants a break!",
	SquatRack = "Stairs are scared now!", CrunchBench = "The bench got crunched!", PullUpBar = "Gravity wants a rematch!", Floor = "The floor felt that one!",
}
local FULL = { Chest = "The bench needs a hug!", Back = "Gravity wants a rematch!", Legs = "Stairs are scared now!", Core = "The bench got crunched!",
	Shoulders = "High shelves fear you now!", Arms = "Jars open when you wave!" }
local function commas(n: number): string
	return (string.gsub(string.reverse((string.gsub(string.reverse(tostring(math.floor(n))), "(%d%d%d)", "%1,"))), "^,", ""))
end
local function groupOf(id: string?): string?
	local machine = id and Machines.ById[id]
	local muscle = machine and machine.muscles and machine.muscles[1] and Muscles.ById[machine.muscles[1].id]
	return muscle and muscle.group
end
-- { key, place, line, n, of, small, group, target, joke }: line = the order, n/of = its count, small = words where a count would be
local function growOrder(small: string?)
	local at = UIBus.GrowPlace and UIBus.GrowPlace(setReps > 0 and setMachine or nil)
	if not at then return nil end
	if at.ready then return { key = "grow", place = "Tap GROW", line = "You are ready to grow!", target = nil, joke = JOKE.Grow, icon = "i_flame" } end
	local n = if setMachine == at.id and setReps > 0 then (setReps - 1) % SET + 1 else 0
	return { key = "train" .. at.group, place = at.name, line = small or ("Do " .. SET .. " reps"), n = n, of = SET, group = at.group, target = at.id, joke = FULL[at.group], missing = at.missing }
end
local TOTAL = 1
for _, step in ipairs(Onboarding.Steps) do if step.id == "FillBar" then TOTAL = 1 + (step.done.count or 4) break end end

local function fromTutorial(t)
	local function at(id, line, n, of, joke, key)
		return { key = key or t.id, place = Machines.ById[id] and Machines.ById[id].name or id, line = line, n = n, of = of, group = groupOf(id), target = if t.machine then nil else id, joke = joke }
	end
	if t.id == "GoBench" or t.id == "FirstLift" or t.id == "FillBar" then
		local n = if t.id == "FillBar" then 1 + t.reps elseif t.id == "FirstLift" then math.min(t.reps, 1) else 0
		return at("FlatBench", if t.machine and n == 0 then "Tap to lift!" else "Do " .. TOTAL .. " reps", n, TOTAL, JOKE.Bench, "bench5")
	elseif t.id == "StopBench" then
		if not t.machine then return growOrder() end
		local text = t.text or ""
		local pair, load, once = string.match(text, "^Tap (%d+) LB"), string.match(text, "^(%d+) lb loaded"), string.match(text, "^Lift once at (%d+)")
		if pair then return at("FlatBench", "Tap the " .. pair .. " LB plate") end
		if load then return at("FlatBench", "Tap Done: " .. load .. " lb") end
		if once then return at("FlatBench", "Lift " .. once .. " lb", 0, 1, JOKE.Record, "heavy") end
		if string.find(text, "Tap CHANGE", 1, true) then return at("FlatBench", "Tap Change weight") end
		if string.find(text, "lb lifted", 1, true) then return at("FlatBench", if string.find(text, "Tap Done", 1, true) then "Tap Done" else "Jump off the bench") end
		return at("FlatBench", "Keep lifting: new plates soon")
	elseif t.id == "ShopBar" then
		local price = Bars.List[1] and Bars.List[1].price or 0
		local coins = tonumber(ClientData.Get().coins) or 0
		if coins < price then return growOrder(commas(coins) .. " of " .. commas(price) .. " coins") end
		return { key = "bar", place = "Dex's Shop", line = "Buy the Power Bar", small = commas(price), icon = "i_coin", target = t.target or "Coach", joke = JOKE.Bar }
	elseif t.id == "BeatNed" then
		return { key = "ned", place = "Noodle Ned", line = "Win 1 lift-off", n = 0, of = 1, group = "Arms", target = t.target, joke = JOKE.Ned }
	elseif t.id == "BeatBenny" then
		return { key = "sam", place = "Sam Sulky", line = "Win 1 match", n = 0, of = 1, group = "Arms", target = t.target, joke = JOKE.Sam }
	elseif t.doneType == "reps" and t.home then
		return at(t.home, "Do " .. t.count .. " reps", math.min(t.reps, t.count), t.count, JOKE[t.home] or JOKE.Bench)
	elseif t.ids and t.ids[1] then
		local id = if t.machine and table.find(t.ids, t.machine) then t.machine else t.ids[1]
		local group = groupOf(id)
		local n = if setMachine == id and setReps > 0 then (setReps - 1) % SET + 1 else 0
		return { key = "train" .. tostring(group), place = Machines.ById[id] and Machines.ById[id].name or id, line = "Do " .. SET .. " reps", n = n, of = SET, group = group, target = if t.machine == id then nil else t.target, joke = group and FULL[group],
			missing = UIBus.GrowPlace and (UIBus.GrowPlace(nil) or {}).missing }
	elseif t.id == "GrowthSpurt1" or t.doneType == "spurtReady" or t.doneType == "spurts" or t.id == "Goal" then
		return growOrder()
	elseif t.target and Machines.ById[t.target] then
		return at(t.target, "Do 3 reps", 0, 3)
	end
	return nil -- (a step without an order here keeps its old line in the band)
end
local function fromGoal(g)
	local head = string.gsub(g.head or "", "%s*%(%d+/%d+%)$", "")
	if g.kind == "bench" or g.kind == "record" then
		local weight = string.match(g.head or "", "([%d,]+)%s*[lL][bB]") or string.match(g.head or "", "([%d,]+)")
		local machine = Machines.ById[g.target]
		if not machine or not weight then return nil end
		if (g.fraction or 1) < 1 then return growOrder() end
		return { key = "record" .. g.target .. weight, place = machine.name, line = "Lift " .. weight .. " lb", n = 0, of = 1, group = groupOf(g.target), target = g.target, joke = JOKE.Record }
	elseif g.kind == "boss" then
		return { key = "boss" .. tostring(g.bossId), place = string.gsub(head, "^Beat ", ""), line = "Win 1 match", n = 0, of = 1, group = "Arms", target = g.target, joke = if g.bossId == "Benny" then JOKE.Sam else JOKE.Arms }
	elseif g.kind == "opponent" then
		local wins = tonumber(string.match(g.head or "", "%((%d+)/3%)"))
		return { key = "arms" .. tostring(wins or g.head), place = "Arm Table", line = if wins then "Win 3 matches" else "Win 1 match", n = wins or 0, of = if wins then 3 else 1, group = "Arms", target = g.target, joke = JOKE.Arms }
	elseif g.kind == "forge" then
		local bar = string.find(string.lower(head), "bar", 1, true) ~= nil
		return { key = "buy" .. head, place = "Dex's Shop", line = if string.sub(head, 1, 4) == "Buy " then head else "Buy " .. head, icon = "i_coin", target = "Coach", joke = if bar then JOKE.Bar else JOKE.Plates }
	elseif g.kind == "agency" then
		return { key = "roll", place = "Trainer Agency", line = "Roll 1 free trainer", icon = "i_gift", target = g.target, joke = JOKE.Roll }
	elseif g.kind == "hall" then
		return { key = "hall", place = "Hall of Fame", line = "Go inside", icon = "i_flame", joke = "Your statue needs dusting!" }
	elseif g.kind == "recordHome" then
		return { key = "total", place = "Flat Bench", line = "Beat your best", group = "Chest", target = "FlatBench", joke = JOKE.Floor }
	elseif g.kind == "gym" then
		return { key = "gym" .. head, place = head, line = "Go inside", icon = "i_flame", target = g.target }
	end
	local coins, price = string.match(g.sub or "", "^(%S+) / (%S+) coins")
	return growOrder(if coins then coins .. " of " .. price .. " coins" else nil)
end

------------------------------------------------------------------------ the pill
local gui = New("ScreenGui", { Name = "GoalPill", ResetOnSpawn = false, IgnoreGuiInset = true, ScreenInsets = Enum.ScreenInsets.None, DisplayOrder = 7, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Enabled = false }, player:WaitForChild("PlayerGui"))
local pill, picture, light, title, line, count, steps, ring, stepBox
local order, shownOf = nil, nil
local go: (() -> ())? = nil
local function build()
	gui:ClearAllChildren()
	local screen = Glow.Screen()
	local root = Glow.Root(gui, screen)
	local w, h = if screen.phone then 236 else 258, if screen.phone then 48 else 52
	local k = h / 62
	pill = New("TextButton", { Name = "Pill", Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.fromOffset(w, h) }, root)
	Glow.Piece(pill, "panel", 1.05 * k)
	light = New("ImageLabel", { Name = "Light", Image = Glow.Art.soft, ImageTransparency = 0.62, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 34 * k, 0.5, 0), Size = UDim2.fromOffset(84 * k, 60 * k) }, pill)
	ring = Glow.Piece(pill, "ring", 1.05 * k, { ImageTransparency = 0.5 })
	picture = New("ImageLabel", { Name = "Picture", ScaleType = Enum.ScaleType.Fit, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 34 * k, 0.5, 0), Size = UDim2.fromOffset(60 * k, 50 * k) }, pill)
	title = Glow.Text(pill, "", if screen.phone then 16 else 17, 66 * k, 6 * k, w - 82 * k, { Name = "Place" })
	line = Glow.Text(pill, "", if screen.phone then 13 else 13, 66 * k, 33 * k, w - 82 * k, { Name = "Order", TextColor3 = Color3.fromHex("#D5DCE6") })
	stepBox = New("Frame", { Name = "Steps", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -16 * k, 0.5, 0), Size = UDim2.fromOffset(88 * k, 14 * k) }, pill)
	count = Glow.Text(pill, "", if screen.phone then 16 else 17, 0, 0, 74 * k, { Name = "Count", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -16 * k, 0.5, 0), TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = GREEN })
	Glow.Press(pill)
	pill.Activated:Connect(function() if go then go() end end)
	steps, shownOf = {}, nil
end
-- between the money plate and the event tile when there's room, else in the middle under them
local function place()
	local screen = Glow.Screen()
	local pg = player.PlayerGui
	local left, right = screen.barLeft, screen.size.X
	local money = pg:FindFirstChild("TopbarCurrency") and pg.TopbarCurrency:FindFirstChild("Plate")
	local bottom = 12
	if money and pg.TopbarCurrency.Enabled then
		left = (money.AbsolutePosition.X + money.AbsoluteSize.X) / screen.scale
		bottom = (money.AbsolutePosition.Y - pill.Parent.AbsolutePosition.Y + money.AbsoluteSize.Y) / screen.scale
	end
	local tiles = pg:FindFirstChild("TopTiles")
	for _, t in ipairs(tiles and tiles.Enabled and tiles:GetDescendants() or {}) do
		if t:IsA("TextButton") and t.Visible and t.AbsoluteSize.X > 0 then right = math.min(right, t.AbsolutePosition.X / screen.scale) end
	end
	local card = require(script.Parent.RightColumn).CardLeft()
	if card then right = math.min(right, card / screen.scale) end
	local w = pill.Size.X.Offset
	local wide = right - left >= w + 18
	local x = if wide then math.clamp(screen.size.X / 2, left + w / 2 + 9, right - w / 2 - 9) else math.min(screen.size.X / 2, right - w / 2 - 8)
	local y = if wide then 10 else bottom + 8
	if player:GetAttribute("LiftHud") == true then x, y = screen.size.X / 2, 12 end
	pill.Position = UDim2.fromOffset(math.floor(x), math.floor(y))
end
local function paint(o, joke: string?)
	local group = o.group
	local color = group and Glow.Colors[group] or Glow.Ember
	picture.Image = if group then Glow.Art[string.lower(group)] else Glow.Art[o.icon or "i_flame"]
	light.ImageColor3, ring.ImageColor3 = color, if joke then GREEN else color
	title.Text = if joke then "Done!" else o.place
	title.TextColor3 = if joke then GREEN else Color3.new(1, 1, 1)
	line.Text = joke or o.line
	local of = if joke then nil else o.of
	local pips = of and of <= 5 and of > 1
	stepBox.Visible = pips == true
	count.Visible = not joke and (o.small ~= nil or (of ~= nil and of > 5))
	count.Text = o.small or (if of then (o.n or 0) .. "/" .. of else "")
	count.TextColor3 = if o.small then Color3.fromHex("#FFC23D") else GREEN
	local k = pill.Size.Y.Offset / 62
	if pips then
		if shownOf ~= of then
			shownOf = of
			stepBox:ClearAllChildren()
			steps = {}
			local wide = math.min(24, (88 - (of - 1) * 5) / of) * k
			for i = 1, of do
				steps[i] = Glow.Solid(stepBox, Color3.new(1, 1, 1), 6 * k, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -(of - i) * (wide + 5 * k), 0.5, 0), Size = UDim2.fromOffset(wide, 8 * k) })
			end
		end
		for i, step in ipairs(steps) do step.ImageColor3, step.ImageTransparency = if i <= (o.n or 0) then GREEN else Color3.new(1, 1, 1), if i <= (o.n or 0) then 0 else 0.8 end
	end
	-- the words stop before the count
	local used = 82 * k + (if pips then (of * math.min(24, (88 - (of - 1) * 5) / of) + (of - 1) * 5 + 8) * k elseif count.Visible then 68 * k else 0)
	title.Size = UDim2.fromOffset(pill.Size.X.Offset - used, title.Size.Y.Offset)
	line.Size = UDim2.fromOffset(pill.Size.X.Offset - used, line.Size.Y.Offset)
end

------------------------------------------------------------------------ the loop
local JOKE_SECONDS = 2.2
local jokeUntil, jokeText, jokeOrder, lastJoke = 0, nil, nil, nil
local bubbleUp = false
local led = nil
local function captionUp(): boolean return UIBus.CaptionUp ~= nil and UIBus.CaptionUp() end
local function busy(): boolean
	return UIBus.MenuOpen == true or UIBus.MomentOn() or player:GetAttribute("WindowOpen") == true or UIBus.GuideRunning == true or UIBus.DexTalking == true or UIBus.StoryBusy == true
		or UIBus.GeneticsUp == true or (UIBus.PickOpen ~= nil and UIBus.PickOpen())
end
-- Studio only: why there is no pill (read by GymArcDoctorWalk)
local STUDIO = game:GetService("RunService"):IsStudio()
local function why(o): string
	local list = {}
	local function add(name: string, on: any) if on then table.insert(list, name) end end
	add("no goal", o == nil) add("menu", UIBus.MenuOpen == true) add("moment", UIBus.MomentOn()) add("window", player:GetAttribute("WindowOpen") == true)
	add("guide", UIBus.GuideRunning == true) add("dex", UIBus.DexTalking == true) add("story", UIBus.StoryBusy == true) add("genetics", UIBus.GeneticsUp == true)
	add("pick", UIBus.PickOpen ~= nil and UIBus.PickOpen()) add("bubble", bubbleUp) add("caption", captionUp())
	return table.concat(list, ", ")
end
-- someone is talking: only the pill steps aside, the light path stays
local function talk(): boolean return bubbleUp or captionUp() or (Glow.Screen().phone and require(script.Parent.SideMenu).DrawerUp()) end
local function current()
	local t = UIBus.CoachStep and UIBus.CoachStep()
	if t then
		if t.talking then return nil, nil, true end
		return fromTutorial(t), UIBus.CoachGo, true
	end
	local g = UIBus.CoachGoal and UIBus.CoachGoal()
	if not g then return nil, nil, false end
	return fromGoal(g), UIBus.CoachGoalGo, false
end
local function lead(target, inTutorial: boolean)
	-- (the tutorial leads its own steps; this only fills in when nobody else does)
	local owned, owner = GuidePath.Target()
	if led and owner ~= "Goal" then led = nil end
	if target and (owned == nil or owner == "Goal") then
		if led ~= target or owned == nil then
			led = target
			GuidePath.Show(target, "Goal")
			GuidePath.Mark(target, -1) -- (-1: the light goes out by itself when the path leads somewhere else)
		end
	elseif not target and led then
		led = nil
		GuidePath.Hide("Goal")
		GuidePath.Unmark()
	end
end
local function tick()
	local lifting = player:GetAttribute("LiftHud") == true
	local o, action, inTutorial = current()
	if STUDIO then gui:SetAttribute("Why", why(o)) end
	if jokeUntil > os.clock() and jokeOrder then
		local quiet = busy() or talk()
		gui.Enabled = not quiet
		if not quiet then paint(jokeOrder, jokeText) place() end
		return
	end
	-- done: the order changed because it was finished
	if order and (not o or o.key ~= order.key) and not busy() and not talk() then
		local was = order
		order = o
		-- (a muscle group's joke only when that group is really full, not when you only walk to another machine)
		local finished = was.joke ~= nil and was.key ~= lastJoke
		if string.sub(was.key, 1, 5) == "train" then finished = finished and o ~= nil and (o.key == "grow" or (o.missing ~= nil and not o.missing[was.group])) end
		if finished then
			lastJoke, jokeText, jokeOrder, jokeUntil = was.key, was.joke, was, os.clock() + JOKE_SECONDS
			return
		end
	end
	if o then order = o end
	local show = o ~= nil and not busy() and (not lifting or inTutorial or (o.of ~= nil and setMachine == o.target))
	gui.Enabled = show and not talk()
	lead(if show and not lifting then (o :: any).target else nil, inTutorial)
	if not show or not o then return end
	local target = o.target
	go = if inTutorial and action then action elseif string.sub(o.key, 1, 5) == "train" and target then function() GuidePath.Teleport(target) end else action
	paint(o)
	place()
end

------------------------------------------------------------------------ labels: never two on one spot, bubbles short and near
local BUBBLES = { StoryBubble = true, RivalNedBubble = true, RivalBubble = true, TrainerBubble = true }
local FIRST = { MachineSignInside = 0, MachineSignPrompt = 0.1, StoryBubble = 1, RivalNedBubble = 1, RivalBubble = 1, TrainerBubble = 1 }
local HIDDEN = 0.4 -- (studs, not OwnTagClient's 0.5: a label's MaxDistance while another one has its spot; Enabled stays its own script's)
local bubbleSince: { [BillboardGui]: { text: string, at: number } } = {}
local seen: { BillboardGui } = {}
local function collect()
	local list = {}
	for _, home in ipairs({ workspace, player.PlayerGui }) do
		for _, g in ipairs(home:GetDescendants()) do if g:IsA("BillboardGui") or g.Name == "MachineSignInside" then table.insert(list, g) end end
	end
	seen = list
end
local function shown(o: Instance): boolean
	local p: Instance? = o
	while p and not p:IsA("LayerCollector") do
		if p:IsA("GuiObject") and not p.Visible then return false end
		p = p.Parent
	end
	return true
end
local function rect(g: any, camera: Camera)
	if g:IsA("SurfaceGui") then -- (the machine sign: a glass diamond, always kept)
		local face = g.Adornee or g.Parent
		if not face or not face:IsA("BasePart") then return nil end
		local p, on = camera:WorldToViewportPoint(face.Position)
		if not on or p.Z <= 0 then return nil end
		local r = math.max(face.Size.X, face.Size.Y) * 0.5 * camera.ViewportSize.Y / (2 * p.Z * math.tan(math.rad(camera.FieldOfView) / 2))
		return p.X - r, p.Y - r, p.X + r, p.Y + r, face.Position
	end
	local at = g.Adornee or g.Parent
	local pos = if not at then nil elseif at:IsA("Attachment") then at.WorldPosition elseif at:IsA("BasePart") then at.Position elseif at:IsA("Model") then at:GetPivot().Position else nil
	if not pos then return nil end
	local size = if at:IsA("BasePart") then at.Size elseif at:IsA("Model") then at:GetExtentsSize() else Vector3.zero
	local w = pos + g.StudsOffsetWorldSpace + camera.CFrame:VectorToWorldSpace(g.StudsOffset + g.ExtentsOffset * size / 2) + g.ExtentsOffsetWorldSpace * size / 2
	local p, on = camera:WorldToViewportPoint(w)
	local far = (w - camera.CFrame.Position).Magnitude
	local reach = if g.MaxDistance == HIDDEN then g:GetAttribute("WalkMax") or 40 else g.MaxDistance
	if not on or p.Z <= 0 or (reach > 0 and far > reach) then return nil end
	local x0, y0, x1, y1 = math.huge, math.huge, -math.huge, -math.huge
	for _, l in ipairs(g:GetDescendants()) do
		if (l:IsA("TextLabel") or l:IsA("TextButton")) and l.Text ~= "" and l.TextTransparency < 0.9 and shown(l) then
			local a, s, b = l.AbsolutePosition, l.AbsoluteSize, l.TextBounds
			if b.X > 0 then
				local x = if l.TextXAlignment == Enum.TextXAlignment.Left then a.X elseif l.TextXAlignment == Enum.TextXAlignment.Right then a.X + s.X - b.X else a.X + (s.X - b.X) / 2
				local y = if l.TextYAlignment == Enum.TextYAlignment.Top then a.Y elseif l.TextYAlignment == Enum.TextYAlignment.Bottom then a.Y + s.Y - b.Y else a.Y + (s.Y - b.Y) / 2
				x0, y0, x1, y1 = math.min(x0, x), math.min(y0, y), math.max(x1, x + b.X), math.max(y1, y + b.Y)
			end
		end
	end
	if x1 <= x0 then return nil end
	local ox, oy = p.X - g.AbsoluteSize.X * g.SizeOffset.X - g.AbsoluteSize.X / 2, p.Y - g.AbsoluteSize.Y / 2
	return ox + x0, oy + y0, ox + x1, oy + y1, pos
end
-- WalkMax = its real reach, kept for good: OwnTagClient hides tags the same way and may save our 0.4 as "the old reach"
local hidden: { [BillboardGui]: boolean } = {}
local function hide(g: BillboardGui, on: boolean)
	if not g:IsA("BillboardGui") then return end
	hidden[g] = if on then true else nil
	if on then
		if g.MaxDistance ~= HIDDEN and not g:GetAttribute("EdgeMax") then
			g:SetAttribute("WalkMax", g.MaxDistance)
			g.MaxDistance = HIDDEN
		end
	elseif g.MaxDistance == HIDDEN then
		g.MaxDistance = g:GetAttribute("WalkMax") or 40
	end
end
-- the screen's own pieces and (for your own name) the hall's ring light: no name ever sits on them
local function walls(camera: Camera)
	local list = {}
	local SideMenu = require(script.Parent.SideMenu)
	local inset = game:GetService("GuiService"):GetGuiInset()
	local pill = gui and gui:FindFirstChild("Pill", true)
	local strips = { pill }
	for _, id in ipairs({ "Store", "Muscles", "Auras", "Gifts" }) do table.insert(strips, SideMenu.VisibleButton(id)) end
	for _, o in ipairs(strips) do
		if o and shown(o) and o.AbsoluteSize.X > 0 then
			local top = o:FindFirstAncestorWhichIsA("ScreenGui")
			local dy = if top and not top.Enabled then nil else inset.Y
			if dy then
				local a, s = o.AbsolutePosition, o.AbsoluteSize
				table.insert(list, { x0 = a.X, y0 = a.Y + dy, x1 = a.X + s.X, y1 = a.Y + dy + s.Y })
			end
		end
	end
	local gym = workspace:FindFirstChild("Gym")
	local halo = gym and gym:FindFirstChild("ArcHalo")
	local ring = halo and halo:FindFirstChild("Ring")
	if ring and ring:IsA("BasePart") then
		local p, on = camera:WorldToViewportPoint(ring.Position)
		if on and p.Z > 0 then
			local k = camera.ViewportSize.Y / (2 * p.Z * math.tan(math.rad(camera.FieldOfView) / 2))
			table.insert(list, { x0 = p.X - 8.4 * k, y0 = p.Y - 2.5 * k, x1 = p.X + 8.4 * k, y1 = p.Y + 2.5 * k, own = true })
		end
	end
	return list
end
local function labels()
	local camera = workspace.CurrentCamera
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not camera or not root then return end
	local list = {}
	local up = false
	for _, g in ipairs(seen) do
		if not g.Parent or not g.Enabled then
			bubbleSince[g] = nil
			continue
		end
		local x0, y0, x1, y1, pos = rect(g, camera)
		if BUBBLES[g.Name] then
			local text = ""
			for _, l in ipairs(g:GetDescendants()) do if l:IsA("TextLabel") then text ..= l.Text end end
			local since = bubbleSince[g]
			if not since or since.text ~= text then since = { text = text, at = os.clock() } bubbleSince[g] = since end
			local ok = pos ~= nil and (pos - root.Position).Magnitude <= 10 and os.clock() - since.at <= 3
			if not ok then hide(g, true) continue end
			if g.Name ~= "TrainerBubble" then up = true end
		end
		if x0 and pos then
			table.insert(list, { g = g, x0 = x0, y0 = y0, x1 = x1, y1 = y1, rank = (FIRST[g.Name] or 2) * 1000 + (pos - root.Position).Magnitude })
		end
	end
	table.sort(list, function(a, b) return a.rank < b.rank end)
	local kept = walls(camera)
	for _, item in ipairs(list) do
		local free = true
		local own = item.g:IsDescendantOf(player.Character)
		-- (a hidden one needs a little more room to come back, so nothing flickers)
		local pad = if hidden[item.g] then 8 else 1
		for _, other in ipairs(kept) do
			if other.own and not own then continue end
			if math.min(item.x1, other.x1) - math.max(item.x0, other.x0) > -pad and math.min(item.y1, other.y1) - math.max(item.y0, other.y0) > -pad then free = false break end
		end
		if free then table.insert(kept, item) end
		hide(item.g, not free)
	end
	bubbleUp = up
end

-- does the pill say this tutorial step? (else the step keeps its line in the band)
function GlowWalk.Knows(): boolean
	local ok, o = pcall(current)
	return ok and o ~= nil
end
function GlowWalk.Start()
	if GlowWalk.Running then return end
	GlowWalk.Running = true
	build()
	Layout.OnViewport(function() build() if order then paint(order) end end)
	-- (23 Dec, the panel's winner) two more tiles on the left: Auras (your auras in ITEMS) and Gifts (the daily rewards)
	local SideMenu = require(script.Parent.SideMenu)
	local auras, gifts = SideMenu.Add("Auras", "Auras"), SideMenu.Add("Gifts", "Gifts")
	SideMenu.SetLocked("Auras", true)
	gifts:SetShown(false)
	auras.Activated:Connect(function() UIBus.OpenInventory:Fire("Auras") end)
	gifts.Activated:Connect(function() -- (what waits first; nothing waiting = the daily rewards)
		if not UIBus.GiftsReady and UIBus.PresentReady and UIBus.OpenPresents then UIBus.OpenPresents() elseif UIBus.OpenGifts then UIBus.OpenGifts() end
	end)
	task.spawn(function()
		local up, dot = false, false
		while gui.Parent do
			local data = ClientData.Get()
			SideMenu.SetLocked("Auras", type(data) ~= "table" or UIBus.FeatureLocked("Inventory/Auras"))
			local show, ready = not UIBus.InQuietStart(), UIBus.GiftsReady == true or UIBus.PresentReady == true
			if show ~= up then up = show gifts:SetShown(show) end
			if ready ~= dot then dot = ready gifts:SetDot(ready) end
			task.wait(1)
		end
	end)
	local phone = Glow.Screen().phone
	task.spawn(function()
		while gui.Parent do
			-- (Studio's TestPhoneSize switches without a viewport change)
			if Glow.Screen().phone ~= phone then phone = Glow.Screen().phone build() end
			local ok, err = pcall(tick)
			if not ok and not GlowWalk.Warned then GlowWalk.Warned = true warn("[GlowWalk] " .. tostring(err)) end
			task.wait(0.15)
		end
	end)
	-- (a brand new bubble counts at once, not at the next one-second look around)
	for _, home in ipairs({ workspace, player.PlayerGui }) do
		home.DescendantAdded:Connect(function(g)
			if g:IsA("BillboardGui") then
				task.defer(function()
					if g.Parent and not table.find(seen, g) then table.insert(seen, g) end
					pcall(labels)
				end)
			end
		end)
	end
	task.spawn(function()
		local n = 0
		while gui.Parent do
			if n % 8 == 0 then collect() end
			n += 1
			local ok, err = pcall(labels)
			if not ok and not GlowWalk.LabelWarned then GlowWalk.LabelWarned = true warn("[GlowWalk labels] " .. tostring(err)) end
			task.wait(0.12)
		end
	end)
end
return GlowWalk
