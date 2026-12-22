--!nonstrict
-- StarterPlayerScripts.NKUI: reads ReplicatedStorage.NK.State and the player's attributes, draws every screen, sends Act.
-- Everything is redrawn from state about 10 times a second, so joining in the middle just works. The server decides; this only asks.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local TextChatService = game:GetService("TextChatService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local NK = ReplicatedStorage:WaitForChild("NK")
local Config = require(NK:WaitForChild("Config")) :: any
local State = NK:WaitForChild("State")
local HuntersFolder = State:WaitForChild("Hunters")
local Act = NK:WaitForChild("Act") :: RemoteEvent
local Bus = NK:WaitForChild("Bus") :: BindableEvent

local Kit = require(script:WaitForChild("Kit"))
local Hud = require(script:WaitForChild("Hud"))
local Cards = require(script:WaitForChild("Cards"))
local Marks = require(script:WaitForChild("Marks"))
local Place = require(script:WaitForChild("Place"))
local Popups = require(script:WaitForChild("Popups"))

for _, core in { Enum.CoreGuiType.PlayerList, Enum.CoreGuiType.Backpack, Enum.CoreGuiType.Health, Enum.CoreGuiType.EmotesMenu } do
	pcall(StarterGui.SetCoreGuiEnabled, StarterGui, core, false)
end
-- keep the PC chat window off the hearts
local chat = TextChatService:FindFirstChildOfClass("ChatWindowConfiguration")
if chat then
	chat.VerticalAlignment = Enum.VerticalAlignment.Bottom
	chat.HeightScale = 0.5
end

local gui = Kit.make("ScreenGui", playerGui, {
	Name = "NKHud", ResetOnSpawn = false, DisplayOrder = 10, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
})
local root, resize = Kit.stage(gui)
resize(gui.AbsoluteSize)
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
	resize(gui.AbsoluteSize)
end)

-- STATE
local selected: number? = nil -- id of the placed Hunter whose card is open
local selectedFar = 0 -- the card closes when the player gets further away than this
local skipSent, againSent, pendingUntil = false, false, 0
local lastAsked: any = nil
local enemies, bossOpen = 0, false
local freeRun = -1 -- the run in which the free Scout was already offered
local hinted = false -- the one hint about shaking bushes
-- teaching arrows, each once per visit
local learned = { flare = false, upgrade = false }
local BOO_REACH = Config.FindRange + Config.FindSlack - 1 -- BOO! shows from here; inside FindRange it goes by itself
local CARD_AWAY = 60

local hud, cards, marks, result, arrow, place
local refresh: () -> ()

local function attr(name: string, default: any): any
	local v = State:GetAttribute(name)
	return if v == nil then default else v
end
local function now(): number
	return workspace:GetServerTimeNow()
end
local function building(): boolean
	local p = attr("Phase", "Waiting")
	return p == "Break" or p == "Wave"
end
local function myRoot(): BasePart?
	local character = player.Character
	return character and character:FindFirstChild("HumanoidRootPart") :: any
end
local function hunter(id: number?): any
	local h = id and HuntersFolder:FindFirstChild(tostring(id))
	if not h or not h:GetAttribute("Kind") then
		return nil
	end
	local owner = h:GetAttribute("OwnerId")
	local who = Players:GetPlayerByUserId(owner or 0)
	return {
		Kind = h:GetAttribute("Kind"), Level = h:GetAttribute("Level") or 1, Spent = h:GetAttribute("Spent") or 0, Pos = h:GetAttribute("Pos"),
		-- a Hunter whose owner left belongs to everybody
		Mine = owner == player.UserId or who == nil, Owner = who and who.DisplayName or "Friend",
	}
end
local function coins(): number
	return player:GetAttribute("Coins") or 0
end
local function freeScout(): boolean
	return player:GetAttribute("FreeScout") == true
end
local function mode(): string
	local input = UserInputService.PreferredInput
	return if input == Enum.PreferredInput.Gamepad then "pad" elseif input == Enum.PreferredInput.Touch then "touch" else "mouse"
end
local function placed(): { any }
	local list = {}
	for _, h in HuntersFolder:GetChildren() do
		local pos = h:GetAttribute("Pos")
		if pos then
			table.insert(list, { id = tonumber(h.Name), pos = pos })
		end
	end
	return list
