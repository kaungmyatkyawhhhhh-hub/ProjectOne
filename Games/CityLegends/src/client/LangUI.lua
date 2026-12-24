--[[
	LangUI (client, 19 Nov 2026, the Burmese language option; vault "City Legends/2026-11-19 Burmese language.md").
	Every TextLabel / TextButton in PlayerGui (and the BillboardGuis over players' heads: job tags) shows
	its text in the player's language: the screens keep building English, this runs each text through
	Strings.tr as it is set, and again for all of them when the language changes (live switch).
	The English text stays on the label as attribute "En" (code that reads a label's text back must use
	it: UI's gearbox / sound toggles). Burmese runs taller and longer: a translated one-line label gets
	TextScaled with its English TextSize as the cap, so it shrinks to fit and never clips.
	Not translated: TextBoxes (player input), RichText labels, SurfaceGuis in the world (car clusters).
	24 Dec: also the prompts at doors, desks and cars (ProximityPrompt words) while they are on screen, and
	on a phone the lines that name a keyboard key (Strings' ".touch" entries), in English too.
]]

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Strings = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Strings"))
local Pack = require(script.Parent:WaitForChild("PackKit"))

local LangUI = {}

local tracked: { [Instance]: boolean } = setmetatable({}, { __mode = "k" }) :: any
local setting: { [Instance]: boolean } = setmetatable({}, { __mode = "k" }) :: any -- our own Text writes
local FIT = "LangFit" -- our UITextSizeConstraint

local function unfit(l: any)
	local c = l:FindFirstChild(FIT)
	if c then
		l.TextScaled = l:GetAttribute("LangScaled") == true
		c:Destroy()
	end
	local ts = l:GetAttribute("LangSize")
	if ts then
		l.TextSize = ts
		l:SetAttribute("LangSize", nil)
	end
end

-- a label that sizes itself to its text (AutomaticSize) inside a fixed box: step its TextSize down
-- until it ends inside the box (the box was sized for the English word)
local function shrinkAuto(l: any)
	task.defer(function()
		local box = l.Parent
		while box and box:IsA("GuiObject") and box.AutomaticSize ~= Enum.AutomaticSize.None do
			box = box.Parent
		end
		if not (box and box:IsA("GuiObject")) then
			return
		end
		l:SetAttribute("LangSize", l:GetAttribute("LangSize") or l.TextSize)
		for _ = 1, 14 do
			local over = (l.AbsolutePosition.X + l.AbsoluteSize.X) - (box.AbsolutePosition.X + box.AbsoluteSize.X - 4)
			if over <= 0 or l.TextSize <= 9 or Strings.lang() ~= "my" then
				break
			end
			l.TextSize -= 1
			task.wait()
		end
	end)
end

-- one-line label: Myanmar letters look smaller than Latin at the same size and need more height than
-- the box has, so TextScaled made them tiny. Instead: the English size (x1.15 for small labels), stepped
-- down only while the line is wider than its box (marks may reach a little above / below the box)
local function fitLine(l: any, tries: number)
	if l.AbsoluteSize.X < 2 then
		if tries < 3 then
			task.delay(0.05, fitLine, l, tries + 1)
		end
		return
	end
	if Strings.lang() ~= "my" or not l:GetAttribute("En") then
		return
	end
	local base = l:GetAttribute("LangSize") or l.TextSize
	l:SetAttribute("LangSize", base)
	local size = math.ceil(base * (if base <= 12 then 1.15 else 1))
	l.TextSize = size
	while size > 9 and l.TextBounds.X > l.AbsoluteSize.X - 2 do
		size -= 1
		l.TextSize = size
	end
end

-- Burmese fitting: one-line labels by width (fitLine), wrapped ones shrink to their box (TextScaled
-- capped at the English size), self-sizing ones inside a fixed box (shrinkAuto); never under 9 px
local function fit(l: any)
	if l:FindFirstChild(FIT) or l.TextScaled then
		return
	end
	if l.AutomaticSize == Enum.AutomaticSize.Y and l.TextWrapped then
		return -- (it grows down with its words: nothing to fit. 24 Dec: shrunk, the job cards' pay came out at 9 px)
	end
	if l.AutomaticSize ~= Enum.AutomaticSize.None then
		shrinkAuto(l)
		return
	end
	if not l.TextWrapped then
		fitLine(l, 0)
		return
	end
	l:SetAttribute("LangScaled", l.TextScaled)
	local c = Instance.new("UITextSizeConstraint")
	c.Name = FIT
	-- (a small label in a button-sized box may grow a little; paragraphs keep the English size. 24 Dec: in screen px,
	-- or paragraphs came out a third too small on phones)
	local size = l.TextSize * (if l.TextSize <= 12 then 1.15 else 1)
	c.MinTextSize = 9
	c.Parent = l
	l.TextScaled = true
	local link: RBXScriptConnection
	local function set()
		if c.Parent then
			c.MaxTextSize = math.clamp(math.ceil(Pack.scaledSize(l, size)), 9, 100)
		else
			link:Disconnect()
		end
	end
	link = l:GetPropertyChangedSignal("AbsoluteSize"):Connect(set)
	set()
end

local function apply(l: any)
	if l.RichText then
		return
	end
	local en = l:GetAttribute("En") or l.Text
	local t = Strings.tr(en)
	if t ~= l.Text then
		setting[l] = true
		l.Text = t
		setting[l] = nil
	end
	if t ~= en then
		l:SetAttribute("En", en)
		if Strings.lang() == "my" then
			fit(l)
		else
			unfit(l) -- (a phone's own English line)
		end
	else
		l:SetAttribute("En", nil)
		unfit(l)
	end
end

local function track(d: Instance)
	-- (NoLang: PackKit.skin's copy of a button's words; the button itself is translated)
	if tracked[d] or not (d:IsA("TextLabel") or d:IsA("TextButton")) or d:GetAttribute("NoLang") then
		return
	end
	tracked[d] = true
	d:GetPropertyChangedSignal("Text"):Connect(function()
		if setting[d] then
			return
		end
		-- the screen set new text (English, or Burmese from Strings.get): that is the source now
		d:SetAttribute("En", nil)
		apply(d)
	end)
	apply(d)
end

-- the words on a prompt (the tap / E bubble at a door, a desk, a car): in the player's language while it is on
-- screen, back to English a moment after it goes (the game's own code reads and sets the English ones)
local WORDS = { "ActionText", "ObjectText" }
type Shown = { en: { [string]: string }, ours: { [string]: string }, turn: number, conns: { RBXScriptConnection } }
local shown: { [Instance]: Shown } = {}

local function sayPrompt(p: any, s: Shown)
	for _, k in WORDS do
		local now = p[k]
		if now ~= s.ours[k] then
			s.en[k] = now -- (new words from the game)
		end
		local t = Strings.tr(s.en[k])
		s.ours[k] = t
		if t ~= now then
			p[k] = t
		end
	end
end

local function promptShown(p: any)
	local s = shown[p]
	if s then
		s.turn += 1
	else
		local new: Shown = { en = {}, ours = {}, turn = 0, conns = {} }
		shown[p] = new
		for _, k in WORDS do
			table.insert(new.conns, p:GetPropertyChangedSignal(k):Connect(function()
				sayPrompt(p, new)
			end))
		end
		s = new
	end
	sayPrompt(p, s)
end

local function promptHidden(p: any)
	local s = shown[p]
	if not s then
		return
	end
	s.turn += 1
	local turn = s.turn
	task.delay(0.6, function() -- (after its fade-out, or the English words flash up)
		if shown[p] ~= s or s.turn ~= turn then
			return
		end
		shown[p] = nil
		for _, c in s.conns do
			c:Disconnect()
		end
		for _, k in WORDS do
			if p[k] == s.ours[k] then
				p[k] = s.en[k]
			end
		end
	end)
end

-- the text a label shows in English (for code that compares a label's text)
function LangUI.en(l: Instance): string
	return (l:GetAttribute("En") or (l :: any).Text) :: string
end

function LangUI.init()
	local player = Players.LocalPlayer
	local pg = player:WaitForChild("PlayerGui")
	for _, d in pg:GetDescendants() do
		track(d)
	end
	pg.DescendantAdded:Connect(track)
	-- job tags over heads (BillboardGuis on characters)
	local function watchChar(c: Model)
		c.DescendantAdded:Connect(function(d)
			if d:IsA("TextLabel") and d:FindFirstAncestorWhichIsA("BillboardGui") then
				track(d)
			end
		end)
		for _, d in c:GetDescendants() do
			if d:IsA("TextLabel") and d:FindFirstAncestorWhichIsA("BillboardGui") then
				track(d)
			end
		end
	end
	local function watchPlayer(p: Player)
		if p.Character then
			watchChar(p.Character)
		end
		p.CharacterAdded:Connect(watchChar)
	end
	for _, p in Players:GetPlayers() do
		watchPlayer(p)
	end
	Players.PlayerAdded:Connect(watchPlayer)
	-- (25 Dec) signs that float in the world (delivery, race, drop-off): their label wears the tag "LangText"
	CollectionService:GetInstanceAddedSignal("LangText"):Connect(track)
	for _, d in CollectionService:GetTagged("LangText") do
		track(d)
	end
	ProximityPromptService.PromptShown:Connect(promptShown)
	ProximityPromptService.PromptHidden:Connect(promptHidden)
	-- Studio test hook: player attribute TestLang = "en" / "my" / "auto" switches live
	player:GetAttributeChangedSignal("TestLang"):Connect(function()
		Strings.setLang(tostring(player:GetAttribute("TestLang") or "auto"))
	end)
	Strings.Changed.Event:Connect(function()
		for l in tracked do
			if l.Parent then
				apply(l)
			end
		end
		for p, s in shown do
			sayPrompt(p, s)
		end
	end)
end

return LangUI
