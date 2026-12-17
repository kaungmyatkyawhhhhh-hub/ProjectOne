-- StoryClient (storyline, 1 Nov; Config/Story, StoryService decides): what the player sees and hears of the bullies.
--   * VOICES: every line is read by Roblox text to speech on this device (AudioTextToSpeech, one voice per speaker,
--     like Shared/VFX/TrainerStories) and ALWAYS shown as a caption (speaker + words) and a bubble over the speaker
--   * FIRST WORDS ("meet"): near a bully for the first time he talks to you; Benny walks up to a new player at the start
--     (StoryService "Approach"). Never takes the camera (owner, 1 Nov: "while the player can still move").
--   * CALL-OUT: once you meet his old requirement, a SHORT shot (Story.SceneMax, 5 s; a tap skips it) of him saying
--     "beat me", then the chapter toast and a BEAT <NAME> marker over him until he's beaten
--   * his CARD (the "Arm Wrestle" prompt): your strength vs his, what's at stake, ARM WRESTLE / LATER (the Rival card's kit)
--   * RESULT: lose -> his taunt + "train and rematch"; first win -> his defeat line, then the CLIFFHANGER shot (5 s max,
--     skippable: the next bully, or Coach Dex), then the gym's own reveal (GuideClient's gym guide)
--   * Dante's old squat challenge (RivalPrompt) stays hidden until his story match is won
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local SoundService = game:GetService("SoundService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Story = require(Shared.Config.Story)
local Theme = require(Shared.UI.Theme)
local Kit = require(Shared.UI.Kit)
local Icons = require(Shared.UI.Icons)
local UIBus = require(Shared.UI.UIBus)
local UIFonts = require(Shared.UI.UIFonts)
local Notify = require(Shared.UI.Notify)
local ResultCard = require(Shared.UI.ResultCard) -- (10 Nov: the DEFEATED card)
-- (16 Dec, boss-win-feel) the win moment on you (sized by boss) and the LOADLINE result card shared with the arm wrestle
local okWin, WinMoment = pcall(require, Shared.VFX.WinMoment)
local okArmFX, ArmFX = pcall(require, Shared.VFX.ArmFX)
-- (16 Dec, owner: "His proximityprompt is showing from very far away") boss prompts: 8 studs, machines win, hidden while
-- he's locked and the tutorial runs
local PromptGate = require(Shared.UI.NpcPromptGate)
local lockedNow = {} -- [bully id] = true while he's locked for you
local Audio = require(Shared.Audio)
local ClientData = require(Shared.ClientData)
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

local remote = Remotes:WaitForChild("Story", 60) :: RemoteEvent
if not remote then return end -- (StoryService didn't start)

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local New, Colors = Theme.New, Theme.Colors
local Vertical, Horizontal = Enum.FillDirection.Vertical, Enum.FillDirection.Horizontal
local GOLD_HEX = "#F6C75A"

local function data() return ClientData.Get() end

-- your own bullies on this screen (YOUR OWN BULLIES, below): [id] = { model, table, home, tracks, prompt }
local mine = {}
local pendingWrestle: string? = nil -- (the bully whose ARM WRESTLE you pressed, until the server starts the match)

-- the speaker's model: your own copy of a bully, or Coach Dex (the town's); nil when there's none
-- (14 Dec replan) the bosses roam the main gym as regulars (server models, attribute BossRoam). Your own copy of a boss
-- stands at the ONE STAGE only while he's your next fight or in a scene / match; the roaming one is hidden on this screen
-- meanwhile, so he's never there twice.
local function roamerOf(id: string): Model?
	local npcs = Workspace:FindFirstChild("NPCs")
	for _, m in ipairs(npcs and npcs:GetChildren() or {}) do
		if m:GetAttribute("BossRoam") == id then return m end
	end
	return nil
end
local roamerHidden = {} -- [id] = { [part] = old LocalTransparencyModifier }
local function setRoamerHidden(id: string, hidden: boolean)
	local r = roamerOf(id)
	local saved = roamerHidden[id]
	if hidden then
		if not r then return end
		saved = saved or {}
		roamerHidden[id] = saved
		for _, d in ipairs(r:GetDescendants()) do
			local any: any = d
			if (d:IsA("BasePart") or d:IsA("Decal")) and saved[d] == nil then
				saved[d] = any.LocalTransparencyModifier
				any.LocalTransparencyModifier = 1
			elseif d:IsA("ProximityPrompt") then
				any.Enabled = false
			end
		end
	elseif saved then
		roamerHidden[id] = nil
		for d, v in pairs(saved) do
			local any: any = d
			if d.Parent then any.LocalTransparencyModifier = v end
		end
	end
end

local function modelOf(who: string): Model?
	local entry = mine[who]
	if entry and entry.model and entry.model.Parent then return entry.model end
	if Story.ById[who] and not roamerHidden[who] then return roamerOf(who) end -- (14 Dec: the roaming boss)
	if who == "Dex" then
		local npcs = Workspace:FindFirstChild("NPCs")
		return npcs and npcs:FindFirstChild("Coach Dex") :: Model?
	end
	return nil
end

local function speakerName(who: string): string
	return Story.SpeakerNames[who] or (Story.ById[who] and Story.ById[who].name) or who
end

------------------------------------------------------------------------
-- Voices (text to speech on this device; a line that isn't ready in time is just its caption)
------------------------------------------------------------------------
local voiceFolder = Instance.new("Folder")
voiceFolder.Name = "StoryVoices"
voiceFolder.Parent = SoundService
local output = Instance.new("AudioDeviceOutput")
output.Parent = voiceFolder
local playing: any = nil
-- (Roblox rate-limits text to speech: each line is made once and kept, and they load one after another)
local cache, order = {}, {}
local nextLoad = 0
local LOAD_GAP, CACHE_MAX = 1, 30

-- a voice line (AudioTextToSpeech), loading or loaded; the same line again = the same one
local function makeVoice(who: string, text: string)
	if not Story.VoicesOn then return nil end -- (owner, 1 Nov: voices off for now; captions only)
	local key = who .. "|" .. text
	local hit = cache[key]
	if hit and hit.Parent then return hit end
	-- a real recording of this line (Story.Recorded): an AudioPlayer on the same output, no text to speech
	local recorded = Story.Recorded[text]
	if type(recorded) == "string" and recorded ~= "" then
		local ok, player = pcall(function()
			local p = Instance.new("AudioPlayer")
			p.Asset = recorded
			p.Volume = Story.RecordedVolume
			p.Parent = voiceFolder
			local wire = Instance.new("Wire")
			wire.SourceInstance = p
			wire.TargetInstance = output
			wire.Parent = p
			return p
		end)
		if ok and player then
			cache[key] = player
			table.insert(order, key)
			return player
		end
	end
	local v = Story.Voices[who] or Story.Voices.Narrator
	local ok, tts = pcall(function()
		local t = Instance.new("AudioTextToSpeech")
		t.Text = text
		t.VoiceId = v.id
		t.Pitch = v.pitch
		t.Speed = v.speed
		local _, effects = Audio.GetVolumes()
		t.Volume = Story.VoiceVolume * math.clamp(tonumber(effects) or 1, 0, 1)
		t.AutoLocalize = false
		t.Parent = voiceFolder
		local wire = Instance.new("Wire")
		wire.SourceInstance = t
		wire.TargetInstance = output
		wire.Parent = t
		return t
	end)
	if not ok or not tts then return nil end
	cache[key] = tts
	table.insert(order, key)
	while #order > CACHE_MAX do
		local old = table.remove(order, 1)
		local t = cache[old]
		cache[old] = nil
		if t and t ~= playing then t:Destroy() end
	end
	local at = math.max(os.clock(), nextLoad)
	nextLoad = at + LOAD_GAP
	task.spawn(function()
		if at > os.clock() then task.wait(at - os.clock()) end
		if tts.Parent then pcall(tts.LoadAsync, tts) end
	end)
	return tts
end

local function stopVoice()
	if playing and playing.Parent then pcall(playing.Pause, playing) end
	playing = nil
end

-- a voice is ready to play (a TTS line loaded, a recording ready)
local function isReady(v): boolean
	if not v or not v.Parent then return false end
	if v:IsA("AudioPlayer") then return v.IsReady end
	return v.IsLoaded
end

-- waits up to `timeout` for a voice to load
local function ready(tts, timeout: number): boolean
	if not tts then return false end
	local t0 = os.clock()
	while tts and tts.Parent and not isReady(tts) and os.clock() - t0 < timeout do task.wait(0.05) end
	return isReady(tts)
end

local function playVoice(tts)
	stopVoice()
	if not isReady(tts) then return 0 end
	playing = tts
	tts.TimePosition = 0
	local _, effects = Audio.GetVolumes()
	tts.Volume = (if tts:IsA("AudioPlayer") then Story.RecordedVolume else Story.VoiceVolume) * math.clamp(tonumber(effects) or 1, 0, 1)
	pcall(tts.Play, tts)
	return tonumber(tts.TimeLength) or 0
end

-- how long a line stays up: its voice, or a reading time
local function readTime(text: string, voiceLength: number): number
	return math.max(voiceLength + 0.4, 1.4 + #text * 0.045)
end

------------------------------------------------------------------------
-- Captions (always on: top centre, just under the notice band; the toasts move down for it, Notify.Reserve) and bubbles
------------------------------------------------------------------------
local capGui = Theme.ScreenGui({ Name = "StoryCaption", Enabled = true, DisplayOrder = 51, Parent = playerGui })
capGui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
local capRoot = Kit.Root(capGui) -- (mockup px, like Notify's)
-- (5 Dec, top-player playtest: a Coach Dex line sat on the open HALL OF FAME window's title) hidden while a Kit window is
-- open; it comes back when the window closes (its own timer keeps running)
-- (6 Dec founder shift 2: Dex's "Ignore him, kid" line showed behind the join roll's COACH LOU card) hidden under the reveal
-- screens too (roll, Growth Spurt, grow / alter question, card pick, Hall ceremony); not the arm-wrestling match (its lines
-- move under the match's top row instead)
local CAP_COVERS = { "TrainerRoll", "GrowthTransform", "GrowReady", "AlterReady", "HallCeremony" }
local function capCovered(): boolean
	if player:GetAttribute("WindowOpen") == true then return true end
	for _, name in ipairs(CAP_COVERS) do
		local gui = playerGui:FindFirstChild(name)
		if gui and gui:IsA("ScreenGui") and gui.Enabled then return true end
	end
	return false
end
task.spawn(function()
	while capGui.Parent do
		local want = not capCovered()
		if capGui.Enabled ~= want then capGui.Enabled = want end
		task.wait(0.2)
	end
end)
local CAP_RESERVE = 66
local capPanel = Theme.Panel({
	Name = "Panel", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, Notify.Top),
	Size = UDim2.fromOffset(0, 0), AutomaticSize = Enum.AutomaticSize.XY, Visible = false, Parent = capRoot,
}, { Theme.Pad("S"), Theme.List(Vertical, "XS", Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Top) })
New("UISizeConstraint", { MaxSize = Vector2.new(360, 200), Parent = capPanel })
local capWho = Theme.Text({ LayoutOrder = 1, Text = "", Font = "Bold", TextSize = "Small", TextColor3 = Colors.Gold, Size = UDim2.fromOffset(0, 16), AutomaticSize = Enum.AutomaticSize.X, Parent = capPanel })
Theme.Uppercase(capWho)
local capText = Theme.Text({ LayoutOrder = 2, Text = "", Font = "SemiBold", TextSize = "Body", TextWrapped = true, Size = UDim2.fromOffset(330, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = capPanel })
local capToken = 0

local function caption(who: string, text: string, seconds: number)
	capToken += 1
	local token = capToken
	local name = speakerName(who)
	capWho.Text = name
	capWho.Visible = name ~= ""
	capText.Text = text
	-- under the notice band when it's up; the toasts step down below the caption meanwhile
	local bandBottom = Notify.BandBottom()
	capPanel.Position = UDim2.new(0.5, 0, 0, if bandBottom > 0 then bandBottom + 6 else Notify.Top)
	-- (3 Dec, owner: "dialogues intersecting") during an arm-wrestling match the caption sat on the tug bar and timer:
	-- it goes under the match's top row instead (px -> the root's mockup px)
	local match = playerGui:FindFirstChild("ArmWrestle")
	if match and match:IsA("LayerCollector") and match.Enabled then
		local bottom = 0
		for _, d in ipairs(match:GetDescendants()) do
			-- (5 Dec founder launch gate: the match's full-screen Root counted as "top row", so its bottom put Benny's line at the
			-- bottom of the screen under the TAP button) only pieces shorter than 30% of the screen count
			if d:IsA("GuiObject") and d.Visible and d.AbsoluteSize.Y > 0 and d.AbsoluteSize.Y < capRoot.AbsoluteSize.Y * 0.3
				and d.AbsolutePosition.Y < capRoot.AbsoluteSize.Y * 0.35 then
				bottom = math.max(bottom, d.AbsolutePosition.Y + d.AbsoluteSize.Y)
			end
		end
		local scale = capRoot:FindFirstChildOfClass("UIScale")
		local k = if scale and scale.Scale > 0 then scale.Scale else 1
		if bottom > 0 then capPanel.Position = UDim2.new(0.5, 0, 0, (bottom - capRoot.AbsolutePosition.Y) / k + 8) end
	end
	Notify.Reserve(CAP_RESERVE)
	capPanel.Visible = true
	-- (30 Nov: a story line was drawn over the daily streak card) it holds the top of the screen while it shows, so the
	-- streak card, invites and toasts step aside (quiet: the MENU drawer stays open)
	task.spawn(function()
		while capToken == token and capPanel.Visible do
			-- (7 Dec, phone test: the BLIZZARD chip, also a 3, kept the top and sat on Benny's line) a spoken line outranks
			-- countdowns for its few seconds
			UIBus.TopClaim("StoryLine", 4, true)
			task.wait(0.3)
		end
		if capToken == token then UIBus.TopRelease("StoryLine") end
	end)
	Theme.Fade(capPanel, true)
	task.delay(seconds, function()
		if capToken ~= token then return end
		local tween = Theme.Fade(capPanel, false)
		local function hide()
			if capToken ~= token then return end
			capPanel.Visible = false
			Notify.Reserve(0)
		end
		if tween then tween.Completed:Connect(hide) else hide() end
	end)
end

local bubbles = {} -- [who] = { gui, box, text, token }
local function bubble(who: string, text: string, seconds: number)
	local npc = modelOf(who)
	local head = npc and (npc:FindFirstChild("Head") or npc:FindFirstChild("HumanoidRootPart"))
	if not head then return end
	local entry = bubbles[who]
	if not entry or not entry.gui.Parent then
		local bill = New("BillboardGui", { Name = "StoryBubble", Size = UDim2.fromOffset(250, 70), StudsOffset = Vector3.new(0, 3.2, 0),
			AlwaysOnTop = false, MaxDistance = 25, Enabled = false, ResetOnSpawn = false, Parent = playerGui })
		local box = Theme.Panel({ AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 1), Size = UDim2.fromOffset(0, 0),
			AutomaticSize = Enum.AutomaticSize.XY, Parent = bill }, { Theme.Pad("S") })
		local label = Theme.Text({ Text = "", Font = "Regular", TextSize = "Body", Size = UDim2.fromOffset(0, 0), AutomaticSize = Enum.AutomaticSize.XY, TextWrapped = false, Parent = box })
		New("UISizeConstraint", { MaxSize = Vector2.new(246, 200), Parent = box })
		entry = { gui = bill, box = box, text = label, token = 0 }
		bubbles[who] = entry
	end
	entry.gui.Adornee = head
	entry.gui.StudsOffset = Vector3.new(0, (head :: BasePart).Size.Y * 0.5 + 2.2, 0)
	entry.text.TextWrapped = #text > 30
	entry.text.Size = if entry.text.TextWrapped then UDim2.fromOffset(230, 0) else UDim2.fromOffset(0, 0)
	entry.text.Text = text
	entry.gui.Enabled = true
	Theme.Fade(entry.box, true)
	entry.token += 1
	local token = entry.token
	task.delay(seconds, function()
		if entry.token ~= token then return end
		local tween = Theme.Fade(entry.box, false)
		if tween then tween.Completed:Connect(function() if entry.token == token then entry.gui.Enabled = false end end) else entry.gui.Enabled = false end
	end)
end

-- one line, said out loud (no camera): voice + caption + bubble. Returns how long it stays up.
local function say(who: string, text: string, tts: any?): number
	tts = tts or makeVoice(who, text)
	ready(tts, 0.8)
	local length = playVoice(tts)
	local seconds = readTime(text, length)
	caption(who, text, seconds)
	-- (30 Nov: the same words showed twice, and the bubble sat on the name tags) the caption names the speaker; no bubble
	return seconds
end

-- several lines in a row, never blocking the player (the caller may wait)
local talking = false
local function talk(lines: { any }, selfId: string)
	talking = true
	local voices = {}
	for i, line in ipairs(lines) do
		local who = if line[1] == "Self" then selfId else line[1]
		voices[i] = makeVoice(who, line[2])
	end
	for i, line in ipairs(lines) do
		local who = if line[1] == "Self" then selfId else line[1]
		-- (30 Nov: "Ignore him, kid..." was drawn under the roll card's quote pill) a line waits while the trainer reveal
		-- card owns the screen
		local roll = playerGui:FindFirstChild("TrainerRoll")
		while roll and roll:IsA("ScreenGui") and roll.Enabled do task.wait(0.3) end
		task.wait(say(who, line[2], voices[i]) + 0.15)
	end
	talking = false
end

------------------------------------------------------------------------
-- CINEMATIC SHOTS + VFX (owner, 1 Nov: "make the cutscenes more cinematic ... ULTRA quality sfx and vfx ... the best music
-- for cutscenes"). Every shot: 5 s or less (Story.SceneMax), a tap skips it, the HUD steps aside, the music ducks under
-- the story's own sting, letterbox bars, two angles (a low wide one, then a close push-in with focus blur), the speaker
-- strikes a pose, a rim light, floating dust, his name slams in. Camera, HUD, music, light always come back.
-- Reduced Motion: still frames, no flash, no shake.
------------------------------------------------------------------------
local Lighting = game:GetService("Lighting")
local Debris = game:GetService("Debris")
local CollectionService = game:GetService("CollectionService")
local function calm(): boolean return Theme.ReducedMotion and Theme.ReducedMotion() or false end

-- UIBus.StoryBusy while any story moment runs (Coach Dex's guides, offers and other popups wait for it)
local holds = 0
local function hold(on: boolean)
	holds = math.max(0, holds + (if on then 1 else -1))
	UIBus.StoryBusy = holds > 0
end

-- the HUD away (kept away every frame: some screens switch themselves back on); returns the undo
local function hideHud(keep: { [string]: boolean }?)
	local hidden = {}
	local function sweep()
		for _, screen in ipairs(playerGui:GetChildren()) do
			if screen:IsA("ScreenGui") and screen.Enabled and not (keep and keep[screen.Name])
				and not (keep and keep.TopBar and (string.sub(screen.Name, 1, 6) == "Topbar" or screen.Name == "TopTiles")) then
				screen.Enabled = false
				if not table.find(hidden, screen) then table.insert(hidden, screen) end
			end
		end
	end
	sweep()
	local conn = RunService.RenderStepped:Connect(sweep)
	return function()
		conn:Disconnect()
		for _, screen in ipairs(hidden) do if screen.Parent then screen.Enabled = true end end
	end
end

-- one-shot effects (client only, cleaned up by Debris; small counts: the ~300 particles on screen budget)
local SPARK = "rbxasset://textures/particles/sparkles_main.dds"
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"
local GOLD = Color3.fromHex(GOLD_HEX)
local function fxPart(at: Vector3, life: number): BasePart
	local p = Instance.new("Part")
	p.Name = "StoryFX"
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Transparency = 1
	p.Size = Vector3.one
	p.CFrame = CFrame.new(at)
	p.Parent = Workspace
	Debris:AddItem(p, life)
	return p
end
local function emitter(parent: Instance, props): ParticleEmitter
	local e = Instance.new("ParticleEmitter")
	e.Rate = 0
	for k, v in pairs(props) do (e :: any)[k] = v end
	e.Parent = parent
	return e
end
-- kinds: "dust" (a puff off the floor), "gold" (sparks), "impact" (a slam: shockwave ring, flash light, dust, sparks)
local function burst(at: Vector3, kind: string, scale: number?)
	local k = scale or 1
	local p = fxPart(at, 3)
	if kind == "dust" or kind == "impact" then
		emitter(p, { Texture = SMOKE, Color = ColorSequence.new(Color3.fromRGB(196, 178, 150), Color3.fromRGB(120, 108, 92)),
			Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.5 * k), NumberSequenceKeypoint.new(1, 5 * k) }),
			Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 1) }),
			Lifetime = NumberRange.new(0.7, 1.3), Speed = NumberRange.new(6 * k, 13 * k), SpreadAngle = Vector2.new(80, 80),
			EmissionDirection = Enum.NormalId.Top, Acceleration = Vector3.new(0, -4, 0), Drag = 3, RotSpeed = NumberRange.new(-60, 60),
			LightInfluence = 0.6 }):Emit(if kind == "impact" then 22 else 16)
	end
	if kind == "gold" or kind == "impact" then
		emitter(p, { Texture = SPARK, Color = ColorSequence.new(GOLD, Color3.fromRGB(255, 244, 200)), LightEmission = 1,
			Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.4 * k), NumberSequenceKeypoint.new(1, 0) }),
			Lifetime = NumberRange.new(0.5, 1.1), Speed = NumberRange.new(12 * k, 28 * k), SpreadAngle = Vector2.new(180, 180),
			Drag = 2.5 }):Emit(if kind == "impact" then 30 else 45)
	end
	if kind == "impact" then
		-- the shockwave: a thin glowing ring along the floor that races out and fades
		local ring = Instance.new("Part")
		ring.Name = "StoryShockwave"
		ring.Shape = Enum.PartType.Cylinder
		ring.Anchored, ring.CanCollide, ring.CanQuery, ring.CanTouch, ring.CastShadow = true, false, false, false, false
		ring.Material = Enum.Material.Neon
		ring.Color = Color3.fromRGB(255, 226, 150)
		ring.Transparency = 0.25
		ring.Size = Vector3.new(0.12, 1, 1)
		ring.CFrame = CFrame.new(at) * CFrame.Angles(0, 0, math.pi / 2)
		ring.Parent = Workspace
		TweenService:Create(ring, TweenInfo.new(0.45, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
			{ Size = Vector3.new(0.12, 22 * k, 22 * k), Transparency = 1 }):Play()
		Debris:AddItem(ring, 0.6)
		local light = Instance.new("PointLight")
		light.Color, light.Range, light.Brightness, light.Shadows = Color3.fromRGB(255, 220, 160), 26, 6, false
		light.Parent = p
		TweenService:Create(light, TweenInfo.new(0.5), { Brightness = 0 }):Play()
	end
end

-- camera shake: an amount that dies away; read it every frame (Reduced Motion: none)
local shakeAmount = 0
local function shake(amount: number) if not calm() then shakeAmount = math.max(shakeAmount, amount) end end
local function shakeOffset(dt: number): CFrame
	if shakeAmount <= 0.001 then return CFrame.identity end
	local a = shakeAmount
	shakeAmount = math.max(0, shakeAmount - dt * 2.4)
	return CFrame.Angles(math.rad((math.random() - 0.5) * a * 2), math.rad((math.random() - 0.5) * a * 2), math.rad((math.random() - 0.5) * a))
end

-- the big chunky title in the middle (VICTORY, DEFEATED): a slam, a gold sweep, then it fades
local function bigTitle(text: string, sub: string?, color: Color3?)
	local gui = Theme.ScreenGui({ Name = "StoryTitle", DisplayOrder = 70, Parent = playerGui })
	gui.IgnoreGuiInset = true
	local holder = New("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.38),
		Size = UDim2.fromScale(0.8, 0.2), Parent = gui })
	local scale = New("UIScale", { Scale = if calm() then 1 else 1.8, Parent = holder })
	local big = New("TextLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 0.72), FontFace = UIFonts.Chunky, TextScaled = true,
		Text = text, TextColor3 = Color3.new(1, 1, 1), TextTransparency = 1, Parent = holder })
	New("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(255, 240, 170), color or Color3.fromRGB(240, 170, 40)), Parent = big })
	local stroke = New("UIStroke", { Color = Color3.fromHex("#1C1206"), Thickness = 4, Transparency = 1, Parent = big })
	local small = New("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromScale(0, 0.74), Size = UDim2.fromScale(1, 0.26),
		FontFace = UIFonts.Chunky, TextScaled = true, Text = sub or "", TextColor3 = Color3.new(1, 1, 1), TextTransparency = 1, Parent = holder })
	local smallStroke = New("UIStroke", { Color = Color3.fromHex("#1C1206"), Thickness = 2.5, Transparency = 1, Parent = small })
	TweenService:Create(scale, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	for _, item in ipairs({ big, small }) do TweenService:Create(item, TweenInfo.new(0.2), { TextTransparency = 0 }):Play() end
	for _, item in ipairs({ stroke, smallStroke }) do TweenService:Create(item, TweenInfo.new(0.2), { Transparency = 0 }):Play() end
	task.delay(1.6, function()
		for _, item in ipairs({ big, small }) do TweenService:Create(item, TweenInfo.new(0.4), { TextTransparency = 1 }):Play() end
		for _, item in ipairs({ stroke, smallStroke }) do TweenService:Create(item, TweenInfo.new(0.4), { Transparency = 1 }):Play() end
	end)
	Debris:AddItem(gui, 2.2)
end

local inShot = false
local function letterbox(gui: ScreenGui, bar: number)
	local top = New("Frame", { BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, Size = UDim2.fromScale(1, 0), ZIndex = 5, Parent = gui })
	local bottom = New("Frame", { BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1),
		Size = UDim2.fromScale(1, 0), ZIndex = 5, Parent = gui })
	TweenService:Create(top, TweenInfo.new(0.3, Enum.EasingStyle.Quad), { Size = UDim2.fromScale(1, bar) }):Play()
	TweenService:Create(bottom, TweenInfo.new(0.3, Enum.EasingStyle.Quad), { Size = UDim2.fromScale(1, bar) }):Play()