end
-- one of our buttons or cards, or Roblox's jump button, is at this screen position
local function blocked(at: Vector2): boolean
	local pad = playerGui:FindFirstChild("TouchGui")
	for _, o in playerGui:GetGuiObjectsAtPosition(at.X, at.Y) do
		-- Roblox's invisible thumbstick covers the left of the screen: a short tap there is still a tap on the ground
		if pad and o:IsDescendantOf(pad) then
			if o.Name == "JumpButton" then
				return true
			end
		elseif o:IsA("GuiButton") or (o.Active and o:IsDescendantOf(gui)) then
			return true
		end
	end
	return false
end

local function ask(button: any, ...)
	lastAsked = button
	Act:FireServer(...)
end
local function refuse(button: any, why: string)
	Kit.wobble(button and button.root)
	Bus:Fire("Deny")
	hud.toast(why)
end

local function choose(id: number?)
	local h = hunter(id)
	selected = h and id or nil
	local me = myRoot()
	selectedFar = math.max(CARD_AWAY, h and me and (h.Pos - me.Position).Magnitude + 15 or 0)
	Bus:Fire("Select", selected, nil)
	refresh()
	if mode() == "pad" then
		GuiService.SelectedObject = h and cards.upgradeButton.root or nil
	end
end

-- ACTIONS
local function stopPlacing()
	if place.kind then
		place.close()
		refresh()
	end
