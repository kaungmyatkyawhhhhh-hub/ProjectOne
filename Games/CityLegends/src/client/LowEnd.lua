--!strict
--[[ Low-end mode (2026-11-19, owner: the game must run on cheap Android phones; ~93% of players on
phones in Myanmar, 3-4 GB RAM, old Mali / Adreno). Settings > Graphics "Performance": AUTO / LOW-END /
NORMAL (until 28 Dec, see below).

What it turns down (measured 19 Nov, vault note "2026-11-19 Performance - low-end mode"):
  * WorldFx.qualityScale() capped at 0.5: fewer traffic cars / pedestrians / parked cars and people,
    shorter light LOD, no light shadows, fewer particles, marks and weather drops
  * the Graphics "Low" look (no shadows, glow, sun rays, fog; low reflections) and no Bloom / depth of field
  * Render distance Low (x0.5 on the kit stream's radii and the light LodRange)
  * terrain decoration off; the shells' roof Textures hidden

(28 Dec, owner: "as default, people should have 60+ fps even on low end devices ... high end pc should have the HIGHEST quality
if they still maintain 60+ fps") Settings has one row now, Quality: AUTO / LOW / MEDIUM / HIGH / ULTRA. LOW = this low-end
mode. AUTO = shared/AutoQuality decides from what is measured here every 5 s: fps, memory, the graphics chip's time. A level
picked by hand stays. A phone starts on Low from the moment this module loads: the map streams in and the menu's city is
built before its save arrives, which is when a 2-4 GB phone runs out of memory.
Studio: player attribute TestLowEnd = true forces it on (false forces it off); workspace attribute
TestLowEnd (set in Edit) does the same from the start.
Saved as Settings.Performance ("Auto" | "Low" | "Normal" = picked by hand) and Settings.Graphics (the level). ]]
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Stats = game:GetService("Stats")
local AutoQuality = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("AutoQuality"))

local LowEnd = {}
LowEnd.on = false
LowEnd.SCALE = 0.5 -- the WorldFx.qualityScale() cap while on
LowEnd.STRAINED = 0.3 -- ...when even Low does not hold 60 (AUTO's level 0): fewer cars and people

local player = Players.LocalPlayer
local listeners: { (boolean) -> () } = {}
local function isPhone(): boolean
	return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end
local pick: string? = nil -- the level picked by hand; nil = AUTO
local auto = AutoQuality.new(isPhone())
local levelListeners: { () -> () } = {}

-- the roof Textures on the 1:1 building shells (24k of them in the place): hidden while on
local roofConn: RBXScriptConnection? = nil
local function setRoofs(hide: boolean)
	if roofConn then
		roofConn:Disconnect()
		roofConn = nil
	end
	local root = workspace:FindFirstChild("Yangon1to1")
	local shell = root and root:FindFirstChild("Buildings") and root.Buildings:FindFirstChild("Shell")
	if not shell then
		return
	end
	local v = if hide then 1 else 0
	task.spawn(function()
		for i, d in shell:GetDescendants() do
			if d:IsA("Texture") then
				d.LocalTransparencyModifier = v
			end
			if i % 5000 == 0 then
				task.wait()
			end
		end
	end)
	if hide then
		roofConn = shell.DescendantAdded:Connect(function(d)
			if d:IsA("Texture") then
				d.LocalTransparencyModifier = 1
			end
		end)
	end
end

-- (26 Dec) extras a weak phone does without (tag "LowHide": the tyre tracks, a see-through layer over every main road)
local CollectionService = game:GetService("CollectionService")
-- (1 Jan 2027, judge 5: "smoke on the road at night") the lamps turned the tyre tracks into black clouds: they go as the lamps come on
local wearNight = false
local function hideExtra(p: Instance)
	if p:IsA("BasePart") then
		p.Transparency = if LowEnd.on or wearNight then 1 else 0.02 -- (0.02: LaneWear.luau)
	end
end
function LowEnd.wearAtNight(on: boolean)
	if wearNight == on then
		return
	end
	wearNight = on
	for _, p in CollectionService:GetTagged("LowHide") do
		hideExtra(p)
	end
end
CollectionService:GetInstanceAddedSignal("LowHide"):Connect(hideExtra)

-- (2 Jan 2027) the bumps and shine on the famous places (tag "Bumps" on a SurfaceAppearance, tools/yangon/Pbr35.luau): two or three
-- more pictures a wall. A weak phone takes them off: the mesh still has its plain picture (TextureID)
local bumps: { [BasePart]: SurfaceAppearance } = setmetatable({}, { __mode = "k" }) :: any
local function setBumps(s: Instance)
	local p = s.Parent
	if LowEnd.on and p and p:IsA("MeshPart") and p.TextureID ~= "" then
		bumps[p] = s :: SurfaceAppearance
		s.Parent = nil
	end
end
CollectionService:GetInstanceAddedSignal("Bumps"):Connect(function(s)
	task.defer(setBumps, s) -- (a new parent can't be changed in the same moment)
end)

local function set(on: boolean)
	if LowEnd.on == on then
		return
	end
	LowEnd.on = on
	if player then
		player:SetAttribute("LowEnd", on)
	end
	for _, p in CollectionService:GetTagged("LowHide") do
		hideExtra(p)
	end
	if on then
		for _, s in CollectionService:GetTagged("Bumps") do
			setBumps(s)
		end
	else
		for p, s in bumps do
			if p.Parent then
				s.Parent = p
			end
		end
		table.clear(bumps)
	end
	for _, f in listeners do
		task.spawn(f, on)
	end
end

function LowEnd.changed(f: (boolean) -> ())
	table.insert(listeners, f)
end
-- any change of level (MainMenu: the picture and the render distance follow)
function LowEnd.levelChanged(f: () -> ())
	table.insert(levelListeners, f)
end

-- the extra cuts on top of the Graphics "Low" look (WorldFx.setQuality calls this after LookFx's
-- preset; switching off needs nothing here: the preset it runs first puts the effects back)
function LowEnd.applyWorld()
	for _, e in game:GetService("Lighting"):GetChildren() do
		if LowEnd.on and (e:IsA("BloomEffect") or e:IsA("SunRaysEffect") or e:IsA("DepthOfFieldEffect")) then
			e.Enabled = false
		elseif e:IsA("BlurEffect") then
			-- (Driving's motion blur only sets Size, so it is switched here and back)
			if LowEnd.on and e.Enabled then
				e.Enabled = false
				e:SetAttribute("LowEndOff", true)
			elseif not LowEnd.on and e:GetAttribute("LowEndOff") then
				e.Enabled = true
				e:SetAttribute("LowEndOff", nil)
			end
		end
	end
	if LowEnd.on then
		pcall(function()
			workspace.Terrain.Decoration = false
		end)
	end
	setRoofs(LowEnd.on)
end

-- true / false = forced by a test (see the top), nil = as the player has it
local function forced(): boolean?
	local test = player and player:GetAttribute("TestLowEnd")
	if test == nil and RunService:IsStudio() then
		test = workspace:GetAttribute("TestLowEnd") -- (Studio only: one left saved in the place switched Auto off live)
	end
	return if type(test) == "boolean" then test else nil
end

-- the level in use: "Low" | "Medium" | "High" | "Ultra"
function LowEnd.level(): string
	local test = forced()
	if test == true then
		return "Low"
	elseif test == false then
		return if pick and pick ~= "Low" then pick elseif isPhone() then "Medium" else "High"
	end
	return pick or AutoQuality.Levels[auto.level]
end
-- what the Quality row shows
function LowEnd.picked(): string
	return pick or "Auto"
end

local last: string? = nil
local lastCap = LowEnd.SCALE
-- the cap on every count while in low-end mode
function LowEnd.cap(): number
	return if pick == nil and forced() == nil and auto.level == 0 then LowEnd.STRAINED else LowEnd.SCALE
end
local function decide()
	local now = LowEnd.level()
	set(now == "Low")
	local cap = LowEnd.cap()
	if last ~= now or lastCap ~= cap then
		last, lastCap = now, cap
		for _, f in levelListeners do
			task.spawn(f)
		end
	end
end

local focused = true
UserInputService.WindowFocusReleased:Connect(function()
	focused = false
end)
UserInputService.WindowFocused:Connect(function()
	focused = true
end)

local function calm(): boolean
	local root = player and player.Character and player.Character.PrimaryPart
	return root == nil or root.AssemblyLinearVelocity.Magnitude < 25 -- (standing, walking, waiting at a light)
end

local function autoWatch()
	if not game:IsLoaded() then
		game.Loaded:Wait()
	end
	task.wait(10)
	local skipped = 0
	while true do
		local frames, gpu, t0 = 0, 0, os.clock()
		local froze = 0 -- s in frames over half a second: something loads. That says nothing about how fast the device draws
		local whole = focused
		local conn = RunService.RenderStepped:Connect(function(dt)
			if dt > 0.5 then
				froze += dt
				return
			end
			frames += 1
			gpu += Stats.RenderGPUFrameTime
			whole = whole and focused
		end)
		task.wait(AutoQuality.Window)
		conn:Disconnect()
		-- (2026-11-20) a locked / minimised PC draws nothing, one behind another window little: not a slow device
		local drawn = os.clock() - t0 - froze
		-- (28 Dec) too little of the window was drawn: look again; the fourth time in a row it counts, the device IS that slow
		if frames == 0 or drawn < AutoQuality.Window / 2 then
			skipped += 1
		else
			skipped = 0
		end
		if whole and (skipped == 0 or skipped >= 4) and pick == nil and forced() == nil then
			local fps = if skipped > 0 then frames / (drawn + froze) else frames / drawn
			local mem = Stats:GetTotalMemoryUsageMb()
			if AutoQuality.step(auto, isPhone(), fps, mem, gpu / math.max(frames, 1), calm()) then
				print(string.format("[LowEnd] auto: %.0f fps, %.0f MB, gpu %.1f ms -> %s", fps, mem, gpu / math.max(frames, 1) * 1000, AutoQuality.Levels[auto.level] .. (if auto.level == 0 then " (fewer cars and people)" else "")))
				decide()
			end
		end
	end
end

-- the level a save asks for, nil = AUTO. A phone's old Graphics choice (before 28 Dec) never counted while it was low-end, so
-- it counts only when Performance says it was picked over that
local function pickOf(st: { [string]: any }): string?
	if st.Performance == "Low" then
		return "Low"
	end
	local by = st.Performance == "Normal" or (st.Performance == nil and not isPhone())
	return if by and table.find(AutoQuality.Levels, st.Graphics) then st.Graphics else nil
end

-- at start, from the saved settings (before Traffic / Pedestrians start, so their counts follow it)
function LowEnd.init(settings: { [string]: any })
	pick = pickOf(settings)
	decide()
	if player then
		player:GetAttributeChangedSignal("TestLowEnd"):Connect(decide)
	end
	task.spawn(autoWatch)
end

-- the Quality row: "Auto" or a level; writes the save's two fields
function LowEnd.choose(st: { [string]: any }, name: string)
	if name == "Auto" then
		st.Performance = "Auto"
		auto = AutoQuality.new(isPhone())
	else
		st.Performance = if name == "Low" then "Low" else "Normal"
		st.Graphics = name
	end
	pick = if name == "Auto" then nil else name
	decide()
end

decide() -- (24 Dec) a first answer right away (phone or not); init() decides again with the saved choice

return LowEnd