end

-- one cinematic shot of a speaker. opts: dark = the cliffhanger look (cold, in shadow); chapter = the bully whose
-- chapter card shows; pose = a PoseData name he strikes; music = a Config/Sounds sting
-- (18 Dec: moved up from the NPC section; shot() below called it before it was defined, a nil call that skipped the shot)
-- (16 Dec, R6 switch) the height of a rig's root over its soles less half the root: R15 HipHeight, R6 (HipHeight 0) the leg
local function hipOf(h: Humanoid): number
	if h.RigType == Enum.HumanoidRigType.R6 then
		local leg = h.Parent and h.Parent:FindFirstChild("Left Leg")
		return if leg and leg:IsA("BasePart") then leg.Size.Y else 2
	end
	return h.HipHeight
end
local function shot(who: string, text: string, opts: { dark: boolean?, chapter: any?, pose: string?, music: string? }?)
	if inShot then return end
	inShot = true
	hold(true)
	opts = opts or {}
	local camera = Workspace.CurrentCamera
	local still = calm()
	local spot = Story.Spots[who]
	if spot and not modelOf(who) then pcall(function() player:RequestStreamAroundAsync(spot, 2) end) end
	-- (3 Nov, GEM update) a speaker far from you (the Gem Mine is underground across town): his own copy is always here, but
	-- the place around him has to stream in too, or the shot shows the sky through walls that aren't loaded
	local myRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if spot and modelOf(who) and myRoot and (myRoot.Position - spot).Magnitude > 120 then
		pcall(function() player:RequestStreamAroundAsync(spot, 2) end)
	end
	local npc = modelOf(who)
	-- (3 Nov, GEM update) the Gem Mine is underground: from far away the client only has the low-detail terrain (no cave),
	-- so a Gem Mine speaker far from you is a voice over YOU (the "not loaded" shot below), never a camera in a missing cave
	local speaker = Story.ById[who]
	if npc and speaker and speaker.event and spot and myRoot and (myRoot.Position - spot).Magnitude > Story.FarShot then npc = nil end
	local head = npc and npc:FindFirstChild("Head") :: BasePart?
	if npc then CollectionService:AddTag(npc, "StoryShot") end -- (drawn even from far away: NpcCullingClient)
	local tts = makeVoice(who, text)
	ready(tts, 1.2)
	local restoreHud, gui, tap, grade, dof, rim, motes = nil, nil, nil, nil, nil, nil, nil
	local blurs = {}
	-- (6 Dec founder shift: Coral's "See you, rookie" shot had fence rails across his legs and palm leaves hanging into
	-- the top of the frame) parts between the camera and his head, chest or feet, and small parts right at the lens, fade
	-- for this shot only (shotHidden: part -> its own modifier)
	local shotHidden = {}
	local function clearShot(eye: Vector3, model: Model?)
		if not model then return end
		local ex = { model, player.Character :: Model }
		local p = RaycastParams.new()
		p.FilterType = Enum.RaycastFilterType.Exclude
		local pivot = model:GetPivot().Position
		local h = model:FindFirstChild("Head") :: BasePart?
		local targets = { pivot, pivot - Vector3.new(0, model:GetExtentsSize().Y * 0.4, 0) }
		if h then table.insert(targets, h.Position) end
		local function fade(part: BasePart)
			-- (a part another system already hid is left alone: two systems saving each other's "hidden" as the part's own
			-- value left the trainer invisible after the shot)
			if shotHidden[part] == nil and part.LocalTransparencyModifier < 1 and math.max(part.Size.X, part.Size.Y, part.Size.Z) < 30 and not part:IsDescendantOf(model) then
				shotHidden[part] = part.LocalTransparencyModifier
				part.LocalTransparencyModifier = 1
			end
		end
		for _, to in ipairs(targets) do
			for _ = 1, 4 do
				p.FilterDescendantsInstances = ex
				local hit = Workspace:Raycast(eye, to - eye, p)
				if not hit then break end
				table.insert(ex, hit.Instance)
				if hit.Instance:IsA("BasePart") then fade(hit.Instance) end
			end
		end
		local camCF = CFrame.lookAt(eye, (h and h.Position) or pivot)
		for _, part in ipairs(Workspace:GetPartBoundsInRadius(eye, 5)) do
			if not part:IsDescendantOf(model) and not (player.Character and part:IsDescendantOf(player.Character)) and camCF:PointToObjectSpace(part.Position).Z < 0.5
				and part.Position.Y + part.Size.Y / 2 > eye.Y - 0.5 then fade(part) end -- (never the floor under a low camera)
		end
	end
	local startCf, startType, startSubject, startFov = camera.CFrame, camera.CameraType, camera.CameraSubject, camera.FieldOfView
	local ok, err = pcall(function()
		restoreHud = hideHud({ StoryScene = true })
		pcall(Audio.Duck, 0.2, 0.3)
		Audio.PlayUI(opts.music or (if opts.dark then "StoryCliff" else "StoryIntro"))
		for _, e in ipairs(Lighting:GetChildren()) do
			if e:IsA("BlurEffect") and e.Enabled then e.Enabled = false table.insert(blurs, e) end
		end
		gui = Theme.ScreenGui({ Name = "StoryScene", DisplayOrder = 58, Parent = playerGui })
		require(game.ReplicatedStorage.Shared.VFX.Cine).FullBleed(gui)
		local bar = 0.12
		letterbox(gui, bar)
		local flash = New("Frame", { BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 9, Parent = gui })
		-- the name card: a small kicker (the chapter) over the speaker's name in the game's chunky gold
		local card = New("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0.06, 0, 1 - bar, -14),
			Size = UDim2.fromScale(0.5, 0.17), ZIndex = 7, Parent = gui })
		card.Visible = false -- (owner, 26 Nov, TDS Solar Requiem look: the speaker's name is in the subtitle, Shared/VFX/Cine)
		local cardScale = New("UIScale", { Scale = 1, Parent = card })
		local kicker = New("TextLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 0.3), FontFace = UIFonts.Chunky, TextScaled = true,
			TextXAlignment = Enum.TextXAlignment.Left, Text = if opts.chapter then ("CHAPTER " .. opts.chapter.chapter .. "  \u{00B7}  " .. opts.chapter.title) else "",
			TextColor3 = Color3.fromRGB(235, 225, 210), TextTransparency = 1, ZIndex = 7, Parent = card })
		New("UIStroke", { Color = Color3.fromHex("#140F08"), Thickness = 2, Parent = kicker })
		local name = New("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromScale(0, 0.3), Size = UDim2.fromScale(1, 0.7), FontFace = UIFonts.Chunky,
			TextScaled = true, TextXAlignment = Enum.TextXAlignment.Left, Text = string.upper(speakerName(who)), TextColor3 = Color3.new(1, 1, 1),
			TextTransparency = 1, ZIndex = 7, Parent = card })
		New("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(255, 238, 160), if opts.dark then Color3.fromRGB(150, 170, 220) else Color3.fromRGB(240, 165, 40)), Parent = name })
		local nameStroke = New("UIStroke", { Color = Color3.fromHex("#140F08"), Thickness = 3.5, Transparency = 1, Parent = name })
		-- the line in the bottom bar, typed out
		-- (owner, 26 Nov: "like TDS 2026 solar requiem cutscenes") a film subtitle at the bottom of the picture: "Name: line",
		-- the name in the speaker's colour, no typing, no bounce (Shared/VFX/Cine)
		local Cine = require(game:GetService("ReplicatedStorage").Shared.VFX.Cine)
		local nameHex = (if opts.dark then Color3.fromRGB(150, 175, 235) else Color3.fromRGB(255, 120, 100)):ToHex()
		local line = New("TextLabel", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1 - bar, -10),
			Size = UDim2.new(0.8, 0, 0.034, 0), FontFace = Cine.SubtitleFont, TextScaled = true, RichText = true, TextColor3 = Color3.new(1, 1, 1),
			Text = string.format('<font color="#%s">%s:</font> %s', nameHex, speakerName(who), text), ZIndex = 8, Parent = gui })
		New("UITextSizeConstraint", { MinTextSize = 14, MaxTextSize = 22, Parent = line })
		New("UIStroke", { Color = Color3.fromRGB(7, 12, 20), Thickness = 1.4, Transparency = 0.25, Parent = line })
		line.MaxVisibleGraphemes = -1
		Cine.InsetSkip(New("TextLabel", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16, 0, 10), Size = UDim2.fromOffset(120, 18),
			FontFace = require(game:GetService("ReplicatedStorage").Shared.UI.UIFonts).Text, TextSize = 13, Text = "Tap to skip",
			TextColor3 = Color3.fromRGB(220, 220, 220), TextTransparency = 0.35, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 9,
			Visible = Story.Skippable == true, Parent = gui }), gui, true) -- (2 Nov: the story plays to the end, Story.Skippable)
		-- the look: warm and punchy for a call-out, cold and dark for a cliffhanger
		grade = Instance.new("ColorCorrectionEffect")
		grade.Name = "StoryGrade"
		local mood = Cine.Moods[if opts.dark then "cold" else "warm"]
		grade.Brightness, grade.Contrast, grade.Saturation, grade.TintColor = mood[1], mood[2], mood[3], mood[4]
		grade.Parent = camera
		local skipped = false
		local t0 = os.clock()
		tap = UserInputService.InputBegan:Connect(function(input)
			if Story.Skippable ~= true or os.clock() - t0 < Story.SkipAfter then return end
			if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1
				or input.KeyCode == Enum.KeyCode.Space or input.KeyCode == Enum.KeyCode.ButtonA then
				skipped = true
			end
		end)
		-- the frames: A = low and wide (he towers), B = a close push-in at his face; never through a wall
		local look, eyeA0, eyeA1, eyeB0, eyeB1
		local tall = 5
		if head and npc then
			tall = math.clamp(npc:GetExtentsSize().Y, 4, 14) -- (8 Dec: capped; a loose accessory once made it 134)
			local facing = npc:GetPivot().LookVector * Vector3.new(1, 0, 1)
			if facing.Magnitude < 0.1 then facing = Vector3.new(0, 0, -1) end
			facing = facing.Unit
			local side = facing:Cross(Vector3.yAxis)
			look = head.Position - Vector3.new(0, tall * 0.08, 0)
			local feet = npc:GetPivot().Position - Vector3.new(0, tall * 0.45, 0)
			-- (30 Nov: in some runs the player's back filled the frame and hid the boss) the wide frame sits on the side
			-- away from where the player stands
			local meRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
			if meRoot and (meRoot.Position - feet):Dot(side) > 0.5 then side = -side end
			local params = RaycastParams.new()
			params.FilterType = Enum.RaycastFilterType.Exclude
			params.FilterDescendantsInstances = { npc, player.Character :: Model }
			params.RespectCanCollide = true
			local function clear(from: Vector3, eye: Vector3, minDist: number): Vector3
				local away = eye - from
				local hit = Workspace:Raycast(from, away, params)
				if hit then return from + away.Unit * math.max((hit.Position - from).Magnitude - 1, minDist) end
				return eye
			end
			eyeA0 = clear(look, feet + facing * (tall * 2.3) + side * (tall * 0.9) + Vector3.new(0, tall * 0.12, 0), tall * 0.9)
			eyeA1 = clear(look, feet + facing * (tall * 2.0) + side * (tall * 0.7) + Vector3.new(0, tall * 0.15, 0), tall * 0.9)
			eyeB0 = clear(look, look + facing * (tall * 1.05) - side * (tall * 0.22) - Vector3.new(0, tall * 0.14, 0), tall * 0.55)
			eyeB1 = clear(look, look + facing * (tall * 0.8) - side * (tall * 0.16) - Vector3.new(0, tall * 0.1, 0), tall * 0.55)
			-- (8 Dec, owner: "in BEAT CORAL ... the camera was underground") no frame goes below his floor: his feet from his
			-- root and hip height (works before that gym has streamed in), raised to a floor a ray finds near them
			local hrpN = npc:FindFirstChild("HumanoidRootPart") :: BasePart?
			local humN = npc:FindFirstChildOfClass("Humanoid")
			local floorY = if hrpN and humN then hrpN.Position.Y - hrpN.Size.Y / 2 - hipOf(humN) else feet.Y
			local down = Workspace:Raycast(look, Vector3.new(0, -(tall * 2 + 10), 0), params)
			if down and math.abs(down.Position.Y - floorY) < 3 then floorY = down.Position.Y end
			local function above(eye: Vector3): Vector3
				return if eye.Y < floorY + 1.5 then Vector3.new(eye.X, floorY + 1.5, eye.Z) else eye
			end
			eyeA0, eyeA1, eyeB0, eyeB1 = above(eyeA0), above(eyeA1), above(eyeB0), above(eyeB1)
			-- he strikes a pose (PoseController), a rim light, dust floating in the air around him
			npc:SetAttribute("Pose", opts.pose or (if opts.dark then "MostMuscular" else "FrontLatSpread"))
			rim = Instance.new("PointLight")
			rim.Name = "StoryRim"
			rim.Color = if opts.dark then Color3.fromRGB(140, 170, 255) else Color3.fromRGB(255, 205, 140)
			rim.Range, rim.Brightness, rim.Shadows = tall * 1.6, if opts.dark then 1.4 else 2.2, false
			rim.Parent = head
			local root = npc:FindFirstChild("HumanoidRootPart")
			if root then
				motes = emitter(root, { Texture = SPARK, Color = ColorSequence.new(Color3.fromRGB(255, 236, 200)), LightEmission = 0.6,
					Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 0.18), NumberSequenceKeypoint.new(1, 0) }),
					Lifetime = NumberRange.new(2, 3), Speed = NumberRange.new(0.3, 0.8), SpreadAngle = Vector2.new(180, 180), Rate = if still then 0 else 10,
					Transparency = NumberSequence.new(0.3) })
				motes.Shape = Enum.ParticleEmitterShape.Box
				local ok2 = pcall(function() motes.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume end)
				local _ = ok2
			end
		else
			-- (not loaded on this screen: on you instead, his voice and words over it)
			local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
			look = if root then root.Position + Vector3.new(0, 1.5, 0) else camera.Focus.Position
			local back = (camera.CFrame.Position - look).Unit
			eyeA0 = look + back * 12 + Vector3.new(0, 2, 0)
			eyeA1, eyeB0, eyeB1 = look + back * 10 + Vector3.new(0, 1.8, 0), look + back * 8 + Vector3.new(0, 1.4, 0), look + back * 7 + Vector3.new(0, 1.2, 0)
		end
		dof = Instance.new("DepthOfFieldEffect")
		dof.Name = "StoryFocus"
		dof.FarIntensity, dof.NearIntensity, dof.InFocusRadius, dof.Enabled = 0, 0, 30, true
		dof.Parent = camera
		camera.CameraType = Enum.CameraType.Scriptable
		local length = playVoice(tts)
		local total = math.min(Story.SceneMax, math.max(readTime(text, length) + 0.8, 3.4))
		local cutAt = math.min(1.4, total * 0.35)
		local cut = false
		-- the name card slams in
		TweenService:Create(kicker, TweenInfo.new(0.3), { TextTransparency = 0 }):Play()
		TweenService:Create(name, TweenInfo.new(0.25), { TextTransparency = 0 }):Play()
		TweenService:Create(nameStroke, TweenInfo.new(0.25), { Transparency = 0 }):Play()
		if not still then
			cardScale.Scale = 1.35
			TweenService:Create(cardScale, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
		end
		local typed = 0
		local bodyHidden = false -- (the player's own body, hidden while it's between the camera and the speaker)
		local graphemes = utf8.len(text) or #text
		local function ease(k: number): number k = math.clamp(k, 0, 1) return k * k * (3 - 2 * k) end
		local last = os.clock()
		while not skipped do
			local now = os.clock()
			local dt = now - last
			last = now
			local t = now - t0
			if t >= total then break end
			if not still and line.MaxVisibleGraphemes ~= -1 then
				typed = math.min(graphemes, typed + dt * 38)
				line.MaxVisibleGraphemes = if typed >= graphemes then -1 else math.floor(typed)
			end
			local eye, fov
			if t < cutAt then
				eye = if still then eyeA1 else eyeA0:Lerp(eyeA1, ease(t / cutAt))
				fov = 62
			else
				if not cut then
					cut = true
					Audio.PlayUI(if opts.dark then "HofThump" else "HofBoom")
					-- (a clean hard cut, like a film: no white flash, no shake)
					-- the focus: his face sharp, the world behind him soft
					dof.FarIntensity, dof.InFocusRadius = 0.55, tall * 0.35
				end
				local k = ease((t - cutAt) / math.max(total - cutAt, 0.1))
				eye = if still then eyeB1 else eyeB0:Lerp(eyeB1, k)
				fov = if still then 50 else 56 - 8 * k
			end
			do
				local char = player.Character
				local meRoot = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
				if char and meRoot then
					local toLook = look - eye
					local len = toLook.Magnitude
					local along = math.clamp((meRoot.Position - eye):Dot(toLook.Unit), 0, len)
					local off = (meRoot.Position - (eye + toLook.Unit * along)).Magnitude
					local hide = len > 0.1 and off < 3.5 and along < len - 1.5
					if hide ~= bodyHidden then
						bodyHidden = hide
						for _, part in ipairs(char:GetDescendants()) do
							if part:IsA("BasePart") or part:IsA("Decal") then pcall(function() (part :: any).LocalTransparencyModifier = if hide then 1 else 0 end) end
						end
					end
				end
			end
			dof.FocusDistance = (eye - look).Magnitude
			pcall(clearShot, eye, npc)
			camera.FieldOfView = fov
			camera.CFrame = CFrame.lookAt(eye, look) * shakeOffset(dt)
			camera.Focus = CFrame.new(look) -- (Playbook: Focus every frame, or detail and shadows break)
			RunService.RenderStepped:Wait()
		end
		if skipped then stopVoice() end
	end)
	for part, own in pairs(shotHidden) do if part.Parent and part.LocalTransparencyModifier == 1 then part.LocalTransparencyModifier = own end end
	-- (30 Nov) the player's body back, whatever the shot did
	if player.Character then
		for _, part in ipairs(player.Character:GetDescendants()) do
			if part:IsA("BasePart") or part:IsA("Decal") then pcall(function() (part :: any).LocalTransparencyModifier = 0 end) end
		end
	end
	-- always back: camera, HUD, music, light, pose
	if tap then tap:Disconnect() end
	-- (2 Nov, "after beating vince, the cutscene never disappears": ipairs stopped at the first nil, so with no speaker on
	-- screen (Vince is gone after his fall) no rim light, and the scene's bars were never removed. Every slot now.)
	local leftovers = { grade, dof, rim, motes, gui }
	for i = 1, 5 do if leftovers[i] then leftovers[i]:Destroy() end end
	for _, e in ipairs(blurs) do if e.Parent then e.Enabled = true end end
	if npc then
		CollectionService:RemoveTag(npc, "StoryShot")
		npc:SetAttribute("Pose", nil)
	end
	-- (14 Dec, owner: "the fov bug still happens" after Growth Spurt 1) a shot that started under another shot (the flex
	-- after the grow, 55) gave that back for good: only a normal view is given back
	camera.FieldOfView = if startFov >= 65 and startFov <= 80 then startFov else 70
	camera.CFrame = startCf
	camera.CameraType = if startType == Enum.CameraType.Scriptable then Enum.CameraType.Custom else startType
	do -- (30 Nov) pull the zoom in to 8 studs: Roblox keeps the new zoom after the limit is put back
		local oldMax = player.CameraMaxZoomDistance
		if oldMax > 8 then
			player.CameraMaxZoomDistance = 8
			task.delay(0.4, function() player.CameraMaxZoomDistance = oldMax end)
		end
	end
	local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	camera.CameraSubject = humanoid or startSubject
	if restoreHud then restoreHud() end
	pcall(Audio.Duck, 1, 0.8)
	if not ok then warn("[StoryClient] shot: " .. tostring(err)) end
	inShot = false
	hold(false)
end

------------------------------------------------------------------------
-- When the screen is free for a story moment (the same rules as Coach Dex's guides)
------------------------------------------------------------------------
local onMachine = false
Remotes:WaitForChild("MachineState").OnClientEvent:Connect(function(state)
	if state == "Enter" then onMachine = true elseif state == "Exit" then onMachine = false end
end)
if RunService:IsStudio() then
	-- (Studio only) script.TestStoryShot:Fire(who, text) plays a boss shot, to check its camera
	local hook = Instance.new("BindableEvent")
	hook.Name = "TestStoryShot"
	hook.Parent = script
	hook.Event:Connect(function(who, text) shot(who, text, {}) end)
end
local BUSY = { "TrainerRoll", "GrowReady", "AlterReady", "Tutorial", "Offer", "GrowthTransform", "GymReveal", "TrainerStory", "Guide", "LaunchInfo", "LaunchCinematic" }
local function screenFree(forShot: boolean): boolean
	if UIBus.MenuOpen or UIBus.GeneticsUp or inShot then return false end
	if UIBus.LaunchQuietUntil and os.clock() < UIBus.LaunchQuietUntil then return false end -- (5 Dec: the launch toasts first)
	if forShot then
		if UIBus.InTutorial() or onMachine or player:GetAttribute("WindowOpen") or UIBus.CoverOpen(playerGui) then return false end
		if UIBus.GuideUp and UIBus.GuideUp() then return false end
		if player:GetAttribute("RunwayLocked") == true then return false end
		for _, name in ipairs(BUSY) do
			local g = playerGui:FindFirstChild(name)
			if g and g:IsA("LayerCollector") and g.Enabled and (name ~= "Guide" or (UIBus.GuideUp and UIBus.GuideUp())) then return false end
		end
	end
	return true
end

local function seen(key: string): boolean
	local s = Story.StateOf(data())
	return type(s.seen) == "table" and s.seen[key] == true
end
local localSeen = {} -- (until the server's copy comes back)
local function markSeen(key: string)
	localSeen[key] = true
	remote:FireServer("Seen", key)
end
local function done(key: string): boolean return localSeen[key] == true or seen(key) end

------------------------------------------------------------------------
-- The chapter toast and the BEAT <NAME> marker
------------------------------------------------------------------------
local function chapterToast(bully)
	local what = if bully.gym then "Beat " .. bully.name .. " at arm wrestling to open the " .. bully.gymName .. "."
		elseif bully.event then "Beat " .. bully.name .. " at arm wrestling." -- (3 Nov: the Gem Mine's three)
		elseif bully.gains then "Beat " .. bully.name .. " at arm wrestling: your strength goes " .. string.format("x%.2f", bully.gains) .. "." -- (14 Dec replan)
		else "Beat " .. bully.name .. ", the biggest man in town."
	-- (30 Nov, store r2: it drew over the open Store's tabs) the chapter card waits until no window is open
	task.spawn(function()
		local me = game:GetService("Players").LocalPlayer
		while me:GetAttribute("WindowOpen") == true do task.wait(0.3) end
		Notify.Toast("CHAPTER " .. bully.chapter .. " · " .. bully.title, what .. " He's in " .. bully.homeName .. ".", "zap", Colors.Gold, "storychapter")
	end)
end

local marker: BillboardGui? = nil
local markerAnchor: Part? = nil
local markerFor: string? = nil
local function setMarker(bully)
	local id = bully and bully.id or nil
	if id == markerFor then return end
	markerFor = id
	if marker then marker:Destroy() marker = nil end
	if markerAnchor then markerAnchor:Destroy() markerAnchor = nil end
	if not bully or not Story.Spots[bully.id] then return end
	local anchor = Instance.new("Part")
	anchor.Name = "StoryMarker"
	anchor.Anchored, anchor.CanCollide, anchor.CanQuery, anchor.CanTouch, anchor.CastShadow = true, false, false, false, false
	anchor.Transparency = 1
	anchor.Size = Vector3.new(1, 1, 1)
	anchor.Position = Story.Spots[bully.id] + Vector3.new(0, bully.height / 12 + 3, 0)
	anchor.Parent = Workspace
	markerAnchor = anchor
	local bill = New("BillboardGui", { Name = "StoryMarker", Adornee = anchor, Size = UDim2.fromOffset(150, 46), AlwaysOnTop = true,
		LightInfluence = 0, ResetOnSpawn = false, Parent = playerGui })
	local pill = Theme.Panel({ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(0, 0),
		AutomaticSize = Enum.AutomaticSize.XY, Parent = bill }, { Theme.Pad("XS"), Theme.List(Vertical, "XS", Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center) })
	local title = Theme.Text({ LayoutOrder = 1, Text = "Beat " .. bully.name, Font = "Bold", TextSize = "Small", TextColor3 = Colors.Gold, Size = UDim2.fromOffset(0, 16), AutomaticSize = Enum.AutomaticSize.X, Parent = pill })
	Theme.Uppercase(title)
	local dist = Theme.Text({ Name = "Distance", LayoutOrder = 2, Text = "", Font = "Regular", TextSize = "Small", TextColor3 = Colors.Muted, Size = UDim2.fromOffset(0, 14), AutomaticSize = Enum.AutomaticSize.X, Parent = pill })
	local _ = dist
	marker = bill
end

------------------------------------------------------------------------
-- His card (the Rival card's kit pieces: Theme.Panel, Theme.Button Primary / Secondary)
------------------------------------------------------------------------
local cardGui = Theme.ScreenGui({ Name = "StoryCard", Enabled = false, DisplayOrder = 25, Parent = playerGui })
-- (6 Dec founder shift: on the 80% see-through "panel" glass, with no shade behind it, your own shirt showed behind "Win
-- to open the Pro Gym and 1,450 coins") the kit's darker "card" surface, like READY TO GROW
local panel = Theme.Panel({
	Name = "Panel", Piece = "card", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(380, 0), AutomaticSize = Enum.AutomaticSize.Y, Active = true, Parent = cardGui,
}, { Theme.Pad("L"), Theme.List(Vertical, "M", Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Top) })
-- (6 Dec founder shift 2: the "card" surface is 30% see-through; with no shade behind it your own antlers and Coral's
-- body showed through "Win to open the Pro Gym") a centre card over the 3D world is solid
panel.BackgroundTransparency = 0.04
require(game:GetService("ReplicatedStorage").Shared.UI.Kit).FitPopup(panel) -- (9 Dec: one uniform scale per screen; a phone saw it at ~80% of its height)
local header = New("Frame", { Name = "Header", LayoutOrder = 0, Size = UDim2.new(1, 0, 0, Theme.MinTouch), BackgroundTransparency = 1, Parent = panel })
local nameLabel = Theme.Text({ Text = "", Font = "SemiBold", TextSize = "Large", Size = UDim2.new(1, -52, 0, 26), TextXAlignment = Enum.TextXAlignment.Left, Parent = header })
Theme.Uppercase(nameLabel)
local chapterLabel = Theme.Text({ Text = "", Font = "Regular", TextSize = "Small", TextColor3 = Colors.Muted, Size = UDim2.new(1, -52, 0, 18), Position = UDim2.fromOffset(0, 26), TextXAlignment = Enum.TextXAlignment.Left, Parent = header })
local close = Theme.Button("Secondary", { Name = "Close", AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.fromOffset(Theme.MinTouch, Theme.MinTouch), Parent = header }, {})
local closeIcon = New("Frame", { Size = UDim2.fromScale(0.42, 0.42), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1, Parent = close })
Icons.Close(Colors.Text).Parent = closeIcon
local quote = Theme.Text({ LayoutOrder = 1, Text = "", Font = "Regular", TextSize = "Body", TextWrapped = true, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextXAlignment = Enum.TextXAlignment.Left, Parent = panel })
local stakeHead = Theme.Text({ LayoutOrder = 2, Text = "At stake", Font = "SemiBold", TextSize = "Small", TextColor3 = Colors.Muted, Size = UDim2.new(1, 0, 0, 16), TextXAlignment = Enum.TextXAlignment.Left, Parent = panel })
Theme.Uppercase(stakeHead)
local stake = Theme.Text({ LayoutOrder = 3, Text = "", Font = "Regular", TextSize = "Body", TextWrapped = true, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextXAlignment = Enum.TextXAlignment.Left, Parent = panel })
local numbers = New("Frame", { Name = "Numbers", LayoutOrder = 4, Size = UDim2.new(1, 0, 0, 52), BackgroundTransparency = 1, Parent = panel },
	{ Theme.List(Horizontal, "M", Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Top) })
local function numberBox(order, caption)
	local box = Theme.Panel({ LayoutOrder = order, Size = UDim2.new(0.5, -6, 1, 0), Parent = numbers }, { Theme.Pad("S") })
	Theme.Text({ Text = caption, Font = "Regular", TextSize = "Small", TextColor3 = Colors.Muted, Size = UDim2.new(1, 0, 0, 16), TextXAlignment = Enum.TextXAlignment.Left, Parent = box })
	return Theme.Text({ Text = "", Font = "Bold", TextSize = "Large", Size = UDim2.new(1, 0, 0, 24), Position = UDim2.fromOffset(0, 16), TextXAlignment = Enum.TextXAlignment.Left, Parent = box })
end
local youValue = numberBox(1, "Your strength")
local himValue = numberBox(2, "His strength")
local status = Theme.Text({ LayoutOrder = 5, Text = "", Font = "Regular", TextSize = "Small", TextColor3 = Colors.Muted, TextWrapped = true, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextXAlignment = Enum.TextXAlignment.Left, Parent = panel })
local buttons = New("Frame", { Name = "Buttons", LayoutOrder = 6, Size = UDim2.new(1, 0, 0, Theme.MinTouch), BackgroundTransparency = 1, Parent = panel },
	{ Theme.List(Horizontal, "S", Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center) })
local fight = Theme.Button("Primary", { Name = "Wrestle", LayoutOrder = 1, Size = UDim2.new(0.5, -4, 1, 0), Parent = buttons }, {
	Theme.Text({ Name = "Label", Text = "Arm wrestle", Font = "SemiBold", TextSize = "Body", Size = UDim2.fromScale(1, 1) }),
})
local fightLabel = fight:FindFirstChild("Label") :: TextLabel
local later = Theme.Button("Secondary", { Name = "Later", LayoutOrder = 2, Size = UDim2.new(0.5, -4, 1, 0), Parent = buttons }, {
	Theme.Text({ Name = "Label", Text = "Later", Font = "SemiBold", TextSize = "Body", Size = UDim2.fromScale(1, 1) }),
})

local openId, openAt = nil, nil
local function setOpen(id)
	if id == openId then return end
	openId = id
	if id then
		cardGui.Enabled = true
		Audio.PlayUI("Whoosh")
		Theme.Fade(panel, true)
	else
		local tween = Theme.Fade(panel, false)
		if tween then tween.Completed:Connect(function() if not openId then cardGui.Enabled = false end end) else cardGui.Enabled = false end
	end
end

-- strength shown x10, whole numbers (1.84 -> 18)
local function shown(n): string return tostring(math.floor((tonumber(n) or 0) * 10 + 0.5)) end

local function showCard(info)
	local bully = Story.ById[info.id]
	if not bully then return end
	nameLabel.Text = bully.name
	chapterLabel.Text = "Chapter " .. bully.chapter .. " · " .. bully.title
	local compact = Theme.IsCompact()
	quote.Visible = not compact
	stakeHead.Visible = not compact
	local state = info.state
	quote.Text = "\"" .. (if state == "beaten" then bully.rematch else bully.callout[#bully.callout][2]) .. "\""
	if state == "blocking" then
		stake.Text = if bully.gym then "Win to open the " .. bully.gymName .. " and " .. Kit.Format(bully.coins) .. " coins."
				elseif bully.gains then "Win: strength " .. string.format("x%.2f", bully.gains) .. " and " .. Kit.Format(bully.coins) .. " coins." -- (14 Dec replan)
				else "Win " .. Kit.Format(bully.coins) .. " coins."
	elseif state == "kept" then
		stake.Text = (if bully.gym then "The " .. bully.gymName .. " is already yours. " else "") .. "Beat him anyway for " .. Kit.Format(bully.coins) .. " coins."
	else
		stake.Text = "You beat him already. A rematch is just for pride."
	end
	youValue.Text = shown(info.you)
	himValue.Text = shown(info.him)
	local ahead = (tonumber(info.you) or 0) > (tonumber(info.him) or 0)
	youValue.TextColor3 = if ahead then Colors.Green else Colors.Red
	status.Text = if ahead then "You're stronger. Tap fast to win!" -- (4 Nov, owner: tap, not hold)
		else "He's stronger right now. Train your arms, then come back."
	fightLabel.Text = if state == "beaten" then "Rematch" else "Arm wrestle"
	UIBus.PanelOpened("StoryCard")
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	openAt = root and root.Position
	setOpen(info.id)
end

-- (14 Dec replan) the boss fights at the ONE STAGE: from anywhere in the gym you walk there with him first (up to ~5 s),
-- then the match starts (the server allows WRESTLE_RANGE around him or the stage)
local walking = false
local function walkToStage(): ()
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not (humanoid and root) or not Story.Stage then return end
	local spot = Story.Stage + Vector3.new(9.8, 0, 0) -- (your side of his table)
	if (root.Position - spot).Magnitude < 10 then return end
	walking = true
	hold(false)
	local done = false
	local conn = humanoid.MoveToFinished:Connect(function() done = true end)
	local started = os.clock()
	humanoid:MoveTo(spot)
	while not done and os.clock() - started < 5 do
		task.wait(0.1)
		if (root.Position - spot).Magnitude < 4 then break end
		if os.clock() - started > 0.9 and humanoid.MoveDirection.Magnitude < 0.05 then humanoid:MoveTo(spot) end
	end
	conn:Disconnect()
	-- (14 Dec, town-cleanup check of the new hall layout) from the far machine rows (x ~150) the stage in the back hall is
	-- ~160 studs away: 5 s of walking left you ~70 studs short, outside the server's WRESTLE_RANGE, so the match never
	-- started. Still capped at 5 s, then you step the rest of the way to your side of his table.
	if root.Parent and (root.Position - spot).Magnitude > 8 then
		humanoid:MoveTo(root.Position)
		character:PivotTo(CFrame.lookAt(Vector3.new(spot.X, root.Position.Y + 0.5, spot.Z), Vector3.new(Story.Stage.X, root.Position.Y + 0.5, Story.Stage.Z)))
	end
	walking = false
end
fight.Activated:Connect(function()
	local id = openId
	setOpen(nil)
	if id and not walking then
		task.spawn(function()
			walkToStage()
			pendingWrestle = id
			remote:FireServer("Wrestle", id)
		end)
	end
end)
later.Activated:Connect(function() setOpen(nil) end)
close.Activated:Connect(function() setOpen(nil) end)
UIBus.RegisterPanel("StoryCard", function() setOpen(nil) end)
UserInputService.InputBegan:Connect(function(input, processed)
	if not processed and input.KeyCode == Enum.KeyCode.Escape and openId then setOpen(nil) end
end)

------------------------------------------------------------------------
-- YOUR OWN BULLIES (owner, 1 Nov: "make the storyline client sided ... other people cant see multiple bennys ... after the
-- player beats the storyline boss, remove him"). Each bully not beaten yet is a copy on THIS screen only, from the server's
-- template (ReplicatedStorage.StoryBullies: his giant body), with his own table (ReplicatedStorage.StoryTables). He
-- breathes (the idle animation), walks, strikes poses (PoseController); his "Arm Wrestle" prompt is local too.
------------------------------------------------------------------------
local Social = require(Shared.Config.Social)
local IDLE_ANIM, WALK_ANIM = require(Shared:WaitForChild("AnimIds")).Idle, require(Shared:WaitForChild("AnimIds")).Walk -- (5 Dec animation rework)
local templates = ReplicatedStorage:WaitForChild("StoryBullies", 60)
local tableTemplates = ReplicatedStorage:FindFirstChild("StoryTables")
local localTables = Instance.new("Folder")
localTables.Name = "MyStoryTables"
localTables.Parent = Workspace
-- (5 Dec founder shift 3: after Benny's challenge you stood ON his table) these tables are only on this screen, so the
-- server's GO TO spot can't see them and a body can land on top: standing on one (not in a match, not seated), step
-- down beside it, on the side you're nearest to
task.spawn(function()
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	while true do
		task.wait(0.5)
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if root and humanoid and not humanoid.Sit and not root.Anchored and #localTables:GetChildren() > 0 then
			params.FilterDescendantsInstances = { localTables }
			local hit = Workspace:Raycast(root.Position, Vector3.new(0, -(hipOf(humanoid) + root.Size.Y / 2 + 1.5), 0), params)
			local tableModel = hit and hit.Instance:FindFirstAncestorOfClass("Model")
			if tableModel then
				local box, size = tableModel:GetBoundingBox()
				local away = (root.Position - box.Position) * Vector3.new(1, 0, 1)
				away = if away.Magnitude > 0.1 then away.Unit else box.LookVector
				local out = box.Position + away * (math.max(size.X, size.Z) / 2 + 2.5)
				local floorY = box.Position.Y - size.Y / 2
				character:PivotTo(CFrame.lookAt(Vector3.new(out.X, floorY + hipOf(humanoid) + root.Size.Y / 2, out.Z),
					Vector3.new(box.Position.X, floorY + hipOf(humanoid) + root.Size.Y / 2, box.Position.Z)))
			end
		end
	end
end)
local dying = {} -- [id] = true while his defeat plays (he's removed after)
local inMatch: any = nil -- the match on screen (below)

local function playTrack(entry, name: string)
	for key, track in pairs(entry.tracks) do
		if key == name then
			if not track.IsPlaying then track:Play(0.25) end
		elseif track.IsPlaying then
			track:Stop(0.25)
		end
	end
end

local function spawnBully(bully)
	if not templates then return end
	local template = nil
	for _, m in ipairs(templates:GetChildren()) do
		if m:GetAttribute("Bully") == bully.id then template = m end
	end
	if not template then return end -- (the server is still building him)
	local model = template:Clone()
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BaseScript") or d:IsA("ProximityPrompt") then d:Destroy() end
	end
	-- (8 Dec: Benny's MessyHair came over from the template with no weld: on this client it fell through the floor, he
	-- stood bald, and his model measured 134 studs tall, which sent every story camera far away or into the ground) any
	-- accessory without a weld is welded to the head where it sits
	local cloneHead = model:FindFirstChild("Head") :: BasePart?
	for _, a in ipairs(model:GetChildren()) do
		local h = a:IsA("Accessory") and a:FindFirstChild("Handle")
		if h and h:IsA("BasePart") and cloneHead then
			local welded = false
			for _, d in ipairs(h:GetChildren()) do
				if (d:IsA("JointInstance") or d:IsA("WeldConstraint")) and (d :: any).Part0 and (d :: any).Part1 then welded = true end
			end
			if not welded then
				h.Anchored = false
				h.CanCollide = false
				local w = Instance.new("WeldConstraint")
				w.Part0 = cloneHead
				w.Part1 = h
				w.Parent = h
			end
		end
	end
	model:SetAttribute("StoryLocal", true)
	local root = model:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then model:Destroy() return end
	root.Anchored = true
	model.Parent = Workspace:FindFirstChild("NPCs") or Workspace
	-- (29 Nov) the server swaps the boss's hair on the template after the hair model loads (GymGoerService.bossHair), often
	-- after this copy was made: keep the copy's accessories in step with the template's, or he wears the default MessyHair
	local function syncAccessories()
		if not model.Parent then return end
		local want = {}
		for _, a in ipairs(template:GetChildren()) do
			if a:IsA("Accessory") then want[a.Name] = a end
		end
		for _, a in ipairs(model:GetChildren()) do
			if a:IsA("Accessory") and not want[a.Name] then a:Destroy() end
		end
		local hum = model:FindFirstChildOfClass("Humanoid")
		for name, a in pairs(want) do
			if not model:FindFirstChild(name) then
				local c = a:Clone()
				for _, d in ipairs(c:GetDescendants()) do
					-- (its old weld points at the template's head)
					if d:IsA("BaseScript") or ((d:IsA("JointInstance") or d:IsA("WeldConstraint"))
						and not ((d.Part0 == nil or d.Part0:IsDescendantOf(c)) and (d.Part1 == nil or d.Part1:IsDescendantOf(c)))) then
						d:Destroy()
					end
				end
				-- weld it by hand at the template's offset: AddAccessory finds no matching attachment on these heads
				local h, th, mh = c:FindFirstChild("Handle"), template:FindFirstChild("Head"), model:FindFirstChild("Head")
				if h and h:IsA("BasePart") and a:FindFirstChild("Handle") and th and mh then
					h.Anchored = false
					h.CanCollide = false
					h.CFrame = mh.CFrame * th.CFrame:ToObjectSpace(a.Handle.CFrame)
					local w = Instance.new("WeldConstraint")
					w.Part0 = mh
					w.Part1 = h
					w.Parent = h
					c.Parent = model
				elseif hum then
					hum:AddAccessory(c)
				else
					c.Parent = model
				end
			end
		end
	end
	syncAccessories()
	local added = template.ChildAdded:Connect(function() task.defer(syncAccessories) end)
	local removed = template.ChildRemoved:Connect(function() task.defer(syncAccessories) end)
	model.Destroying:Connect(function() added:Disconnect() removed:Disconnect() end)
	local entry = { model = model, home = model:GetPivot(), tracks = {} }
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	local animator = humanoid and (humanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator", humanoid))
	if animator then
		local rigSet = require(Shared:WaitForChild("AnimIds")).For(humanoid) -- (16 Dec, R6)
		for name, id in pairs({ Idle = IDLE_ANIM, Walk = WALK_ANIM }) do
			local a = Instance.new("Animation")
			a.AnimationId = rigSet[name] or id
			local ok, track = pcall(function() return animator:LoadAnimation(a) end)
			if ok and track then
				track.Looped = true
				track.Priority = if name == "Walk" then Enum.AnimationPriority.Movement else Enum.AnimationPriority.Idle
				entry.tracks[name] = track
			end
		end
		playTrack(entry, "Idle")
	end
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "StoryPrompt"
	prompt.ActionText = "Arm Wrestle"
	prompt.ObjectText = bully.name
	prompt.MaxActivationDistance = math.min(Story.PromptDistance, PromptGate.Distance) -- (16 Dec: 8 studs)
	prompt.RequiresLineOfSight = false
	prompt.HoldDuration = 0
	prompt.Parent = root
	local function openCard()
		if inMatch or inShot or dying[bully.id] or UIBus.MomentOn() then return end
		remote:FireServer("Card", bully.id)
	end
	prompt.Triggered:Connect(openCard)
	entry.prompt = prompt
	local tableTemplate = tableTemplates and tableTemplates:FindFirstChild("BullyTable_" .. bully.id)
	if tableTemplate then
		entry.table = tableTemplate:Clone()
		-- (live playtest, 2 Nov: "Sit down / Arm wrestle" on his table did nothing) the stools can't be sat on: the server
		-- never sees this local table
		-- (7 Dec, owner: the two stools still showed their own "Benny / Arm Wrestle" prompts, and they stayed up during the
		-- match) the copy's stool prompts are removed: his one StoryPrompt (off in a match) is the only way in
		for _, d in ipairs(entry.table:GetDescendants()) do
			if d:IsA("ProximityPrompt") then
				d:Destroy()
			elseif d:IsA("Seat") then
				d.Disabled = true
			end
		end
		entry.table.Parent = localTables
	end
	entry.prompt.Enabled = false -- (14 Dec: the roaming boss carries the ARM WRESTLE prompt)
	entry.scene = 0
	mine[bully.id] = entry
end

local function removeBully(id: string)
	local entry = mine[id]
	mine[id] = nil
	if not entry then return end
	if entry.model then entry.model:Destroy() end
	if entry.table then entry.table:Destroy() end
	setRoamerHidden(id, false) -- (14 Dec: he roams on your screen again)
end

local function syncBullies(d)
	for _, bully in ipairs(Story.Bullies) do
		local want = Story.On() and Story.Available(bully) and not Story.Beaten(d, bully.id) -- (3 Nov: the Gem Mine's wait for the update)
		if want and not mine[bully.id] and not dying[bully.id] then
			spawnBully(bully)
		elseif not want and mine[bully.id] and not dying[bully.id] then
			removeBully(bully.id)
		end
	end
end

-- (14 Dec replan) who stands at the stage on this screen: the next boss you can fight (Story.Current, need met), plus any
-- boss in a scene, match or defeat. Everyone else is away from the stage (model + table out of the world) and roams.
local stageTable: Model? = nil
local function onStage(id: string, entry): boolean
	if (entry.scene or 0) > 0 or dying[id] or (inMatch and inMatch.id == id) then return true end
	local d = data()
	local current = d and Story.Current(d)
	return current ~= nil and current.id == id and Story.NeedMet(d, current)
end
local function refreshStage()
	local any = false
	-- (16 Dec, owner: "the arm wrestling table is still flickering and overlapping") every boss's table sits on the same
	-- stage spot: two bosses wanted at once (one in a scene, the next one ready) stacked two tables (and two bodies) in
	-- one place. Only ONE boss stands at the stage: the one in your match, else one in a defeat / scene, else the next.
	local winner, best = nil, 0
	for id, entry in pairs(mine) do
		if onStage(id, entry) then
			local rank = if inMatch and inMatch.id == id then 4 elseif dying[id] then 3 elseif (entry.scene or 0) > 0 then 2 else 1
			if rank > best then winner, best = id, rank end
		end
	end
	for id, entry in pairs(mine) do
		local want = id == winner
		any = any or want
		local folder = Workspace:FindFirstChild("NPCs") or Workspace
		if want and entry.model.Parent == nil then
			entry.model:PivotTo(entry.home)
			entry.model.Parent = folder
		elseif not want and entry.model.Parent ~= nil then
			entry.model.Parent = nil
		end
		if entry.table then entry.table.Parent = if want then localTables else nil end
		entry.prompt.Enabled = want and not (inMatch and inMatch.id == id)
		setRoamerHidden(id, want)
	end
	-- the empty stage still shows its table
	if not stageTable and tableTemplates and tableTemplates:FindFirstChild("BullyTable_Benny") then
		local t = tableTemplates.BullyTable_Benny:Clone()
		for _, dd in ipairs(t:GetDescendants()) do
			if dd:IsA("ProximityPrompt") then dd:Destroy() elseif dd:IsA("Seat") then dd.Disabled = true end
		end
		t.Name = "StageTable"
		stageTable = t
	end
	if stageTable then stageTable.Parent = if any then nil else localTables end
end
local function sceneOn(id: string, on: boolean)
	local entry = mine[id]
	if not entry then return end
	entry.scene = math.max(0, (entry.scene or 0) + (if on then 1 else -1))
	refreshStage()
end

-- the roaming bosses: an ARM WRESTLE prompt (unbeaten ones) and a name tag: NEXT BOSS (glows), BEATEN, or the
-- Growth Spurt he needs
local tagGui = Instance.new("Folder")
tagGui.Name = "BossTags"
tagGui.Parent = playerGui
local tagBars = {} -- [bully id] = the bar's set(fraction)
local tauntAt = {} -- [bully id] = os.clock() of his last gate taunt
local function bossTag(bully, r: Model): BillboardGui?
	local head = r:FindFirstChild("Head") :: BasePart?
	if not head then return nil end
	local bill = tagGui:FindFirstChild(bully.id) :: BillboardGui?
	if not bill then
		local b = Instance.new("BillboardGui")
		b.Name = bully.id
		-- (owner, 16 Dec: "its only suppose to display when ur close to it") sized in studs (no ballooning at range),
		-- hidden behind walls, the full tag within TAG_NEAR, his name only out to TAG_FAR, nothing past that
		b.Size = UDim2.fromScale(5.4, 1.8)
		b.StudsOffsetWorldSpace = Vector3.new(0, 3.2, 0)
		b.MaxDistance = 45
		b.AlwaysOnTop = false
		b.LightInfluence = 0
		b.ResetOnSpawn = false
		local function label(name: string, y: number, h: number, size: number): TextLabel
			local t = Instance.new("TextLabel")
			t.Name = name
			t.BackgroundTransparency = 1
			t.Size = UDim2.fromScale(1, h / 70)
			t.Position = UDim2.fromScale(0, y / 70)
			t.Font = Enum.Font.FredokaOne
			t.TextScaled = true
			t.TextColor3 = Color3.new(1, 1, 1)
			local stroke = Instance.new("UIStroke")
			stroke.Thickness = 2
			stroke.Color = Color3.fromHex("#0B0E14")
			stroke.Parent = t
			t.Parent = b
			return t
		end
		label("Name", 0, 24, 20).Text = string.upper(bully.name)
		-- (15 Dec, Silver's Gym item 7) his TOTAL, the state in plain outlined text (no pill) and a LOADLINE bar to the total
		label("Title", 22, 14, 13).Text = if bully.need.total then (require(Shared.Config.LiftRanks).Commas(bully.need.total) .. " LB TOTAL") else (bully.title or "")
		label("Chip", 37, 15, 13)
		local track, set = require(Shared.UI.Loadline).Bar({ Name = "Bar", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 56 / 70),
			Size = UDim2.fromScale(150 / 210, 8 / 70), Visible = false, Parent = b }, Color3.fromHex("#E5484D"), 10)
		tagBars[bully.id] = set
		b.Parent = tagGui
		bill = b
	end
	if bill then bill.Adornee = head end
	return bill
end
task.spawn(function()
	while true do
		task.wait(0.5)
		pcall(function()
			refreshStage()
			local d = data()
			if not d or not Story.On() then return end
			local current = Story.Current(d)
			for _, bully in ipairs(Story.Bullies) do
				local r = roamerOf(bully.id)
				local old = tagGui:FindFirstChild(bully.id) :: BillboardGui?
				-- (18 Dec, owner: "even when i have growth spurt 1, it says locked but i press f and i can arm wrestle with him")
				-- his ARM WRESTLE prompt's words follow the server's rule (Story.NeedMet) on EVERY tick, also while his roaming
				-- body is hidden on this screen (he waits at his table after Growth Spurt 1): the branch below skipped that and
				-- left "Locked · Growth Spurt 1" on the prompt you pressed
				do
					local hrp = r and r:FindFirstChild("HumanoidRootPart")
					local bp = hrp and hrp:FindFirstChild("BossPrompt")
					if bp then
						local ok0 = Story.Beaten(d, bully.id) or Story.NeedMet(d, bully)
						local need0, total0 = bully.need.total or 0, Story.TotalOf(d)
						local act0 = if ok0 then "Arm Wrestle"
							elseif total0 < need0 then "Locked · " .. require(Shared.Config.LiftRanks).Commas(need0 - total0) .. " lb to go"
							else "Locked · Growth Spurt " .. tostring(bully.need.spurts or 0)
						if bp.ActionText ~= act0 then bp.ActionText = act0 end
						lockedNow[bully.id] = not ok0
					end
				end
				if not r or roamerHidden[bully.id] then
					if old then old.Enabled = false end
					local h = r and r:FindFirstChild("NextBossGlow")
					if h then h:Destroy() end
					continue
				end
				-- (16 Dec, owner on Benny: "There is 2 nametags texts too, just keep the one in 2nd pic") no boss tag stack over
				-- him any more: only his own italic NameTag (NpcService). His state goes on his ARM WRESTLE prompt instead.
				if old then old:Destroy() end
				local beaten = Story.Beaten(d, bully.id)
				local isNext = not beaten and current ~= nil and current.id == bully.id
				local gold = Color3.fromHex("#F6C75A")
				local needTotal = bully.need.total or 0
				local total = Story.TotalOf(d)
				local met = Story.NeedMet(d, bully)
				local short = not beaten and not met and total < needTotal
				local action = if beaten or met then "Arm Wrestle"
					elseif short then "Locked · " .. require(Shared.Config.LiftRanks).Commas(needTotal - total) .. " lb to go"
					else "Locked · Growth Spurt " .. tostring(bully.need.spurts or 0)
				lockedNow[bully.id] = not (beaten or met)
				local e = mine[bully.id]
				if e and e.prompt and e.prompt.Parent and e.prompt.ActionText ~= action then e.prompt.ActionText = action end
				-- his one-line taunt when you walk near him still locked (once a minute)
				local me = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
				if bully.gate and not beaten and not met and me and (me.Position - r:GetPivot().Position).Magnitude < 12
					and os.clock() - (tauntAt[bully.id] or -999) > 60 then
					tauntAt[bully.id] = os.clock()
					bubble(bully.id, bully.gate, 4)
				end
				-- the next boss glows (one soft gold outline)
				local glow = r:FindFirstChild("NextBossGlow")
				if isNext and not glow then
					local h = Instance.new("Highlight")
					h.Name = "NextBossGlow"
					h.FillTransparency = 1
					h.OutlineColor = gold
					h.OutlineTransparency = 0.25
					h.DepthMode = Enum.HighlightDepthMode.Occluded
					h.Parent = r
				elseif not isNext and glow then
					glow:Destroy()
				end
				-- his ARM WRESTLE prompt (not once he's beaten)
				local root = r:FindFirstChild("HumanoidRootPart")
				local prompt = root and root:FindFirstChild("BossPrompt")
				if root and not prompt and not beaten then
					local p = Instance.new("ProximityPrompt")
					p.Name = "BossPrompt"
					p.ActionText = action
					p.ObjectText = bully.name
					p.MaxActivationDistance = PromptGate.Distance -- (16 Dec: was 16, showed over the flat bench)
					p.RequiresLineOfSight = false -- (it sits inside his own body: a sight check could block it on himself)
					p.HoldDuration = 0
					p.Triggered:Connect(function()
						if inMatch or inShot or dying[bully.id] or UIBus.MomentOn() then return end
						remote:FireServer("Card", bully.id)
					end)
					p.Parent = root
					local id = bully.id
					PromptGate.Add(p, function() return lockedNow[id] == true and PromptGate.Tutorial() end)
				elseif prompt and beaten then
					prompt:Destroy()
				elseif prompt and prompt.ActionText ~= action then
					prompt.ActionText = action
				end
			end
		end)
	end
end)

-- the points to walk through so the straight line never crosses his table (its box + a body's width); a target inside
-- that box moves out to its nearer long side
local function aroundTable(entry, from: Vector3, to: Vector3): { Vector3 }
	local t = entry.table
	if not (t and t.Parent) then return { to } end
	local cf, size = t:GetBoundingBox()
	local hx, hz = size.X / 2 + 1.5, size.Z / 2 + 1.5
	local a, b = cf:PointToObjectSpace(from), cf:PointToObjectSpace(to)
	local side = if (a.Z + b.Z) < 0 then -1 else 1
	if math.abs(b.X) < hx and math.abs(b.Z) < hz then b = Vector3.new(b.X, b.Y, side * hz) end
	local u0, u1 = 0, 1
	for _, ax in ipairs({ { a.X, b.X, hx }, { a.Z, b.Z, hz } }) do
		local p, d, h = ax[1], ax[2] - ax[1], ax[3]
		if math.abs(d) < 1e-6 then
			if math.abs(p) >= h then u0 = 2 end
		else
			local e0, e1 = (-h - p) / d, (h - p) / d
			if e0 > e1 then e0, e1 = e1, e0 end
			u0, u1 = math.max(u0, e0), math.min(u1, e1)
		end
	end
	local function world(v: Vector3): Vector3
		local w = cf:PointToWorldSpace(v)
		return Vector3.new(w.X, from.Y, w.Z)
	end
	if u0 >= u1 then return { world(b) } end
	-- along the near long side: round a corner only when that end is past the table's end
	local points = {}
	local z = side * hz
	if math.abs(a.X) >= hx then table.insert(points, world(Vector3.new(if a.X < 0 then -hx else hx, 0, z))) else table.insert(points, world(Vector3.new(a.X, 0, z))) end
	if math.abs(b.X) >= hx then table.insert(points, world(Vector3.new(if b.X < 0 then -hx else hx, 0, z))) end
	table.insert(points, world(b))
	return points
end

-- he walks to a point on this screen (his root free for the walk, anchored again after)
local function walkTo(entry, target: Vector3, seconds: number)
	local model = entry.model
	local root = model:FindFirstChild("HumanoidRootPart") :: BasePart?
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	if not (root and humanoid) then return end
	root.Anchored = false
	-- (6 Dec, owner: "benny keeps getting on top of the arm wresting table") the spawn is on the far side of his table, so a
	-- straight MoveTo stepped him onto the stool and then the table top. He can't jump or climb, and walks round the table
	humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
	humanoid:SetStateEnabled(Enum.HumanoidStateType.Climbing, false)
	playTrack(entry, "Walk")
	local t0 = os.clock()
	for _, point in ipairs(aroundTable(entry, root.Position, target)) do
		humanoid:MoveTo(point)
		while os.clock() - t0 < seconds and model.Parent do
			if ((point - root.Position) * Vector3.new(1, 0, 1)).Magnitude < 1.6 then break end
			task.wait(0.1)
		end
	end
	humanoid:MoveTo(root.Position)
	playTrack(entry, "Idle")
end

-- his first words to a new player: he walks over, talks, walks back (owner: "while the player can still move")
local function approach(bully)
	local entry = mine[bully.id]
	local me = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not (entry and me) then return end
	if not entry.model.Parent then -- (14 Dec: he's roaming, not at the stage: he says it where he is)
		hold(true)
		talk(bully.meet, bully.id)
		hold(false)
		return
	end
	hold(true)
	local root = entry.model:FindFirstChild("HumanoidRootPart") :: BasePart
	local away = (root.Position - me.Position) * Vector3.new(1, 0, 1)
	if away.Magnitude < 0.1 then away = Vector3.new(0, 0, 1) end
	walkTo(entry, me.Position + away.Unit * Story.ApproachStop, 7)
	-- face you, puff up, talk
	root.Anchored = true
	local lookAt = Vector3.new(me.Position.X, root.Position.Y, me.Position.Z)
	entry.model:PivotTo(CFrame.lookAt(root.Position, lookAt) * root.CFrame:ToObjectSpace(entry.model:GetPivot()))
	entry.model:SetAttribute("Pose", "MostMuscular")
	Audio.PlayUI("HofThump")
	task.delay(1.6, function() if entry.model.Parent then entry.model:SetAttribute("Pose", nil) end end)
	talk(bully.meet, bully.id)
	task.wait(0.6)
	if entry.model.Parent then
		walkTo(entry, entry.home.Position, 9)
		root.Anchored = true
		entry.model:PivotTo(entry.home)
	end
	hold(false)
end

------------------------------------------------------------------------
-- THE MATCH on this screen: the server runs it (strength decides); here you and he sit at HIS table, his copy and a copy
-- of you (your real body waits, hidden, where you stood), a slow cinematic camera around the table, the battle music
------------------------------------------------------------------------
local armRemote = Remotes:WaitForChild("ArmWrestle", 30) :: RemoteEvent

local function seat(model: Model, stool: BasePart, center: Vector3)
	local root = model:FindFirstChild("HumanoidRootPart") :: BasePart?
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	if not root then return end
	local scale = 1
	if humanoid then scale = math.clamp((hipOf(humanoid) + root.Size.Y / 2) / 3, 0.55, 3) end
	local facing = CFrame.lookAt(stool.Position, Vector3.new(center.X, stool.Position.Y, center.Z))
	root.Anchored = true
	model:PivotTo(facing * CFrame.new(0, Social.ArmWrestle.SeatedRootY * scale, 0) * root.CFrame:ToObjectSpace(model:GetPivot()))
end

local function copyOfMe(): Model?
	local character = player.Character
	if not character then return nil end
	local was = character.Archivable
	character.Archivable = true
	local ok, copy = pcall(function() return character:Clone() end)
	character.Archivable = was
	if not ok or not copy then return nil end
	for _, d in ipairs(copy:GetDescendants()) do
		if d:IsA("BaseScript") or d:IsA("Sound") or d:IsA("ProximityPrompt") or d:IsA("BillboardGui") then d:Destroy() end
		if d:IsA("BasePart") then d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch = false, false, false, false end
	end
	local humanoid = copy:FindFirstChildOfClass("Humanoid")
	if humanoid then humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end
	copy.Name = "StoryYou"
	return copy
end

local function endMatch()
	local m = inMatch
	if not m then return end
	inMatch = nil
	if m.restoreHud then m.restoreHud() end
	if m.camConn then m.camConn:Disconnect() end
	if m.hideConn then m.hideConn:Disconnect() end
	if m.music then Audio.StopLoop(m.music, 0.8) end
	if m.me then m.me:Destroy() end
	-- your real body back (it waited, hidden, where you stood)
	local character = player.Character
	if character then
		for d, value in pairs(m.hidden) do
			if d.Parent then (d :: any).LocalTransparencyModifier = value end
		end
		for tag, was in pairs(m.tags) do
			if tag.Parent then tag.Enabled = was end
		end
		local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if root and m.anchored then root.Anchored = false end
	end
	local entry = mine[m.id]
	if entry and entry.model.Parent and not dying[m.id] then
		CollectionService:RemoveTag(entry.model, "ArmWrestleRookie")
		entry.model:SetAttribute("ArmWrestleSide", nil)
		entry.model:SetAttribute("ArmWrestleTable", nil)
		entry.model:PivotTo(entry.home)
	end
	if entry and entry.table then
		entry.table:SetAttribute("AwState", "idle")
		entry.table:SetAttribute("AwMeter", 0)
		entry.table:SetAttribute("AwWinner", 0)
	end
	if entry and entry.inMatchScene then entry.inMatchScene = nil sceneOn(m.id, false) end -- (14 Dec: off the stage again)
	local camera = Workspace.CurrentCamera
	camera.CameraType = Enum.CameraType.Custom
	camera.FieldOfView = m.fov or 70
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then camera.CameraSubject = humanoid end
	-- (6 Dec founder shift 2: after beating Coral the camera came back low and side-on, 7 studs off, with your own arm
	-- filling the bottom of the screen and a palm trunk across the middle) the view turns to behind you, looking past you
	-- at the table (only the direction sticks in the Custom camera)
	local backRoot = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if backRoot then
		local flat = Vector3.new(backRoot.CFrame.LookVector.X, 0, backRoot.CFrame.LookVector.Z)
		if flat.Magnitude > 0.01 then
			local at = backRoot.Position + Vector3.new(0, 1.5, 0)
			camera.CFrame = CFrame.lookAt(at - flat.Unit * 12 + Vector3.new(0, 4.5, 0), at)
		end
	end
	pcall(Audio.Duck, 1, 0.8)
	hold(false)
end

local function startMatch(id: string)
	local entry = mine[id]
	if entry and not inMatch and not entry.inMatchScene then entry.inMatchScene = true sceneOn(id, true) end -- (14 Dec: at the stage for the match)
	local tbl = entry and entry.table
	local top = tbl and tbl:FindFirstChild("Top") :: BasePart?
	local s1, s2 = tbl and tbl:FindFirstChild("Stool1") :: BasePart?, tbl and tbl:FindFirstChild("Stool2") :: BasePart?
	if not (entry and top and s1 and s2) or inMatch then return end
	hold(true)
	local camera = Workspace.CurrentCamera
	local m = { id = id, hidden = {}, tags = {}, fov = camera.FieldOfView, started = os.clock() }
	inMatch = m
	-- (live playtest, 2 Nov: Coach Dex's box covered the TAP button and the runway card the bar) the HUD steps away for the
	-- match: only the match's own screen (SocialClient's ArmWrestle) and the story's captions stay
	-- (his card and a runway invite are done with: switched off first, so the HUD's return doesn't bring them back)
	for _, name in ipairs({ "StoryCard", "RunwayInvite" }) do
		local screen = playerGui:FindFirstChild(name)
		if screen and screen:IsA("ScreenGui") then screen.Enabled = false end
	end
	-- (10 Dec, owner: "while arm wrestling, the top bar shouldnt disappear") the top bar stays (TopbarPlus' Topbar* screens:
	-- EXP, music; our TopTiles row: TOP, PASS, DAILY, SETTINGS), like on a machine; the rest of the HUD still steps away
	m.restoreHud = hideHud({ ArmWrestle = true, StoryCaption = true, StoryScene = true, StoryTitle = true, Freecam = true, TopBar = true })
	local center = top.Position
	-- him on his stool, a copy of you on yours (ArmWrestleClient poses both: tag ArmWrestleRookie, sides 1 and 2)
	seat(entry.model, s2, center)
	entry.model:SetAttribute("ArmWrestleSide", 2)
	entry.model:SetAttribute("ArmWrestleTable", tbl.Name)
	CollectionService:AddTag(entry.model, "ArmWrestleRookie")
	local me = copyOfMe()
	if me then
		me.Parent = Workspace
		seat(me, s1, center)
		me:SetAttribute("ArmWrestleSide", 1)
		me:SetAttribute("ArmWrestleTable", tbl.Name)
		CollectionService:AddTag(me, "ArmWrestleRookie")
		m.me = me
	end
	-- your real body waits where you stood: still and hidden on this screen
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if root and not root.Anchored then
		root.Anchored = true
		m.anchored = true
	end
	if character then
		local function hide()
			for _, d in ipairs(character:GetDescendants()) do
				if (d:IsA("BasePart") or d:IsA("Decal")) and (d :: any).LocalTransparencyModifier ~= 1 then
					if m.hidden[d] == nil then m.hidden[d] = (d :: any).LocalTransparencyModifier end -- (its own value, put back after)
					(d :: any).LocalTransparencyModifier = 1
				elseif d:IsA("BillboardGui") and d.Enabled then
					-- (26 Nov bug hunt: the hidden body's name + title tags floated in mid-air beside the table)
					if m.tags[d] == nil then m.tags[d] = true end
					d.Enabled = false
				end
			end
		end
		hide()
		m.hideConn = RunService.Heartbeat:Connect(hide)
	end
	-- the battle music over the ducked town, and the camera: a slow arc round the table, tighter as it gets close
	pcall(Audio.Duck, 0.15, 0.5)
	m.music = Audio.Loop("StoryBattle", SoundService)
	local axis = (s2.Position - s1.Position) * Vector3.new(1, 0, 1)
	axis = if axis.Magnitude > 0.1 then axis.Unit else Vector3.new(1, 0, 0)
	local side = axis:Cross(Vector3.yAxis)
	-- (8 Dec, owner on a new account: "my camera moved very far and it was even outside the building", Benny and Coral)
	-- his size is capped for the camera, and every frame a ray from the table pulls the lens in short of any wall (small
	-- props are skipped). Every boss match uses this one camera.
	local tall = math.clamp(entry.model:GetExtentsSize().Y, 5, 12)
	local look0 = center + Vector3.new(0, tall * 0.28, 0)
	local camSkip = { entry.model, tbl }
	if me then table.insert(camSkip, me) end
	if character then table.insert(camSkip, character) end
	for _, plr in ipairs(game:GetService("Players"):GetPlayers()) do if plr.Character then table.insert(camSkip, plr.Character) end end
	local camRay = RaycastParams.new()
	camRay.FilterType = Enum.RaycastFilterType.Exclude
	local function inside(eye: Vector3): Vector3
		local skip = table.clone(camSkip)
		local toEye = eye - look0
		for _ = 1, 5 do
			camRay.FilterDescendantsInstances = skip
			local hit = Workspace:Raycast(look0, toEye, camRay)
			if not hit then return eye end
			local p = hit.Instance
			if p:IsA("BasePart") and math.max(p.Size.X, p.Size.Y, p.Size.Z) > 6 and p.Transparency < 0.9 then
				return look0 + toEye.Unit * math.max(hit.Distance - 1.2, 3)
			end
			table.insert(skip, p)
		end
		return eye
	end
	camera.CameraType = Enum.CameraType.Scriptable
	local swoopFrom = camera.CFrame
	local still = calm()
	m.camConn = RunService.RenderStepped:Connect(function(dt)
		local t = os.clock() - m.started
		local meter = tonumber(tbl:GetAttribute("AwMeter")) or 0
		local state = tbl:GetAttribute("AwState") or "idle"
		local tension = if state == "live" then math.abs(meter) else 0
		local ang = if still then 0 else math.sin(t * 0.35) * math.rad(14)
		local dist = tall * 1.45 + 6 - tension * 2.5
		local dir = CFrame.Angles(0, ang, 0):VectorToWorldSpace(side)
		local eye = look0 + dir * dist + Vector3.new(0, tall * 0.18 + 1.5, 0) - axis * (meter * 1.5)
		-- (5 Dec, founder shift 3: the round TAP button sat on the arms) aim below the table so it rides above the button
		eye = inside(eye)
		if eye.Y < center.Y + 1 then eye = Vector3.new(eye.X, center.Y + 1, eye.Z) end -- (8 Dec: never below the table top)
		local cf = CFrame.lookAt(eye, look0 - Vector3.new(0, tall * 0.45, 0))
		if t < 0.9 and not still then
			local k = t / 0.9
			k = k * k * (3 - 2 * k)
			cf = swoopFrom:Lerp(cf, k)
		end
		if state == "live" and not still then shakeAmount = math.max(shakeAmount, tension * 0.12) end
		camera.CFrame = cf * shakeOffset(dt)
		camera.FieldOfView = 58 - tension * 6
		camera.Focus = CFrame.new(look0)
	end)
	-- safety: never stuck in the match view
	task.delay(30, function() if inMatch == m then endMatch() end end)
end

-- the server's match messages drive his table on this screen (ArmWrestleClient animates from these attributes)
if armRemote then
	armRemote.OnClientEvent:Connect(function(kind, info)
		if kind ~= "State" or type(info) ~= "table" or not inMatch then return end
		local entry = mine[inMatch.id]
		local tbl = entry and entry.table
		if not tbl then return end
		local state = info.state
		if state == "idle" then
			if not inMatch.resulting then endMatch() end
			return
		end
		tbl:SetAttribute("AwState", state)
		-- (the server's meter: + = your side winning for side 1)
		local meter = (tonumber(info.meter) or 0) * (if info.side == -1 then -1 else 1)
		tbl:SetAttribute("AwMeter", math.clamp(meter, -1, 1))
		if state == "countdown" and info.countdown and info.countdown > 0 then Audio.PlayUI("ArmCountdown")
		elseif state == "live" and info.countdown == 0 then Audio.PlayUI("ArmGo") end
		if state == "result" then
			inMatch.resulting = true
			tbl:SetAttribute("AwWinner", if info.draw then 0 elseif info.won then 1 else 2)
		end
	end)
end

------------------------------------------------------------------------
-- Results
------------------------------------------------------------------------
-- his fall (a first win, owner: "after the player beats the storyline boss, remove him"): the slam, a shockwave, the music
-- turns heroic, VICTORY; then a close shot as he topples off his stool, hits the floor in a cloud of dust and breaks up in
-- gold sparks; he and his table are gone from your screen for good. 5 s or less, a tap skips the rest.
local function defeat(bully)
	local entry = mine[bully.id]
	if not entry then return end
	dying[bully.id] = true
	local model = entry.model
	local camera = Workspace.CurrentCamera
	local still = calm()
	local tbl = entry.table
	local top = tbl and tbl:FindFirstChild("Top") :: BasePart?
	local center = if top then top.Position else model:GetPivot().Position
	local restoreHud = hideHud({ StoryTitle = true })
	-- the slam lands (ArmWrestleClient), the impact
	task.wait(0.3)
	burst(center + Vector3.new(0, 0.4, 0), "impact", 1.2)
	shake(1.1)
	Audio.PlayUI("HofBoom")
	Audio.PlayUI("CrowdOoh")
	if inMatch and inMatch.music then Audio.StopLoop(inMatch.music, 0.4) inMatch.music = nil end
	Audio.PlayUI("StoryVictory")
	task.delay(0.5, function() Audio.PlayUI("HofCheer") end)
	bigTitle("VICTORY!", bully.name .. " is beaten")
	say(bully.id, bully.defeat)
	task.wait(1.4)
	-- the fall: off the stool, backwards, onto the floor
	local skipped = false
	local tapConn = UserInputService.InputBegan:Connect(function(input)
		if Story.Skippable ~= true then return end -- (2 Nov: his fall plays to the end)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1
			or input.KeyCode == Enum.KeyCode.Space or input.KeyCode == Enum.KeyCode.ButtonA then skipped = true end
	end)
	if inMatch and inMatch.camConn then inMatch.camConn:Disconnect() inMatch.camConn = nil end
	CollectionService:RemoveTag(model, "ArmWrestleRookie")
	local start = model:GetPivot()
	local tall = math.max(model:GetExtentsSize().Y, 4)
	local back = -start.LookVector * Vector3.new(1, 0, 1)
	back = if back.Magnitude > 0.1 then back.Unit else Vector3.new(0, 0, 1)
	local pivotAt = start.Position - Vector3.new(0, tall * 0.25, 0) + back * 0.8
	local axisRight = back:Cross(Vector3.yAxis)
	local eye = center + axisRight * (tall * 1.4) + back * (tall * 0.4) + Vector3.new(0, tall * 0.35, 0)
	local landed = false
	local t0 = os.clock()
	while not skipped do
		local t = os.clock() - t0
		if t > 2.2 then break end
		local k = math.clamp(t / 0.75, 0, 1)
		k = k * k -- (falls faster and faster)
		if not still then
			local rot = CFrame.new(pivotAt) * CFrame.fromAxisAngle(axisRight, -math.rad(82) * k) * CFrame.new(-pivotAt)
			model:PivotTo(rot * start - Vector3.new(0, tall * 0.18 * k, 0))
		end
		if k >= 1 and not landed then
			landed = true
			Audio.PlayUI("FloorThud")
			Audio.PlayUI("HofThump")
			burst(pivotAt - Vector3.new(0, tall * 0.2, 0) + back * (tall * 0.4), "dust", 1.6)
			shake(0.8)
			-- he breaks up in gold
			for _, part in ipairs(model:GetDescendants()) do
				if part:IsA("BasePart") then TweenService:Create(part, TweenInfo.new(1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { LocalTransparencyModifier = 1 }):Play()
				elseif part:IsA("Decal") then TweenService:Create(part, TweenInfo.new(1.1), { Transparency = 1 }):Play() end
			end
			local root = model:FindFirstChild("HumanoidRootPart")
			if root then burst((root :: BasePart).Position, "gold", 1.3) end
			Audio.PlayUI("HofSoulShimmer")
		end
		camera.CameraType = Enum.CameraType.Scriptable
		camera.CFrame = CFrame.lookAt(eye, model:GetPivot().Position) * shakeOffset(1 / 60)
		camera.Focus = CFrame.new(model:GetPivot().Position)
		RunService.RenderStepped:Wait()
	end
	tapConn:Disconnect()
	restoreHud()
	-- gone for good on this screen, with his table (a dust puff where the table stood)
	if tbl and top then burst(top.Position, "dust", 1.2) end
	dying[bully.id] = nil
	removeBully(bully.id)
end

local function onResult(info)
	local bully = Story.ById[info.id]
	if not bully then return end
	-- (a first win: Coach Dex's gym guide and its reveal wait for the defeat and the cliffhanger, GuideClient)
	hold(true)
	local watching = inMatch ~= nil and inMatch.id == bully.id
	if not info.won then
		task.wait(0.4)
		-- he wins: he jumps up and flexes over you, the battle music stops on a sour note
		local entry = mine[bully.id]
		if watching and inMatch and inMatch.music then Audio.StopLoop(inMatch.music, 0.3) inMatch.music = nil end
		Audio.PlayUI("RivalLose")
		task.wait(0.6)
		if watching then endMatch() end
		if entry and entry.model.Parent then
			entry.model:SetAttribute("Pose", "MostMuscular")
			task.delay(2.6, function() if entry.model.Parent then entry.model:SetAttribute("Pose", nil) end end)
		end
		say(bully.id, tostring(info.line or bully.taunts[1]))
		-- (16 Dec, boss-win-feel) a fair loss: how close it was (both strengths from the server) and the one next step
		local you, him = tonumber(info.you), tonumber(info.him)
		local close = "Strength decides."
		if you and him and him > 0 then
			local gap = (tonumber(shown(him)) or 0) - (tonumber(shown(you)) or 0)
			if info.draw then close = "Nobody pinned. Dead even."
			elseif gap <= 0 then close = "You were stronger. Tap faster and hit the circles."
			elseif you / him >= 0.85 then close = "So close: " .. gap .. " more strength."
			else close = "He's stronger: " .. gap .. " more strength to go." end
		end
		if okArmFX then
			ArmFX.ShowCard({ title = (if info.draw then "Draw with " else "Lost to ") .. bully.name, sub = close, subColor = nil,
				nextLabel = "Next step", next = "Train your arms, then rematch any time.", seconds = 6 })
		else
			Notify.Toast(if info.draw then "A DRAW WITH " .. string.upper(bully.name) else "LOST TO " .. string.upper(bully.name),
				close .. " Train your arms and rematch any time.", "zap", Colors.Red, "storylose")
		end
		hold(false)
		return
	end
	local tier = if okWin then WinMoment.BossTier(Story, bully.id) else 1
	local fell = false
	if info.first and mine[bully.id] then
		defeat(bully)
		fell = true
	end
	if watching or inMatch then endMatch() end
	-- (5 Dec founder shift 6: after beating Benny the tug bar (SocialClient's ArmWrestle screen) stayed up for good: his
	-- table is removed in the defeat, the server's "idle" never came, and the open screen kept UIBus.MomentOn() true, so
	-- the HUD stayed hidden and the result card had no clear screen) the story's match is over: close it here
	do
		local tug = player:FindFirstChild("PlayerGui") and player.PlayerGui:FindFirstChild("ArmWrestle")
		if tug and tug:IsA("ScreenGui") then tug.Enabled = false end
	end
	-- (10 Nov, fix prompt part 3: "a WIN card (BENNY DEFEATED!, the reward, confetti, a sound)") the kit's RESULT CARD
	-- (Shared/UI/ResultCard) instead of a toast; the cliffhanger waits until it's closed (or ~6 s)
	-- (16 Dec, boss-win-feel) the impact on YOU: gold + ember sparks and the crowd, bigger for every later boss (his fall
	-- above already played the cheer on a first win); on a rematch he takes it (his defeated line)
	if okWin then WinMoment.Play(tier, { cheer = not fell }) end
	if not info.first and type(bully.defeat) == "string" then say(bully.id, bully.defeat) end
	local coins = tonumber(info.coins) or 0
	local reward = if coins > 0 then "+" .. Kit.Format(coins) .. " coins" else nil
	local function bossLine(b): string
		local total = Story.GateTotals and Story.GateTotals[b.id]
		return b.name .. "  ·  " .. Story.NeedText(b) .. (if total then "  ·  " .. Kit.Format(total) .. " lb total" else "")
	end
	local nextText: string? = nil
	if info.first then
		-- (the boss after him in the story: ClientData may not have his BEATEN yet)
		for i, b in ipairs(Story.Bullies) do
			if b.id == bully.id then
				local n = Story.Bullies[i + 1]
				nextText = if n then bossLine(n) else "Every boss is beaten. The Hall of Fame is next."
			end
		end
	else
		local ok, cur = pcall(Story.Current, data())
		if ok and cur and cur ~= bully then nextText = bossLine(cur) end
	end
	local function cardUp(): boolean
		local g = playerGui:FindFirstChild("ArmResult")
		return (g ~= nil and g:FindFirstChild("Card", true) ~= nil) or ResultCard.IsShowing()
	end
	local chips = {}
	if coins > 0 then table.insert(chips, { icon = "coin", text = "+" .. Kit.Format(coins), gold = true }) end
	if not info.first then
		if okArmFX then
			ArmFX.ShowCard({ title = "Beat " .. bully.name .. " again", sub = "He won't forget this one.", reward = reward,
				nextLabel = "Next boss", next = nextText, seconds = 5 })
		else
			ResultCard.Show({ kind = "win", title = string.upper(bully.name) .. " DEFEATED AGAIN!", sub = "He won't forget this one.", chips = chips, seconds = 5 })
		end
		hold(false)
		return
	end
	local rewardText = if type(bully.reward) == "table" and bully.reward.text then bully.reward.text .. " (worn now)" else nil -- (3 Nov: Ruby's wraps)
	local rows = {}
	if rewardText then table.insert(rows, rewardText) end
	local winSub = if bully.gym then "The " .. string.upper(bully.gymName) .. " is open!"
		elseif bully.gains then "Strength " .. string.format("x%.2f", bully.gains) .. " on every machine!"
		else "You beat the biggest man in town!"
	if okArmFX then
		ArmFX.ShowCard({ title = "Beat " .. bully.name, sub = winSub, reward = reward, extra = rewardText,
			nextLabel = "Next boss", next = nextText, seconds = if bully.id == "Benny" then 4 else 6 })
	else ResultCard.Show({ kind = "win", title = string.upper(bully.name) .. " DEFEATED!",
		sub = if bully.gym then "The " .. string.upper(bully.gymName) .. " is open!"
			elseif bully.gains then "STRENGTH " .. string.format("x%.2f", bully.gains) .. " ON EVERY MACHINE!" -- (14 Dec replan)
			else "You beat the biggest man in town!",
		chips = chips, rows = rows, seconds = if bully.id == "Benny" then 3 else 6, sound = "HofCheer" }) -- (4 Dec rework #7: Benny's 3 s, was 6)
	end
	local waitUntil = os.clock() + (if bully.id == "Benny" then 4.5 else 6.5)
	while cardUp() and os.clock() < waitUntil do task.wait(0.1) end
	-- the cliffhanger: one short shot of whoever speaks first (in shadow if it's the next bully), then the rest as captions
	local key = bully.id .. ":cliff"
	if not done(key) then
		markSeen(key)
		task.wait(0.6)
		local lines = Story.CliffOf(bully) -- (3 Nov: Vince's new ending once the Gem Mine is out)
		if lines[1] then shot(lines[1][1], lines[1][2], { dark = Story.ById[lines[1][1]] ~= nil }) end
		if #lines > 1 then talk({ table.unpack(lines, 2) }, bully.id) end
		local nextBully = Story.Current(data())
		if nextBully and nextBully ~= bully then
			task.wait(0.5)
			chapterToast(nextBully)
		end
	end
	hold(false)
end

local focusFace -- (below; 26 Nov fix: it was called before it existed)
local quietCardFor: string?, setChallengePowers = nil, nil -- (9 Dec) the call-out card asks for the numbers without opening his card
remote.OnClientEvent:Connect(function(kind, info)
	info = type(info) == "table" and info or {}
	local bully = Story.ById[info.id]
	if not bully then return end
	if kind == "Card" and quietCardFor == info.id then
		quietCardFor = nil
		if setChallengePowers then setChallengePowers(info) end
	elseif kind == "Card" then
		showCard(info)
		if bully.id == "Benny" and focusFace then focusFace("Benny") end
	elseif kind == "Say" then
		setOpen(nil)
		if info.kind == "prematch" and pendingWrestle == bully.id then
			pendingWrestle = nil
			startMatch(bully.id)
		elseif info.kind == "busy" then
			pendingWrestle = nil
		end
		say(bully.id, tostring(info.line or ""))
		if info.kind == "prematch" then
			local entry = mine[bully.id]
			if entry and entry.model.Parent then
				entry.model:SetAttribute("Pose", "FrontDoubleBiceps")
				task.delay(1.4, function() if entry.model.Parent and not dying[bully.id] then entry.model:SetAttribute("Pose", nil) end end)
			end
		end
	elseif kind == "Result" then
		task.spawn(function()
			local ok, err = pcall(onResult, info)
			if not ok then
				warn("[StoryClient] result: " .. tostring(err))
				dying[bully.id] = nil
				endMatch()
				local tug = player:FindFirstChild("PlayerGui") and player.PlayerGui:FindFirstChild("ArmWrestle")
				if tug and tug:IsA("ScreenGui") then tug.Enabled = false end
				holds = 0
				UIBus.StoryBusy = false
			end
		end)
	end
end)


------------------------------------------------------------------------
-- The loop: first words, call-outs, the marker, prompts
------------------------------------------------------------------------
local function nearBully(id: string, range: number): boolean
	local npc = modelOf(id)
	local a = npc and npc:FindFirstChild("HumanoidRootPart") :: BasePart?
	local b = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	return a ~= nil and b ~= nil and (a.Position - b.Position).Magnitude <= range
end

-- (owner, 1 Nov: "change the requirements labels from 'Opens at Growth Spurt or alters' to Beat {name} to unlock") the
-- lock plates on the doors in the world say "BEAT DANTE TO UNLOCK" on this screen (their own words come back with the
-- story off). The Pro / Beach signs are AreaSigns (AreaSignsClient, Machines.GymLockText).
local PLATES = {
	{ gym = "Powerlifting", path = { "PowerliftingGym", "LoadingDoor", "Shutter", "SignBoard", "LockSign", "Plate" } },
	{ gym = "Strongman", path = { "PowerliftingGym", "YardGate", "Shutter", "SignBoard", "LockSign", "Plate" } },
	{ gym = "Strongman", path = { "PowerliftingGym", "YardDoor", "Shutter", "SignBoard", "LockSign", "Plate" } },
	{ gym = "GoldenEra", path = { "Town", "GoldenEraGym", "LockPlate", "SurfaceGui", "TextLabel" } },
}
local function find(path)
	local at: Instance? = Workspace
	for _, name in ipairs(path) do
		at = at and at:FindFirstChild(name)
		if not at then return nil end
	end
	return at
end
local function setText(label: Instance?, text: string?, scaled: boolean?)
	if not label or not label:IsA("TextLabel") then return end
	if label:GetAttribute("OrigText") == nil then
		label:SetAttribute("OrigText", label.Text)
		label:SetAttribute("OrigScaled", label.TextScaled)
	end
	local want = text or label:GetAttribute("OrigText")
	if label.Text ~= want then label.Text = want end
	local scale = if text then (scaled or label:GetAttribute("OrigScaled")) else label:GetAttribute("OrigScaled")
	if label.TextScaled ~= scale then label.TextScaled = scale end
end
local function plates()
	for _, plate in ipairs(PLATES) do
		local at = find(plate.path)
		if at then
			local text = Story.UnlockText(plate.gym)
			if at:IsA("TextLabel") then
				setText(at, text and string.upper(text), true)
			else
				setText(at:FindFirstChild("Small"), text and "LOCKED")
				setText(at:FindFirstChild("Rule"), text and string.upper(text), true)
			end
		end
	end
end

-- (owner, 1 Nov: "make the storyline start only after the tutorial because rn they are overlapping and players will get
-- confused") no first words, call-out or marker until the tutorial is DONE (the save's step, not just the guided part),
-- and a few seconds after it ends this session (its last line, the Growth Spurt moment)
local TUTORIAL_GAP = 6
local tutorialOverAt: any = nil -- nil: never ran this session; false: running; number: when it ended
local function afterTutorial(d): boolean
	local Onboarding = require(Shared.Config.Onboarding)
	local step = d.onboarding and d.onboarding.tutorialStep or Onboarding.Done
	-- (3 Nov) the tutorial's Chapter 1 steps (after Growth Spurt 1: Benny, Coral, the Beach Gym) need the story running
	local chapter = Onboarding.ChapterFromStep ~= nil and step >= Onboarding.ChapterFromStep and step < Onboarding.Done
	if (step < Onboarding.Done and not chapter) or UIBus.InTutorial() then
		tutorialOverAt = false
		return false
	end
	if tutorialOverAt == false then tutorialOverAt = os.clock() end
	return tutorialOverAt == nil or os.clock() - tutorialOverAt >= TUTORIAL_GAP
end

local busy = false
local freeSince: number? = nil
local farToasted = {} -- [id] = true: his "go find him" chapter toast was shown this session (3 Nov)
local storyReadyLast = false
local function tick()
	pcall(plates) -- (cheap: a few look-ups; streaming can bring a plate back with its built-in words)
	local d = data()
	if not d or not Story.On() then
		setMarker(nil)
		for id in pairs(mine) do if not dying[id] then removeBully(id) end end
		return
	end
	-- your own bullies on this screen: one for each you haven't beaten (he's gone once you beat him)
	syncBullies(d)
	local storyReady = afterTutorial(d)
	storyReadyLast = storyReady
	for id, entry in pairs(mine) do
		-- (8 Dec, owner: Coral's "Hit Growth Spurt 3" talked over Coach Dex) no other bully's prompt during the tutorial's
		-- chapter 1, and none while Dex talks
		if entry.prompt then entry.prompt.Enabled = storyReady and not inMatch and not inShot and not dying[id] and not UIBus.MomentOn()
			and UIBus.DexTalking ~= true and not (id ~= "Benny" and UIBus.InTutorialChapter()) end -- (5 Dec: a tap on READY TO GROW opened Benny's card through it) -- (not during the tutorial)
	end
	-- the marker over the bully you're after (once he called you out)
	local current = Story.Current(d)
	-- (3 Nov, GEM update) a Gem Mine bully's call-out waits until you're near him (his cave only draws up close); until
	-- then his chapter toast (once a session) and the BEAT HIM marker show you the way
	local waitsForYou = current and current.event and mine[current.id] and Story.NeedMet(d, current) and not done(current.id .. ":callout")
	local nearHim = waitsForYou and nearBully(current.id, Story.CalloutNear)
	if waitsForYou and not nearHim and not farToasted[current.id] and storyReadyLast and screenFree(true) then
		farToasted[current.id] = true
		chapterToast(current)
	end
	local wanted = current and mine[current.id] and Story.NeedMet(d, current) and (done(current.id .. ":callout") or (waitsForYou and not nearHim)) and current or nil
	setMarker(if inMatch then nil else wanted)
	if marker and markerAnchor then
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
		local dist = if root then (root.Position - markerAnchor.Position).Magnitude else 0
		marker.Enabled = dist > 14
		local label = marker:FindFirstChild("Distance", true) :: TextLabel?
		if label then label.Text = math.floor(dist) .. " studs" end
	end
	if busy or talking or inShot or inMatch then return end
	if not storyReady then return end
	-- first words: the first time you're near a bully (Benny walks up to you)
	for _, bully in ipairs(Story.Bullies) do
		local key = bully.id .. ":meet"
		-- (30 Nov, overhaul) his first words wait for a moment that owns the screen (the roll reveal) and for any window
		if mine[bully.id] and not done(key) and not UIBus.MenuOpen and not UIBus.MomentOn() and not UIBus.CoverOpen(playerGui) then
			local walks = bully.id == "Benny"
			if nearBully(bully.id, if walks then Story.ApproachRange else Story.MeetDistance) then
				busy = true
				markSeen(key)
				task.spawn(function()
					if walks then
						approach(bully)
					else
						hold(true)
						local entry = mine[bully.id]
						if entry and entry.model.Parent then
							entry.model:SetAttribute("Pose", "SideChest")
							task.delay(1.8, function() if entry.model.Parent then entry.model:SetAttribute("Pose", nil) end end)
						end
						talk(bully.meet, bully.id)
						hold(false)
					end
					busy = false
				end)
				return
			end
		end
	end
	-- the call-out: you just met his requirement (after the Growth Spurt / alter moment, never over anything else; a
	-- second of free screen first, so it never starts in the same moment as another popup)
	local freeNow = screenFree(true)
	if not freeNow then freeSince = nil elseif not freeSince then freeSince = os.clock() end
	if current and mine[current.id] and Story.NeedMet(d, current) and not done(current.id .. ":callout") and (not current.event or nearHim) and freeNow and os.clock() - (freeSince or os.clock()) >= 1.2 then
		busy = true
		markSeen(current.id .. ":callout")
		task.spawn(function()
			-- (owner, 2 Nov: no spoken lines before the chapter scene) only the cinematic shot with the last line
			local lines = current.callout
			shot(current.id, lines[#lines][2], { chapter = current })
			chapterToast(current)
			busy = false
		end)
	end
end

-- (owner, 2 Nov: "show the CHAPTER 1 - BENNY THE NEW KID cutscene instantly after finishing the growth spurt 1
-- cutscene") the Growth Spurt that meets a bully's requirement: his call-out starts as soon as the spurt's cutscene ends
-- (no tutorial gap, no waiting for a free screen; the story is held at once, so the guides, Coach Dex and offers queue
-- behind it). (owner, 2 Nov: "before benny's chapter scene, dont let benny say the two spoken lines") only the chapter
-- shot with his last line; nothing said before or after it.
-- (26 Nov, Christmas brief Phase 2d item 12: BENNY COMES TO YOU) instead of his chapter shot, the walk to his table and
-- reading his card: at the end of the GROW transform Benny walks into the shot, the camera on his face, a challenge card
-- ("Big now? Prove it!" + ARM WRESTLE, the kit's panel and gold button) waits for the tap -> a 1.5 s dash to his table ->
-- the match starts at once.
local OnboardingCfg = require(Shared.Config.Onboarding)
local GuidePathMod = require(Shared.UI.GuidePath)
local challengeGui = Theme.ScreenGui({ Name = "StoryChallenge", Enabled = false, DisplayOrder = 59, Parent = playerGui })
local challengeRoot = Kit.Root(challengeGui)
-- (9 Dec, owner: "this look ugly btw" about the v2878 call-out: a flat unlit default-avatar portrait in a plain square, a
-- code-drawn CHALLENGE pill over it, a stretched gold slab with an emoji-like biceps, a big empty dark area) THE CALL-OUT
-- v3, a rival stepping up: HIS OWN BODY, live, lit like a poster (a ViewportFrame of his model: warm key light from the
-- upper left, cool fill, a cool rim from a flat silhouette copy just behind, a warm glow behind his head) leaning out of
-- the card's lit portrait well; his chapter, his name big, his line; YOU vs HIM power, the match's own numbers; ONE red
-- main-action kit button with our drawn arm-wrestle icon at button width, and the kit's red X to say no. Any boss.
local UIConfigCO = require(Shared.Config.UI)
local CO_W, CO_H, CO_PW, CO_POP = 500, 150, 146, 34
local CO_TX = 8 + CO_PW + 16
local challengePanel = New("Frame", { Name = "Challenge", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -30),
	Size = UDim2.fromOffset(CO_W, CO_H + CO_POP), Parent = challengeRoot })
-- (a centre card over the 3D world is solid: the kit's "card" surface, like his StoryCard)
local challengePlate = Theme.Panel({ Name = "Plate", Piece = "card", AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1),
	Size = UDim2.new(1, 0, 0, CO_H), Parent = challengePanel })
challengePlate.BackgroundTransparency = 0.04
-- the lit portrait well (the kit's "well" piece) with a warm glow where his head is
local well = Theme.Panel({ Name = "Well", Piece = "well", Position = UDim2.fromOffset(8, 8), Size = UDim2.fromOffset(CO_PW, CO_H - 16), ZIndex = 2, Parent = challengePlate })
local wellGlow = New("ImageLabel", { Name = "KeyGlow", BackgroundTransparency = 1, Image = UIConfigCO.SoftGlow or "", ImageColor3 = Color3.fromHex("#FFB054"),
	ImageTransparency = 0.35, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.42, 0.22), Size = UDim2.fromScale(1.5, 1.25), ZIndex = 2, Parent = well })
wellGlow:SetAttribute("KeepColor", true)
-- his bust: clipped at the card's foot, free above its top edge
local faceHolder = New("Frame", { Name = "Face", BackgroundTransparency = 1, ClipsDescendants = true, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 8, 1, -8),
	Size = UDim2.fromOffset(CO_PW, CO_H - 16 + CO_POP), ZIndex = 3, Parent = challengePanel })
local headGlow = New("ImageLabel", { Name = "HeadGlow", BackgroundTransparency = 1, Image = UIConfigCO.SoftGlow or "", ImageColor3 = Color3.fromHex("#FFC978"),
	ImageTransparency = 0.45, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.3), Size = UDim2.fromOffset(CO_PW, CO_PW), ZIndex = 3, Parent = faceHolder })
headGlow:SetAttribute("KeepColor", true)
local rimView = New("ViewportFrame", { Name = "Rim", BackgroundTransparency = 1, Ambient = Color3.new(1, 1, 1), LightColor = Color3.new(0, 0, 0),
	ImageColor3 = Color3.fromHex("#8FE6FF"), ImageTransparency = 0.1, Position = UDim2.fromOffset(3, -3), Size = UDim2.fromScale(1, 1), ZIndex = 4, Parent = faceHolder })
local bustView = New("ViewportFrame", { Name = "Bust", BackgroundTransparency = 1, Ambient = Color3.fromRGB(74, 88, 130), LightColor = Color3.fromRGB(255, 218, 165),
	Size = UDim2.fromScale(1, 1), ZIndex = 5, Parent = faceHolder })
rimView:SetAttribute("KeepColor", true)
bustView:SetAttribute("KeepColor", true)
local rimCam = New("Camera", { FieldOfView = 26, Parent = rimView })
local bustCam = New("Camera", { FieldOfView = 26, Parent = bustView })
rimView.CurrentCamera, bustView.CurrentCamera = rimCam, bustCam
-- (no model: his drawn tile, as before)
local challengeFace = New("ImageLabel", { Name = "Portrait", BackgroundTransparency = 1, Image = "", Visible = false, ScaleType = Enum.ScaleType.Fit,
	AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.fromOffset(CO_PW, CO_PW), ZIndex = 5, Parent = faceHolder })
challengeFace:SetAttribute("KeepColor", true)
challengeFace:SetAttribute("HasOwnFrame", true)
-- the words
local challengeChapter = Kit.Text({ Name = "Chapter", Text = "", Font = "Title", TextSize = 13, Upper = true, TextColor3 = Colors.Muted,
	TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(CO_TX, 12), Size = UDim2.new(1, -CO_TX - 52, 0, 16), Parent = challengePlate })
local challengeWho = Kit.Text({ Name = "Who", Text = "SAM SULKY", Font = "Chunky", TextSize = 34, Upper = true,
	TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(CO_TX, 28), Size = UDim2.new(1, -CO_TX - 52, 0, 36), Parent = challengePlate })
Kit.Fit(challengeWho, 34, 22)
local challengeLine = Kit.Text({ Name = "Line", Text = "", Font = "Title", TextSize = 18, KeepItalic = true, TextColor3 = Color3.fromHex("#FFD45C"),
	TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(CO_TX, 64), Size = UDim2.new(1, -CO_TX - 14, 0, 22), Parent = challengePlate })
challengeLine:SetAttribute("KeepColor", true)
Kit.Fit(challengeLine, 18, 13)
-- YOU vs HIM: the numbers the match uses (his StoryCard's), you green when ahead
local vsRow = New("Frame", { Name = "Versus", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, CO_TX, 1, -12),
	Size = UDim2.fromOffset(136, 48), Parent = challengePlate })
local function powerCol(x: number, align: Enum.TextXAlignment, caption: string)
	local cap = Kit.Text({ Name = "Cap", Text = caption, Font = "Title", TextSize = 12, Upper = true, TextColor3 = Colors.Muted, TextXAlignment = align,
		Position = UDim2.fromOffset(x, 0), Size = UDim2.fromOffset(58, 14), Parent = vsRow })
	local num = Kit.Text({ Name = "Power", Text = "", Font = "Chunky", TextSize = 28, TextXAlignment = align,
		Position = UDim2.fromOffset(x, 15), Size = UDim2.fromOffset(58, 32), Parent = vsRow })
	num:SetAttribute("KeepColor", true)
	return cap, num
end
local _, youPower = powerCol(0, Enum.TextXAlignment.Left, "You")
local himCap, himPower = powerCol(78, Enum.TextXAlignment.Right, "Him")
local vsWord = Kit.Text({ Name = "VS", Text = "VS", Font = "Chunky", TextSize = 20, TextColor3 = Color3.fromHex("#FF5A4E"),
	Position = UDim2.fromOffset(52, 17), Size = UDim2.fromOffset(32, 28), Parent = vsRow })
vsWord:SetAttribute("KeepColor", true)
-- ONE main action: the kit's red button, our drawn arm-wrestle art as its icon; the kit's red X to say no
local challengeButton = Kit.Button("Red", "Arm wrestle", { Name = "Wrestle", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -14, 1, -12), Parent = challengePlate },
	{ width = 166, height = 50, textSize = 18 })
local wrestleArt = UIConfigCO.BoostIcons and UIConfigCO.BoostIcons.arm_wrestle
if wrestleArt then
	local art = New("ImageLabel", { Name = "Icon", LayoutOrder = 1, BackgroundTransparency = 1, Image = wrestleArt, ScaleType = Enum.ScaleType.Fit,
		Size = UDim2.fromOffset(28, 28), Parent = challengeButton })
	art:SetAttribute("KeepColor", true)
end
local challengeScale = New("UIScale", { Parent = challengeButton })
local challengeClose = Kit.CloseButton({ Name = "Close", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 10), Size = UDim2.fromOffset(36, 36), Parent = challengePlate })

-- his bust in the two viewports: a still copy of his own body (bind pose), lit; the rim copy is flat white
local bustLook: { target: Vector3, offset: Vector3 }? = nil
local function bustCopy(src: Model, flat: boolean): Model?
	local was = src.Archivable
	src.Archivable = true
	local ok, copy = pcall(function() return src:Clone() end)
	src.Archivable = was
	if not ok or not copy then return nil end
	for _, d in ipairs(copy:GetDescendants()) do
		if not d.Parent then continue end
		if d:IsA("LuaSourceContainer") or d:IsA("BillboardGui") or d:IsA("ProximityPrompt") or d:IsA("Sound") or d:IsA("ParticleEmitter")
			or d:IsA("Beam") or d:IsA("Trail") or d:IsA("Light") or d:IsA("Highlight") then
			d:Destroy()
		elseif d:IsA("BasePart") then
			d.Anchored = true
			if flat then
				d.Color = Color3.new(1, 1, 1)
				d.Material = Enum.Material.SmoothPlastic
				if d:IsA("MeshPart") then pcall(function() (d :: any).TextureID = "" end) end
			end
		elseif flat and (d:IsA("Decal") or d:IsA("Texture") or d:IsA("Clothing") or d:IsA("ShirtGraphic") or d:IsA("SurfaceAppearance")) then
			d:Destroy()
		elseif flat and d:IsA("SpecialMesh") then
			d.TextureId = ""
		elseif d:IsA("Humanoid") then
			d.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		end
	end
	return copy
end
local function placeBustCams(swing: number)
	if not bustLook then return end
	local cf = CFrame.new(bustLook.target) * CFrame.Angles(0, math.rad(swing), 0)
	local eye = cf:PointToWorldSpace(bustLook.offset)
	local camCF = CFrame.lookAt(eye, bustLook.target)
	bustCam.CFrame, rimCam.CFrame = camCF, camCF
	-- the key light from the viewer's upper left, a little in front
	bustView.LightDirection = (camCF.RightVector - Vector3.yAxis + camCF.LookVector * 0.6).Unit
end
local function setBust(bully): boolean
	for _, v in ipairs({ bustView, rimView }) do
		for _, c in ipairs(v:GetChildren()) do if c:IsA("Model") then c:Destroy() end end
	end
	bustLook = nil
	local entry = mine[bully.id]
	local model = entry and entry.model
	local head = model and model:FindFirstChild("Head") :: BasePart?
	local root = model and model:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not (model and model.Parent and head and root) then return false end
	local lit, flat = bustCopy(model, false), bustCopy(model, true)
	if not (lit and flat) then return false end
	lit.Parent, flat.Parent = bustView, rimView
	-- head and upper chest: the head in the top third, framed on the head's own size (a giant boss is still a bust)
	local h = math.max(head.Size.Y, 1)
	local span = h * 3.4
	local target = head.Position - Vector3.new(0, h * 0.62, 0)
	local facing = root.CFrame.LookVector * Vector3.new(1, 0, 1)
	facing = if facing.Magnitude > 0.1 then facing.Unit else Vector3.new(0, 0, -1)
	local dist = (span / 2) / math.tan(math.rad(bustCam.FieldOfView / 2))
	-- a 3/4 view, his right shoulder toward us, a touch from below (a hero look)
	local dir = (CFrame.fromAxisAngle(Vector3.yAxis, math.rad(-18)):VectorToWorldSpace(facing) - Vector3.yAxis * 0.06).Unit
	bustLook = { target = target, offset = dir * dist }
	placeBustCams(0)
	return true
end
-- the boss on the card (only Benny comes to you today; any boss works)
local function setChallenger(bully)
	challengeWho.Text = string.upper(bully.name or bully.id)
	challengeChapter.Text = "Chapter " .. tostring(bully.chapter or 1) .. " · " .. tostring(bully.title or "")
	challengeLine.Text = "\"" .. (bully.challengeLine or (if bully.id == "Benny" then "Big now? Prove it!" else bully.prematch) or "Arm wrestle me.") .. "\""
	himCap.Text = string.upper(bully.name or bully.id)
	himPower.Text = shown(Story.BullyPower(bully))
	himPower.TextColor3 = Color3.new(1, 1, 1)
	youPower.Text = shown(Story.PowerOf(data()))
	youPower.TextColor3 = Color3.new(1, 1, 1)
	local live = setBust(bully)
	bustView.Visible, rimView.Visible, headGlow.Visible = live, live, live
	local art = UIConfigCO.BossPortraits and UIConfigCO.BossPortraits[bully.id]
	challengeFace.Image = art or ""
	challengeFace.Visible = not live and art ~= nil
end
setChallengePowers = function(info)
	youPower.Text = shown(info.you)
	himPower.Text = shown(info.him)
	local ahead = (tonumber(info.you) or 0) > (tonumber(info.him) or 0)
	youPower.TextColor3 = if ahead then Colors.Green else Colors.Red
end
local function bennyComesToYou(bully): boolean
	local entry = mine[bully.id]
	local me = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not (entry and entry.model.Parent and me) then return false end
	local root = entry.model:FindFirstChild("HumanoidRootPart") :: BasePart?
	local head = entry.model:FindFirstChild("Head") :: BasePart?
	if not (root and head) then return false end
	local camera = Workspace.CurrentCamera
	local look = camera.CFrame.LookVector * Vector3.new(1, 0, 1)
	look = if look.Magnitude > 0.1 then look.Unit else Vector3.new(0, 0, -1)
	local side = Vector3.new(-look.Z, 0, look.X)
	-- he walks in from the side of the frame to just in front of you
	-- (5 Dec, fresh-to-top playtest: at Growth Spurt 4 the player's own big body hid Benny) the shot scales with the
	-- player's size: he stops further out and the camera stands further back
	local k = math.max(1, (player.Character:GetExtentsSize().Y) / 5.5)
	local stopAt = me.Position + look * 7 * k
	local startAt = stopAt + side * 12
	local offset = root.CFrame:ToObjectSpace(entry.model:GetPivot())
	entry.model:PivotTo(CFrame.lookAt(Vector3.new(startAt.X, root.Position.Y, startAt.Z), Vector3.new(stopAt.X, root.Position.Y, stopAt.Z)) * offset)
	local restoreHud = hideHud({ StoryChallenge = true, StoryCaption = true })
	hold(true)
	camera.CameraType = Enum.CameraType.Scriptable
	-- (5 Dec, founder shift 3: on the pull-up bar the bar's post filled the shot and hid Benny) anything small between the
	-- camera and his head is hidden for this shot only (the PendantCameraFade idea)
	local viewHidden, viewOn = {}, true
	-- (5 Dec founder shift 6: the Flat Bench's plates filled a quarter of this shot from 3 studs away; plates have
	-- CanQuery off, so the raycast below never sees them) small parts right at the lens fade too
	local lensParts, lensGuis = {}, {}
	-- (plate numbers are SurfaceGuis in PlayerGui.PlateNumbers, adorned to the plate's NumberFace)
	local adorned = {}
	for _, g in ipairs(player.PlayerGui:GetDescendants()) do
		if g:IsA("SurfaceGui") and g.Adornee then
			adorned[g.Adornee] = adorned[g.Adornee] or {}
			table.insert(adorned[g.Adornee], g)
		end
	end
	local gymRoot = Workspace:FindFirstChild("Gym")
	if gymRoot then
		for _, d in ipairs(gymRoot:GetDescendants()) do
			if d:IsA("BasePart") and (d.Position - me.Position).Magnitude < 30 and math.max(d.Size.X, d.Size.Y, d.Size.Z) < 12 then
				table.insert(lensParts, d)
			end
		end
	end
	-- (6 Dec founder shift: a wandering gym-goer filled the left third of Benny's "You? Beat ME?" shot) other NPCs close to
	-- the lens fade out for this shot too, the whole body and its tags
	local lensNpcs = {}
	local npcFolder = Workspace:FindFirstChild("NPCs")
	for _, m in ipairs(npcFolder and npcFolder:GetChildren() or {}) do
		if m:IsA("Model") and m ~= entry.model and (m:GetPivot().Position - me.Position).Magnitude < 35 then table.insert(lensNpcs, m) end
	end
	task.spawn(function()
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		while viewOn do
			local ex = { entry.model }
			for _, plr in ipairs(game:GetService("Players"):GetPlayers()) do if plr.Character then table.insert(ex, plr.Character) end end
			for p in pairs(viewHidden) do table.insert(ex, p) end
			local from = camera.CFrame.Position
			for _, target in ipairs({ head, root }) do
				if not target.Parent then continue end
				local to = target.Position
				for _ = 1, 6 do
					params.FilterDescendantsInstances = ex
					local hit = workspace:Raycast(from, to - from, params)
					if not hit then break end
					local part = hit.Instance
					if part:IsA("BasePart") and math.max(part.Size.X, part.Size.Y, part.Size.Z) < 25 and viewHidden[part] == nil then
						viewHidden[part] = part.LocalTransparencyModifier
						part.LocalTransparencyModifier = 1
					end
					table.insert(ex, part)
				end
			end
			local camCF = camera.CFrame
			for _, part in ipairs(lensParts) do
				if viewHidden[part] == nil and part.Parent then
					local lp = camCF:PointToObjectSpace(part.Position)
					if lp.Z < 0.5 and lp.Magnitude < 4.5 + math.max(part.Size.X, part.Size.Y, part.Size.Z) * 0.5 then
						viewHidden[part] = part.LocalTransparencyModifier
						part.LocalTransparencyModifier = 1
						-- (a plate's "45 LB" is a SurfaceGui: it floated alone without this)
						for _, g in ipairs(part:GetChildren()) do
							if g:IsA("SurfaceGui") and g.Enabled then g.Enabled = false; lensGuis[g] = true end
						end
						for _, g in ipairs(adorned[part] or {}) do
							if g.Enabled then g.Enabled = false; lensGuis[g] = true end
						end
					end
				end
			end
			for _, m in ipairs(lensNpcs) do
				if m.Parent and not m:GetAttribute("LensFaded") then
					local size = m:GetExtentsSize()
					local lp = camCF:PointToObjectSpace(m:GetPivot().Position)
					if lp.Z < 1 and lp.Magnitude < 6 + math.max(size.X, size.Z) * 0.5 then
						m:SetAttribute("LensFaded", true)
						for _, d in ipairs(m:GetDescendants()) do
							if (d:IsA("BasePart") or d:IsA("Decal")) and viewHidden[d] == nil and (d :: any).LocalTransparencyModifier < 1 then
								viewHidden[d] = (d :: any).LocalTransparencyModifier
								;(d :: any).LocalTransparencyModifier = 1
							elseif d:IsA("BillboardGui") and d.Enabled then
								d.Enabled = false
								lensGuis[d] = true
							end
						end
					end
				end
			end
			RunService.RenderStepped:Wait()
		end
		for _, m in ipairs(lensNpcs) do if m.Parent then m:SetAttribute("LensFaded", nil) end end
		for p, v in pairs(viewHidden) do if p.Parent then p.LocalTransparencyModifier = v end end
		for g in pairs(lensGuis) do if g.Parent then g.Enabled = true end end
	end)
	-- (26 Nov playtest: unanchored he got pulled back to his table) he slides in anchored, the walk animation on
	root.Anchored = true
	playTrack(entry, "Walk")
	local fromPos, toPos = Vector3.new(startAt.X, root.Position.Y, startAt.Z), Vector3.new(stopAt.X, root.Position.Y, stopAt.Z)
	local walkStart = os.clock()
	while os.clock() - walkStart < 1.4 and entry.model.Parent do
		local a = math.clamp((os.clock() - walkStart) / 1.4, 0, 1)
		local at = fromPos:Lerp(toPos, a)
		entry.model:PivotTo(CFrame.lookAt(at, toPos + (toPos - fromPos).Unit) * offset)
		camera.CFrame = CFrame.lookAt(me.Position + Vector3.new(0, 4 * k, 0) - look * 7 * k + side * 5 * k, at + Vector3.new(0, 2, 0))
		RunService.RenderStepped:Wait()
	end
	playTrack(entry, "Idle")
	entry.model:PivotTo(CFrame.lookAt(root.Position, Vector3.new(me.Position.X, root.Position.Y, me.Position.Z)) * offset)
	entry.model:SetAttribute("Pose", "MostMuscular")
	pcall(Audio.PlayUI, "HofThump")
	-- the camera on his face (Onboarding.BennyCamFocus), from over your shoulder
	local tall = math.clamp(entry.model:GetExtentsSize().Y, 4, 14) -- (8 Dec: capped; a loose accessory once made it 134)
	local face = head.Position
	if OnboardingCfg.BennyCamFocus ~= false then
		local eye = me.Position + Vector3.new(0, 3.5 * k, 0) - look * 5 * k + side * 5 * k
		-- (8 Dec, owner on a new account: at ARM WRESTLE BENNY "the camera pointed to the ground") it aimed 0.8x his whole
		-- height below his head, the floor for a big Benny: it aims at his upper chest now, and the lens stays on this side
		-- of any wall between it and him
		local aim = face - Vector3.new(0, math.min(tall * 0.2, 2.5), 0)
		local rp = RaycastParams.new()
		rp.FilterType = Enum.RaycastFilterType.Exclude
		rp.FilterDescendantsInstances = { entry.model, player.Character }
		local wall = Workspace:Raycast(aim, eye - aim, rp)
		if wall and wall.Instance:IsA("BasePart") and math.max(wall.Instance.Size.X, wall.Instance.Size.Y, wall.Instance.Size.Z) > 8 then
			eye = aim + (eye - aim).Unit * math.max(wall.Distance - 1.2, 4)
		end
		TweenService:Create(camera, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { CFrame = CFrame.lookAt(eye, aim) }):Play()
	end
	setChallenger(bully)
	-- (9 Dec) his real numbers for the YOU vs HIM row, without opening his card
	quietCardFor = bully.id
	remote:FireServer("Card", bully.id)
	challengeGui.Enabled = true
	Theme.Fade(challengePanel, true)
	Audio.PlayUI("Whoosh")
	local tapped, declined = false, false
	local conn = challengeButton.Activated:Connect(function() tapped = true end)
	local connX = challengeClose.Activated:Connect(function() declined = true end)
	local function onClose(pos: Vector3): boolean
		local a, sz = challengeClose.AbsolutePosition, challengeClose.AbsoluteSize
		local inset = game:GetService("GuiService"):GetGuiInset()
		for _, dy in ipairs({ 0, -inset.Y }) do
			local x, y = pos.X, pos.Y + dy
			if x >= a.X - 6 and x <= a.X + sz.X + 6 and y >= a.Y - 6 and y <= a.Y + sz.Y + 6 then return true end
		end
		return false
	end
	-- (26 Nov playtest: a tap could miss the button) any tap or click on the screen is the challenge too, except on the X
	local anyTap = game:GetService("UserInputService").InputBegan:Connect(function(input)
		local kind = input.UserInputType
		if kind == Enum.UserInputType.Touch or kind == Enum.UserInputType.MouseButton1 then
			if not onClose(input.Position) then tapped = true end
		elseif input.KeyCode == Enum.KeyCode.ButtonA then
			tapped = true
		elseif input.KeyCode == Enum.KeyCode.ButtonB then
			declined = true
		end
	end)
	local t0 = os.clock()
	while not tapped and not declined and challengeGui.Parent do
		local t = os.clock() - t0
		challengeScale.Scale = 1 + 0.05 * math.sin(t * 6)
		placeBustCams(math.sin(t * 0.7) * 5)
		RunService.RenderStepped:Wait()
	end
	conn:Disconnect()
	connX:Disconnect()
	anyTap:Disconnect()
	quietCardFor = nil
	hold(false)
	Audio.PlayUI("Click")
	challengeGui.Enabled = false
	entry.model:SetAttribute("Pose", nil)
	entry.model:PivotTo(entry.home)
	viewOn = false
	camera.CameraType = Enum.CameraType.Custom
	local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if humanoid then camera.CameraSubject = humanoid end
	restoreHud()
	-- (9 Dec) the X: he walks back to his table, no match (his table's card still opens when you go there)
	if declined then return true end
	remote:FireServer("Challenge", bully.id)
	-- the dash to his table, then the match at once
	local okT = pcall(GuidePathMod.Teleport, "Bully:" .. bully.id, { dash = true })
	local _ = okT
	pendingWrestle = bully.id
	remote:FireServer("Wrestle", bully.id)
	return true
end
-- (9 Dec, Studio test) Workspace attribute TestCallout = a boss id: he comes to you with the call-out card (any boss)
if RunService:IsStudio() then
	Workspace:GetAttributeChangedSignal("TestCallout"):Connect(function()
		local id = Workspace:GetAttribute("TestCallout")
		if id == nil then return end
		Workspace:SetAttribute("TestCallout", nil)
		local b = Story.ById[id]
		if b and mine[b.id] then
			busy = true
			task.spawn(function()
				local ok, err = pcall(bennyComesToYou, b)
				if not ok then warn("[StoryClient] TestCallout: " .. tostring(err)) end
				busy = false
			end)
		end
	end)
end
-- (26 Nov, Phase 2b item 1) Benny never stalls: at his table during the BeatBenny step his card opens by itself after
-- Onboarding.BennyAutoOpenDelay s (the E prompt stays as a backup), and the camera turns to his face (BennyCamFocus)
local autoCardAt: number? = nil
task.spawn(function()
	while true do
		task.wait(0.2)
		local d = data()
		local step = d and d.onboarding and OnboardingCfg.Steps[d.onboarding.tutorialStep or OnboardingCfg.Done]
		if step and step.id == "BeatBenny" and mine.Benny and not inMatch and not inShot and not openId and not pendingWrestle and not challengeGui.Enabled
			and Story.NeedMet(d, Story.ById.Benny) and not Story.Beaten(d, "Benny") and nearBully("Benny", Story.PromptDistance + 2) then
			autoCardAt = autoCardAt or os.clock()
			if os.clock() - autoCardAt >= (OnboardingCfg.BennyAutoOpenDelay or 0.6) then
				autoCardAt = math.huge
				remote:FireServer("Card", "Benny")
			end
		elseif autoCardAt ~= math.huge or not (step and step.id == "BeatBenny") then
			autoCardAt = nil
		end
	end
end)
focusFace = function(id: string)
	if OnboardingCfg.BennyCamFocus == false then return end
	local entry = mine[id]
	local head = entry and entry.model:FindFirstChild("Head") :: BasePart?
	local me = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local camera = Workspace.CurrentCamera
	if not (head and me) or camera.CameraType ~= Enum.CameraType.Custom then return end
	local toHim = (head.Position - me.Position) * Vector3.new(1, 0, 1)
	if toHim.Magnitude < 0.1 then return end
	camera.CFrame = CFrame.lookAt(me.Position - toHim.Unit * 6 + Vector3.new(0, 3, 0), head.Position)
end
-- "BENNY IS TIRED!" (ArmWrestleService's tutorial match: under 1 tap a second for 3 s)
player:GetAttributeChangedSignal("BennyTired"):Connect(function()
	if player:GetAttribute("BennyTired") == true then
		caption("Benny", "SAM IS TIRED! TAP!", 2.2)
		pcall(Audio.PlayUI, "HofThump")
	end
end)

local GrowthFX = require(Shared.VFX.GrowthFX)
GrowthFX.Finished:Connect(function()
	if busy or inShot or inMatch or not Story.On() then return end
	hold(true)
	task.spawn(function()
		local current = nil
		-- (the new Growth Spurt count can reach this screen a moment after the cutscene)
		local t0 = os.clock()
		repeat
			local d = data()
			local c = d and Story.Current(d)
			if c and c.need and c.need.spurts and mine[c.id] and Story.NeedMet(d, c) and not done(c.id .. ":callout") then
				if c.id == "Benny" then hold(false) return end
				current = c
			end
			if not current then task.wait(0.1) end
		until current or os.clock() - t0 > 1.5
		if not current or busy or inShot or inMatch then hold(false) return end
		busy = true
		markSeen(current.id .. ":callout")
		task.wait(0.4) -- (the spurt's gold tint fades out)
		local lines = current.callout
		local cameToYou = false
		if current.id == "Benny" then
			local okB, came = pcall(bennyComesToYou, current)
			cameToYou = okB and came == true
			if not okB then warn("[StoryClient] bennyComesToYou: " .. tostring(came)) end
		end
		if not cameToYou then shot(current.id, lines[#lines][2], { chapter = current }) end
		hold(false)
		chapterToast(current)
		busy = false
	end)
end)

task.spawn(function()
	UIBus.WaitForMenu()
	task.wait(3)
	while true do
		local ok, err = pcall(tick)
		if not ok then warn("[StoryClient] " .. tostring(err)) end
		-- walked away from his card: close it
		if openId and openAt then
			local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
			if not root or (root.Position - openAt).Magnitude > Story.PromptDistance + 4 then setOpen(nil) end
		end
		task.wait(0.5)
	end
end)