end
local function pick(kind: string)
	local b = cards.buttons[kind]
	if not building() or not b.root.Visible then
		return
	end
	if place.kind == kind then
		stopPlacing()
		return
	end
	local all, mine = 0, 0
	for _, h in HuntersFolder:GetChildren() do
		all += 1
		mine += if h:GetAttribute("OwnerId") == player.UserId then 1 else 0
	end
	if all >= Config.HunterCap or mine >= math.ceil(Config.HunterCap / math.max(1, #Players:GetPlayers())) then
		refuse(b, "Enough Hunters! Upgrade them!")
	elseif b.short > 0 then
		refuse(b, "Need more coins!")
	else
		if selected then
			choose(nil)
		end
		place.open(kind, false)
		refresh()
	end
end
local function placeNow()
	local kind = place.kind
	if not kind or os.clock() < pendingUntil then
		return
	end
	if not place.spot then
		refuse(cards.placeButton, "No room here!")
	elseif cards.buttons[kind].short > 0 then
		refuse(cards.placeButton, "Need more coins!")
	else
		pendingUntil = os.clock() + 0.6
		ask(cards.placeButton, "Place", place.spot, kind)
	end
end
local function upgrade()
	local b = cards.upgradeButton
	local h = hunter(selected)
	if not h or os.clock() < pendingUntil then
		return
	end
	if not Config.Hunters[h.Kind].Up[h.Level] then
		refuse(b, "Already max!")
	elseif b.short > 0 then
		refuse(b, "Need more coins!")
	else
		pendingUntil = os.clock() + 0.3
		ask(b, "Upgrade", selected)
	end
end
local function sell()
	if selected and os.clock() >= pendingUntil then
		pendingUntil = os.clock() + 0.6
		ask(cards.sellButton, "Sell", selected)
	end
end
local function flare()
	if attr("Phase", "") ~= "Wave" then
		refuse(hud.flareButton, "Wait for monsters!")
	elseif (player:GetAttribute("FlareReadyAt") or 0) > now() then
		refuse(hud.flareButton, "Not ready yet!")
	else
		ask(hud.flareButton, "Flare")
	end
end
local function skip()
	if not skipSent and hud.skipButton.root.Visible then
		skipSent = true
		ask(hud.skipButton, "Skip")
		refresh()
	end
end
local function again()
	if attr("Phase", "") == "Result" and not againSent then
		againSent = true
		ask(result.button, "Again")
		refresh()
		-- the vote never arrived: let them tap again
		task.delay(3, function()
			if attr("AgainVotes", 0) == 0 then
				againSent = false
			end
		end)
	end
end

-- SHAKING THINGS: the boss's tree first, then the bushes. { what = "Tree" | "Bush", n, pos }
local targets = {}
local function readTargets()
	table.clear(targets)
	if attr("Phase", "") ~= "Wave" then
		return
	end
	local tree = attr("Hiding", false) and Config.Trees[attr("HintTree", 0)]
	if tree then
		table.insert(targets, { what = "Tree", n = attr("HintTree", 0), pos = tree })
	end
	for slot = 1, 2 do
		local n = attr("Sneak" .. slot, 0)
		if Config.Bushes[n] then
			table.insert(targets, { what = "Bush", n = n, pos = Config.Bushes[n] })
		end
	end
end
local booAt = 0
-- button = what the player tapped, nil when walking into it did it
local function boo(t: any, button: any)
	if os.clock() < booAt then
		return
	end
	if t.away and t.away <= BOO_REACH then
		booAt = os.clock() + (button and 0.4 or 1)
		ask(button, t.what, t.n)
	elseif button then
		Kit.wobble(button.root)
		hud.toast("Run there!", Kit.C.Orange)
	end
end

-- the switches live on the player for this visit; NKWorld.Sounds listens to the same two attributes
local function flip(name: string)
	player:SetAttribute(name, player:GetAttribute(name) ~= true)
end
hud = Hud.new(root, {
	flare = flare, skip = skip,
	music = function()
		flip("MusicOff")
	end,
	sound = function()
		flip("SoundOff")
	end,
})
cards = Cards.new(root, Config, { pick = pick, place = placeNow, cancel = stopPlacing, upgrade = upgrade, sell = sell })
result = Popups.result(root, Config.Hours, again)
arrow = Popups.arrow(root)
marks = Marks.new(root, boo)
place = Place.new(Config, Bus, {
	root = myRoot, mode = mode, blocked = blocked, list = placed,
	others = function()
		local list = {}
		for _, h in placed() do
			table.insert(list, h.pos)
		end
		return list
	end,
})
Place.taps(blocked, function(at, touch)
	if not building() then
		return
	end
	if not place.kind then
		local id = place.hunterAt(at, touch)
		if id or selected then
			choose(if id ~= selected then id else nil)
		end
	elseif not touch then
		place.aim(at, false)
		placeNow()
	elseif place.onGhost(at) then
		placeNow()
	else
		place.aim(at, true)
	end
end)

-- a new kind of monster is announced in the Break before it first comes
local WARN = { Zip = "Fast ones next!", Chonk = "Big ones next!", Boss = "BOSS next!" }
local warnNight, warnings = 0, {}
local function warning(night: number, wave: number): string?
	if warnNight ~= night then
		warnNight, warnings = night, {}
		local seen = {}
		for n, w in Config.forNight(night).Waves do
			for _, g in w do
				if not seen[g[1]] then
					seen[g[1]] = true
					warnings[n] = warnings[n] or WARN[g[1]]
				end
			end
		end
	end
	return warnings[wave]
end

-- the Hunter that opens on this night, for the result card
local function opens(night: number): any
	for _, kind in Config.HunterOrder do
		if Config.Hunters[kind].Night == night then
			return { Kind = kind, Name = Config.Hunters[kind].Name, Color = Config.Hunters[kind].Color }
		end
	end
	return nil
end

-- FLARE and BOO! sit over Roblox's jump button on touch, in the corner otherwise
local function layout(scale: number)
	local up = 12
	if mode() == "touch" then
		local view = workspace.CurrentCamera.ViewportSize
		-- the default jump button: its top edge is 90 px from the bottom on phones, 210 on tablets
		local top = if math.min(view.X, view.Y) <= 500 then 90 else 210
		local touchGui = playerGui:FindFirstChild("TouchGui")
		local jump = touchGui and touchGui:FindFirstChild("JumpButton", true)
		if jump and jump.AbsoluteSize.Y > 0 then
			top = math.clamp(gui.AbsolutePosition.Y + gui.AbsoluteSize.Y - jump.AbsolutePosition.Y, 60, 260)
		end
		up = top / scale + 10
	end
	hud.layout(up)
	marks.layout(math.max(up, 112))
end

local resultAt, waveAt = 0, -10
local shot = false -- a short camera shot runs: only hearts, coins and the message stay
Bus.Event:Connect(function(what, on)
	if what == "Shot" then
		shot = on == true
	end
end)
function refresh()
	local phase, wave, t = attr("Phase", "Waiting"), attr("Wave", 0), now()
	local bossMax, hiding = attr("BossMax", 0), attr("Hiding", false)
	local left = math.max(0, math.ceil(attr("PhaseEnds", 0) - t))
	local timed = attr("PhaseEnds", 0) > 0
	local my, free, input = coins(), freeScout(), mode()
	local scale = root:FindFirstChildOfClass("UIScale").Scale

	hud.hearts(attr("BaseHP", Config.BaseHP))
	hud.coins(my)
	hud.mutes(player:GetAttribute("MusicOff") == true, player:GetAttribute("SoundOff") == true)
	hud.hour(`{Config.Hours[math.clamp(wave, 1, #Config.Hours)]}  {math.max(wave, 1)}/{#Config.Hours}`)

	-- top centre
	local goal = if phase == "Peek" then Config.nightName(attr("Night", 1)) elseif phase == "Waiting" then "Get ready!" else nil
	if phase == "Break" then
		goal = if free then "Place your Hunter!" elseif wave == 0 and not timed then "Place a Hunter!" elseif timed then `{warning(attr("Night", 1), wave + 1) or "Get ready!"} {left}` else "Get ready!"
	elseif phase == "Wave" then
		-- the Break is short, so the warning stays up for the first 2 seconds of the wave
		local warn = if os.clock() - waveAt < 2 then warning(attr("Night", 1), wave) else nil
		goal = if hiding then `Find the shaking tree! {math.max(0, math.ceil(attr("HideUntil", 0) - t))}`
			elseif free then "Place your Hunter!" elseif warn then (string.gsub(warn, " next!", "!")) elseif bossMax > 0 then "Beat the boss!" else "Stop the monsters!"
	end
	-- in a fight the line is only news for three seconds
	if shot or (phase == "Wave" and not hiding and not free and os.clock() - waveAt > 3) then
		goal = nil
	end
	hud.top(GuiService.TopbarInset.Height / scale)
	hud.goal(goal)
	hud.boss(if phase == "Wave" and bossMax > 0 and attr("BossHP", 0) > 0 then attr("BossHP", 0) / bossMax else nil)
	layout(scale)

	-- buttons
	local fight = phase == "Wave"
	local burning = attr("FlareUntil", 0) > t
	local cool = math.max(0, (player:GetAttribute("FlareReadyAt") or 0) - t)
	local matters = fight and cool <= 0 and not burning and (bossOpen or enemies >= 5)
	hud.flare(building() and not shot, cool, Config.FlareCooldown, burning, fight, matters)
	hud.key(if input == "mouse" then "F" elseif input == "pad" then "X" else nil)
	marks.key(if input == "mouse" then "E" elseif input == "pad" then "L2" else nil)
	local skipText = if phase == "Peek" then "SKIP" elseif phase == "Break" and not free and (wave > 0 or timed) then "START NOW" else nil
	if skipText and skipSent then
		skipText = "WAITING..."
	elseif skipText and input == "pad" then
		skipText ..= " (Y)"
	end
	hud.skip(skipText, skipSent)

	-- shaking bushes and trees
	readTargets()
	if #targets > 0 and not hinted then
		hinted = true
		hud.toast("It shakes! Run and touch it!", Kit.C.Orange, 4)
	end

	-- cards
	if building() then
		if free and freeRun ~= attr("RunId", 0) then
			freeRun = attr("RunId", 0)
			place.open("Scout", true)
		end
	elseif place.kind then
		place.close()
	end
	local h, me = hunter(selected), myRoot()
	if selected and (not h or not building() or (me and (h.Pos - me.Position).Magnitude > selectedFar)) then
		choose(nil)
		return
	end
	if h then
		cards.setHunter(h, my)
	end
	cards.setBuy(my, free, attr("Night", 1), place.kind, input == "mouse")
	-- touch: PLACE and X take the place of the cards, so the middle of a small screen stays free
	local low = input == "touch" and place.kind ~= nil
	cards.show(if shot then nil elseif h then "hunter" elseif building() and not low then "buy" else nil)
	cards.low(low)
	cards.placing(place.kind ~= nil, place.spot ~= nil and (not place.kind or cards.buttons[place.kind].short <= 0))
	cards.placeButton.label.Text = if input == "pad" then "PLACE (R2)" else "PLACE"

	-- let the boss fall and the sun rise before the card covers them
	local show = phase == "Result" and (attr("Result", "") ~= "Win" or os.clock() - resultAt > 2.2)
	result.set(if show then {
		Need = math.max(0, math.ceil((Config.StarHearts or { 0.5, 0.9 })[2] * attr("BaseMax", 20)) - attr("BaseHP", 0)),
		Win = attr("Result", "") == "Win", Stars = attr("Stars", 0), Wave = wave, Night = attr("Night", 1), Next = Config.nightName(attr("Night", 1) + 1), New = opens(attr("Night", 1) + 1), Tip = Config.Tips[attr("Tip", "")] or Config.Tips.Upgrade, Voted = againSent, Votes = attr("AgainVotes", 0), Players = #Players:GetPlayers(),
	} else nil)
end

-- TEACHING without words: at most one arrow, never next to the one for a shaking bush
local function guiSpot(o: GuiObject): Vector2
	local k = root:FindFirstChildOfClass("UIScale").Scale
	return (o.AbsolutePosition - root.AbsolutePosition + Vector2.new(o.AbsoluteSize.X / 2, 0)) / k
end
local function worldSpot(pos: Vector3): Vector2?
	local at = place.screen(pos)
	return if at then (at - root.AbsolutePosition) / root:FindFirstChildOfClass("UIScale").Scale else nil
end
local function teach(): Vector2?
	if not building() or marks.edgeOn or marks.near then
		return nil
	end
	if freeScout() then
		if not place.kind then
			return guiSpot(cards.buttons.Scout.root)
		end
		-- a mouse clicks the ground; a thumb or a gamepad uses PLACE, the ghost already stands there
		return (place.first and mode() == "mouse" and worldSpot(Config.FirstSpot + Vector3.yAxis * 7)) or guiSpot(cards.placeButton.root)
	end
	if place.kind or #targets > 0 then
		return nil
	end
	if not learned.upgrade then
		if selected then
			local h = hunter(selected)
			return if h and Config.Hunters[h.Kind].Up[h.Level] and cards.upgradeButton.short <= 0 then guiSpot(cards.upgradeButton.root) else nil
		end
		for _, p in placed() do
			local h = hunter(p.id)
			local cost = h and h.Mine and Config.Hunters[h.Kind].Up[h.Level]
			local at = cost and coins() >= cost and worldSpot(p.pos + Vector3.yAxis * 7)
			if at then
				return at
			end
		end
	end
	local cooling = (player:GetAttribute("FlareReadyAt") or 0) > now()
	if not learned.flare and attr("Phase", "") == "Wave" and attr("Wave", 0) >= 2 and enemies >= 3 and not cooling then
		return guiSpot(hud.flareButton.root)
	end
	return nil
end

-- EVENTS
local DENY = {
	early = "Keep your first Hunter!", many = "Leave room for friends!", coins = "Need more coins!", owner = "Not your Hunter!", spot = "No room here!",
	night = "Comes on a later night!", cooldown = "Not ready yet!", max = "Already max!", far = "Go closer!",
}
NK:WaitForChild("Fx").OnClientEvent:Connect(function(list)
	if type(list) ~= "table" then
		return
	end
	for _, e in list do
		if e.t == "deny" then
			pendingUntil = 0
			if lastAsked == hud.skipButton then
				skipSent = false
			elseif lastAsked == result.button then
				againSent = false
			end
			if e.why == "far" then
				booAt = os.clock() + 0.15 -- the server sees us a moment late: ask again at once
			end
			-- walking past a bush asks by itself: "too far" is no news then
			if e.why ~= "far" or lastAsked then
				Kit.wobble(lastAsked and lastAsked.root)
				hud.toast(DENY[e.why] or "Not right now!") -- NKWorld plays the sound of this event
			end
			refresh()
		elseif e.t == "boo" or e.t == "tree" then
			local who = Players:GetPlayerByUserId(e.by or 0)
			local name = if e.by == player.UserId or not who then "BOO!" else `{who.DisplayName}: BOO!`
			hud.toast(if e.coins then `{name} +{e.coins} coins` elseif e.t == "tree" then `{name} He is dizzy!` else name, Kit.C.Green)
		end
	end
end)
NK:WaitForChild("Snap").OnClientEvent:Connect(function(b)
	if typeof(b) ~= "buffer" or buffer.len(b) < 5 then
		return
	end
	enemies = buffer.readu8(b, 4)
	bossOpen = false
	for i = 0, enemies - 1 do
		local at = 5 + i * 7
		if at + 7 <= buffer.len(b) and Config.KindOrder[buffer.readu8(b, at + 2)] == "Boss" then
			bossOpen = bit32.btest(buffer.readu8(b, at + 6), 2)
		end
	end
end)

local lastPhase = ""
local function onPhase()
	skipSent, againSent = false, false
	local phase = attr("Phase", "Waiting")
	if phase == "Result" then
		resultAt = os.clock()
	elseif phase == "Wave" then
		waveAt = os.clock()
	elseif lastPhase == "Wave" and phase == "Break" then
		hud.toast(`Wave clear! +{Config.WaveBonus} coins`, Kit.C.Green)
	end
	lastPhase = phase
	if phase ~= "Wave" then
		enemies, bossOpen = 0, false
	end
	-- the thumbstick is always there, only not over the result card
	GuiService.TouchControlsEnabled = phase ~= "Result"
	refresh()
	if mode() == "pad" then
		GuiService.SelectedObject = if phase == "Result" then result.button.root else nil
	end
end
State:GetAttributeChangedSignal("Phase"):Connect(onPhase)
State:GetAttributeChangedSignal("RunId"):Connect(onPhase)

local function watchHunter(h: Instance)
	h.AttributeChanged:Connect(function()
		if h:GetAttribute("OwnerId") == player.UserId and (h:GetAttribute("Level") or 1) > 1 then
			learned.upgrade = true
		end
		refresh()
	end)
end
for _, h in HuntersFolder:GetChildren() do
	watchHunter(h)
end
HuntersFolder.ChildAdded:Connect(function(h)
	watchHunter(h)
	-- it stands: put the card away so the field is clear again
	if h:GetAttribute("OwnerId") == player.UserId and h:GetAttribute("Kind") == place.kind then
		pendingUntil = 0
		place.close()
	end
	refresh()
end)
HuntersFolder.ChildRemoved:Connect(function()
	refresh()
end)
player.AttributeChanged:Connect(function(name)
	if name == "FlareReadyAt" and (player:GetAttribute("FlareReadyAt") or 0) > now() then
		learned.flare = true
	end
	refresh()
end)

-- INPUT (Input Action System)
local context = Kit.make("InputContext", nil, { Name = "NKUIContext", Priority = 2000 })
local function action(name: string, keys: { Enum.KeyCode }, run: () -> ())
	local a = Kit.make("InputAction", context, { Name = name, Type = Enum.InputActionType.Bool })
	for _, k in keys do
		Kit.make("InputBinding", a, { Name = k.Name, KeyCode = k })
	end
	a.Pressed:Connect(run)
end
local K = Enum.KeyCode
action("Flare", { K.F, K.ButtonX }, function()
	if building() then
		flare()
	end
end)
action("Boo", { K.E, K.ButtonL2 }, function()
	if marks.near then
		boo(marks.near, marks.booButton)
	end
end)
action("SkipPhase", { K.ButtonY }, skip)
action("Close", { K.Q, K.Escape, K.ButtonB }, function()
	if place.kind then
		stopPlacing()
	elseif selected then
		choose(nil)
	end
end)
for i, key in { K.One, K.Two, K.Three, K.Four } do
	action("Card" .. i, { key }, function()
		if Config.HunterOrder[i] then
			pick(Config.HunterOrder[i])
		end
	end)
end
-- gamepad: R1 and L1 go through the cards, R2 places, up on the D-pad opens the nearest Hunter
local function step(by: number)
	local open = {}
	for _, kind in Config.HunterOrder do
		if cards.buttons[kind].root.Visible and cards.buttons[kind].short <= 0 then
			table.insert(open, kind)
		end
	end
	local at = table.find(open, place.kind)
	local kind = open[if at then (at - 1 + by) % #open + 1 elseif by > 0 then 1 else #open]
	if kind and kind ~= place.kind then
		pick(kind)
	elseif not kind then
		refuse(nil, "Need more coins!")
	end
end
action("NextCard", { K.ButtonR1 }, function()
	step(1)
end)
action("LastCard", { K.ButtonL1 }, function()
	step(-1)
end)
action("Place", { K.ButtonR2 }, placeNow)
action("OpenHunter", { K.DPadUp }, function()
	local me = myRoot()
	if selected or place.kind or not me or not building() then
		return
	end
	local best, id = CARD_AWAY, nil
	for _, h in placed() do
		local d = (h.pos - me.Position).Magnitude
		if d < best then
			best, id = d, h.id
		end
	end
	if id then
		choose(id)
	end
end)
context.Parent = ReplicatedStorage

UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(function()
	if mode() ~= "pad" then
		GuiService.SelectedObject = nil
	elseif attr("Phase", "") == "Result" then
		GuiService.SelectedObject = result.button.root
	end
	refresh()
end)

onPhase()
local acc = 0
RunService.RenderStepped:Connect(function(dt)
	acc += dt
	if acc >= 0.1 then
		acc = 0
		refresh()
	end
	place.step(dt)
	local me = myRoot()
	marks.follow(if shot then {} else targets, me and me.Position, BOO_REACH, hud.topEnd())
	-- touching it is enough
	if marks.near and marks.near.away <= Config.FindRange then
		boo(marks.near, nil)
	end
	arrow.set(teach())
end)
