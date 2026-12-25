--!strict
--[[ Low-end mode (2026-11-19, owner: the game must run on cheap Android phones; ~93% of players on
phones in Myanmar, 3-4 GB RAM, old Mali / Adreno). Settings > Graphics "Performance": AUTO / LOW-END /
NORMAL, saved as Settings.Performance ("Auto" | "Low" | "Normal").

What it turns down (measured 19 Nov, vault note "2026-11-19 Performance - low-end mode"):
  * WorldFx.qualityScale() capped at 0.5: fewer traffic cars / pedestrians / parked cars and people,
    shorter light LOD, no light shadows, fewer particles, marks and weather drops
  * the Graphics "Low" look (no shadows, glow, sun rays, fog; low reflections) and no Bloom / depth of field
  * Render distance Low (x0.5 on the kit stream's radii and the light LodRange)
  * terrain decoration off; the shells' roof Textures hidden

Auto: phones (touch, no keyboard) start low-end, because the load is the moment a 3 GB phone runs out
of memory; after 25 s in the world a phone that holds ~55 fps under PHONE_OUT_MB goes back to normal
(traffic counts stay until the next join). Any device that runs under 28 fps for 25 s goes low-end, and
so does a phone over PHONE_IN_MB, whatever its fps.
(24 Dec, owner: "most of the target audiences are gonna be on low end phones") a phone is low-end from the
moment this module loads, not from when its save arrives: the map streams in and the menu's city is built
before that, which is when a 2-4 GB phone runs out of memory.
Studio: player attribute TestLowEnd = true forces it on (false forces it off); workspace attribute
TestLowEnd (set in Edit) does the same from the start.
Not game look on PC: a PC on Auto stays normal unless it is that slow. ]]
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Stats = game:GetService("Stats")

local LowEnd = {}
LowEnd.on = false
LowEnd.mode = "Auto" -- "Auto" | "Low" | "Normal"
LowEnd.SCALE = 0.5 -- the WorldFx.qualityScale() cap while on

local player = Players.LocalPlayer
local listeners: { (boolean) -> () } = {}
-- (24 Dec) a 2-4 GB phone's app is closed at roughly 1.3-2 GB, so 1,800 MB was no limit at all. Out of low-end only
-- with room to spare (normal mode needs a few hundred MB more), back in before it runs out
local PHONE_OUT_MB, PHONE_IN_MB = 1200, 1600

local function isPhone(): boolean
	return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end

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
local function hideExtra(p: Instance)
	if p:IsA("BasePart") then
		p.LocalTransparencyModifier = if LowEnd.on then 1 else 0
	end
end
CollectionService:GetInstanceAddedSignal("LowHide"):Connect(hideExtra)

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
	for _, f in listeners do
		task.spawn(f, on)
	end
end

-- MainMenu re-applies its settings when this changes (Graphics look, render distance)
function LowEnd.changed(f: (boolean) -> ())
	table.insert(listeners, f)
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

local function autoWatch()
	-- (27 Nov, owner: "when ur lagging, the terrain is in like the roblox optimizing state" and it stays) this used
	-- to check once per join, so one lag spell (the load, a fast travel) kept the flat Low look for the whole
	-- session. Now it checks every minute: 25 s of frames, then low-end on under 28 fps, back off at 55+.
	task.wait(10)
	local drops = 0
	while drops < 3 do -- shortcut: after 3 drops a flip-flopping device stays low-end; raise if players complain
		local frames, t0 = 0, os.clock()
		local conn = RunService.RenderStepped:Connect(function()
			frames += 1
		end)
		task.wait(25)
		conn:Disconnect()
		-- (2026-11-20) a locked / minimised PC draws nothing: that is not a slow device
		-- (the workspace hook is Studio-only, as in decide(): a TestLowEnd left saved in the place switched Auto off live)
		local auto = LowEnd.mode == "Auto" and (player and player:GetAttribute("TestLowEnd")) == nil
			and not (RunService:IsStudio() and workspace:GetAttribute("TestLowEnd") ~= nil)
		if frames > 0 and auto then
			local fps = frames / (os.clock() - t0)
			local mem = Stats:GetTotalMemoryUsageMb()
			local phone = isPhone()
			if LowEnd.on and fps >= 55 and mem < (if phone then PHONE_OUT_MB else 1800) then
				set(false)
			elseif not LowEnd.on and (fps < 28 or (phone and mem > PHONE_IN_MB)) then
				set(true)
				drops += 1
			end
			print(string.format("[LowEnd] auto: %.0f fps, %.0f MB -> %s", fps, mem, if LowEnd.on then "low-end" else "normal"))
		end
		task.wait(35)
	end
end

local function decide()
	local test = player and player:GetAttribute("TestLowEnd")
	if test == nil and RunService:IsStudio() then
		test = workspace:GetAttribute("TestLowEnd") -- (Studio: set in Edit before Play, so counts follow it)
	end
	if type(test) == "boolean" then
		set(test)
	elseif LowEnd.mode == "Low" then
		set(true)
	elseif LowEnd.mode == "Normal" then
		set(false)
	else
		set(isPhone())
	end
end

-- at start, from the saved settings (before Traffic / Pedestrians start, so their counts follow it)
function LowEnd.init(settings: { [string]: any })
	local m = settings.Performance
	LowEnd.mode = if m == "Low" or m == "Normal" then m else "Auto"
	decide()
	if player then
		player:GetAttributeChangedSignal("TestLowEnd"):Connect(decide)
	end
	task.spawn(autoWatch)
end

-- Settings row
function LowEnd.setMode(m: string)
	LowEnd.mode = if m == "Low" or m == "Normal" then m else "Auto"
	decide()
end

decide() -- (24 Dec) a first answer right away (Auto: phone or not); init() decides again with the saved choice

return LowEnd
