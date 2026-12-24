--[[
	Guide (client; owner approved 24 Nov 2026: "the first 5 minutes for new players"; vault
	"City Legends/2026-11-24 First 5 minutes for new players.md"; server/Guide.lua keeps the step)
	Runs only while the player attribute "Guide" is set (a new save). One hint pill at a time, in the
	StartPrompt's style (PackKit: outlined tile, pulsing gold square, red X) at the top middle under the
	job bar (the road and the car stay clear), never over a menu, a screen, the start-up
	prompt, a popup or a toast:
	  1  the menu's own "Pick your first car" does the talking (no pill)
	  2  car out -> the Delivery job is taken for you (JobsClient then shows the dispatch label, the
	     beam and the minimap blip); pill: "Drive to the green beam ..." with an arrow that turns
	     toward the dispatch, "Stop next to the DELIVERY sign ..." when close
	  3  a run started (Activities) -> "Deliver the parcel to <drop> ...", the beam on the drop
	  4  paid -> after the pay popups: "Next goal: <the next Legends Path goal> · +$X" (tap: GOALS)
	The X on the pill skips the whole guide (saved). Kid-sim numbers: tools/kidsim_first5.py.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local ActivityData = require(Shared:WaitForChild("ActivityData"))
local UI = require(script.Parent:WaitForChild("UI"))
local Pack = require(script.Parent:WaitForChild("PackKit"))
local Driving = require(script.Parent:WaitForChild("Driving"))
local Activities = require(script.Parent:WaitForChild("Activities"))
local Minimap = require(script.Parent:WaitForChild("Minimap"))
local MainMenu = require(script.Parent:WaitForChild("MainMenu")) :: any
local GoalsClient = require(script.Parent:WaitForChild("GoalsClient")) :: any

local player = Players.LocalPlayer
local kit = UI.kit

local Guide = {}

local DONE = 99
local NEAR = 90 -- studs: "stop here" instead of "drive to"
local GOAL_SECONDS = 12 -- the next-goal pill stays this long (or until tapped / closed)

local call: RemoteFunction? = nil
local pill: Frame? = nil
local pillText: TextLabel
local arrow: ImageLabel
local goalMark: Frame
local badge: any
local tapArea: TextButton
local onTap: (() -> ())? = nil
local topSlot = UDim2.new()

local function ask(what: string, arg: any?): any
	if not call then
		return nil
	end
	local ok, res = pcall(function()
		return (call :: RemoteFunction):InvokeServer(what, arg)
	end)
	return if ok then res else nil
end

local function step(): number
	return tonumber(player:GetAttribute("Guide")) or DONE
end

-- the pill (built once)
local function build()
	local new = kit.new
	local touch = UI.isTouch
	local h = if touch then 46 else 74
	local k = Pack.scaleNow()
	local mid, w = Pack.mid(if touch then 400 else 720)
	topSlot = UDim2.new(0.5, mid * k, 0, (if touch then 48 else 84) * k)
	local f = Pack.scaled({
		Name = "GuideHint",
		AnchorPoint = Vector2.new(0.5, 0),
		-- (first test: in the StartPrompt's slot it hid the road, the dispatch sign and met the toasts)
		Position = UDim2.new(0.5, mid, 0, if touch then 48 else 84),
		Size = UDim2.fromOffset(w, h),
		Visible = false,
		Parent = UI.screen(),
	})
	-- (24 Dec) the outlined tile, the white arrow on a dark square, the red X
	Pack.piece("tile", nil, { Size = UDim2.fromScale(1, 1), Parent = f })
	local s = math.floor(h * 0.68)
	badge = Pack.piece("dark", nil, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, h * 0.16, 0.47, 0), Size = UDim2.fromOffset(s, s), ZIndex = 2, Parent = f })
	-- the arrow: the kit's own, on the square in the goals' colour, turned toward the target
	arrow = Pack.icon("up", s * 0.72, { Name = "Way", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 3, Parent = badge })
	goalMark = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false, ZIndex = 3, Parent = badge })
	Pack.icon("flag", s * 0.72, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 3, Parent = goalMark })
	pillText = Pack.text("", if touch then 14 else 26, 0, {
		TextWrapped = false, -- (one line: wrapped it went to two small lines)
		TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(h + 2, 0),
		Size = UDim2.new(1, -(h + 2) - h * 0.6, 0.94, 0),
		ZIndex = 2,
		Parent = f,
	})
	Pack.fitLine(pillText, function() -- (a long drop name: smaller, never cut, never two lines)
		return if touch then 17 else 31
	end, 9.5)
	tapArea = new("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.new(1, -38, 1, 0), ZIndex = 4, Parent = f })
	tapArea.Activated:Connect(function()
		if onTap then
			onTap()
		end
	end)
	-- X (red = close): skips the whole guide
	local x = new("TextButton", {
		Name = "Skip",
		Text = "",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 10, 0, -10),
		Size = UDim2.fromOffset(h, h),
		ZIndex = 5,
		Parent = f,
	})
	Pack.piece("x", nil, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.fromOffset(h * 0.62, h * 0.62), ZIndex = 6, Parent = x })
	x.Activated:Connect(function()
		f.Visible = false
		player:SetAttribute("GuideSkipped", true) -- (hides it at once; the server's answer clears "Guide")
		task.spawn(function()
			for _ = 1, 5 do
				if ask("skip") ~= nil then
					break
				end
				task.wait(0.5)
			end
		end)
	end)
	pill = f
end

-- (24 Dec) a phone has one place at the top: a race question or a speed trap's result goes first
local function placeTaken(): boolean
	local all = player:FindFirstChild("PlayerGui")
	local races, results = all and all:FindFirstChild("ActivitiesHUD"), all and all:FindFirstChild("Challenges")
	local result: any = results and results:FindFirstChild("Result", true)
	return UI.isTouch and ((races ~= nil and races:FindFirstChild("DuelCard") ~= nil) or (result ~= nil and result.Visible))
end

-- nothing over a menu, a screen, the start-up prompt or while walking
local function blocked(): boolean
	local screen = UI.screen()
	local hud = screen and screen:FindFirstChild("HUD")
	return not Driving.isDriving()
		or (MainMenu.isOpen and MainMenu.isOpen())
		or UI.isGarageOpen()
		or (hud ~= nil and hud:FindFirstChild("StartPrompt") ~= nil)
		or UI.messageShowing()
		or placeTaken()
		or UI.chaseOn -- (24 Dec) wanted, or in the lockup
		or (tonumber(player:GetAttribute("Loot")) or 0) > 0 -- (the loot card says where to go)
end

local function show(text: string, target: Vector3?, tap: (() -> ())?)
	if not pill then
		build()
	end
	-- (24 Dec) always at the top: the lower slot covered the car and the fuel bar while driving up to the dispatch
	local pp = pill :: Frame
	pp.Position = topSlot
	-- (26 Nov, modern-HUD study: keep the middle third of a phone clear) while you drive on a phone the level and job
	-- bars hide (UI.setSpeed), so the pill takes their place at the top edge instead of sitting over the road
	-- (24 Dec: on every device, and whenever no job bar is up)
	if UI.topBarsHidden() then
		pp.Position = UDim2.new(0.5, topSlot.X.Offset, 0, if UI.isTouch then 12 else 24)
	end
	pillText.Text = text
	onTap = tap
	arrow.Visible = target ~= nil
	goalMark.Visible = target == nil
	local cam = Workspace.CurrentCamera
	if target and cam then
		-- (0 = straight ahead, turning as the target goes round the camera)
		local v = cam.CFrame:VectorToObjectSpace(target - cam.CFrame.Position)
		arrow.Rotation = math.deg(math.atan2(v.X, -v.Z))
	end
	arrow.ImageTransparency = 0.15 - 0.15 * math.cos(os.clock() * 4) -- (the StartPrompt's pulse)
	local p = pill :: Frame
	p.Visible = player:GetAttribute("GuideSkipped") ~= true and not blocked()
end

local function hide()
	if pill then
		pill.Visible = false
	end
end

local function flat(a: Vector3, b: Vector3): number
	return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
end

local function nearestDispatch(from: Vector3): Vector3?
	local best, bestD = nil, math.huge
	for _, d in ActivityData.dispatch do
		local dd = flat(d.pos, from)
		if dd < bestD then
			best, bestD = d.pos, dd
		end
	end
	return best
end

-- the drop of the delivery run on now (Activities' target is a race checkpoint in a race)
local function dropName(pos: Vector3?): string?
	if pos then
		for _, p in ActivityData.dropPoints do
			if flat(p.pos, pos) < 1 then
				return p.name
			end
		end
	end
	return nil
end

local tookJob = false
local goalShown = false
-- (second test: setting the waypoint again after the minimap cleared it on arrival brought "You've
-- arrived" back every check, and the hint waited behind it for good) once per target
local wpFor: Vector3? = nil
local function waypoint(pos: Vector3, here: Vector3?)
	-- (again only when something else cleared it while you are still far: the minimap's arrival is 40)
	if wpFor ~= pos or (Minimap.getWaypoint() == nil and here ~= nil and flat(here, pos) > NEAR) then
		wpFor = pos
		Minimap.setWaypoint(pos)
	end
end
local lastRun = -10 -- when a delivery run was last on
local asked: { [number]: boolean } = {}
local function report(n: number)
	if not asked[n] then
		asked[n] = true
		task.spawn(function()
			if ask("step", n) == nil then
				asked[n] = nil -- (no answer: the server's 0.2 s limit or not loaded yet; try again next check)
			end
		end)
	end
end

local function tick()
	local s = step()
	if s >= DONE or s <= 1 then
		if s == 1 and Driving.isDriving() then
			report(2) -- the first car is out
		end
		hide()
		return
	end
	if not tookJob then
		tookJob = true
		local jobCall = ReplicatedStorage:FindFirstChild("Remotes") and ReplicatedStorage.Remotes:FindFirstChild("JobCall")
		if jobCall then
			task.spawn(function()
				pcall(function()
					(jobCall :: RemoteFunction):InvokeServer("take", "delivery")
				end)
			end)
		end
	end
	local root = Driving.getRoot()
	local here = if root then root.Position else nil
	if s == 4 then
		if not goalShown then
			goalShown = true
			hide()
			task.spawn(function()
				task.wait(2.5) -- (after the DELIVERED / LEVEL popups)
				-- (first test: "the cheapest dealer car" was $110,000, hours away: the Legends Path's next
				-- goal is minutes away, pays, and the GOALS screen shows the ones after it)
				local _, _, goal = GoalsClient.getState()
				if type(goal) ~= "table" or type(goal.text) ~= "string" then
					report(DONE)
					return
				end
				local text = string.format("Next goal: %s · +%s", goal.text, UI.formatCash(tonumber(goal.cash) or 0))
				local t0 = os.clock()
				local tapped = false
				while step() == 4 and os.clock() - t0 < GOAL_SECONDS and not tapped do
					show(text, nil, function()
						tapped = true
						GoalsClient.open()
					end)
					task.wait()
				end
				hide()
				report(DONE)
			end)
		end
		return
	end
	-- (24 Dec) another job was picked: no delivery hints until it is quit
	local tag = Players.LocalPlayer:GetAttribute("JobTag")
	if type(tag) == "string" and not string.find(tag, "Delivery", 1, true) then
		hide()
		return
	end
	-- (step 4 "paid" is the server's: a delivery that pays notes "jobs"; a late one doesn't)
	local drop = Activities.getTarget()
	local name = dropName(drop)
	if drop and name then
		-- a delivery run is on
		lastRun = os.clock()
		if s < 3 then
			report(3)
		end
		waypoint(drop, here) -- (the beam on the drop; JobsClient clears its own when a run starts)
		local close = here ~= nil and flat(here, drop) < NEAR
		show(if close then "Stop at the beam to deliver" else string.format("Deliver to %s: follow the arrow", name), drop)
		return
	end
	-- (25 Dec: the server's "paid" takes a moment, and the first hint came back for 3 s after the delivery)
	local target = if here and os.clock() - lastRun > 5 then nearestDispatch(here) else nil
	if not target then
		hide()
		return
	end
	if Minimap.getWaypoint() == nil then
		waypoint(target, here) -- (JobsClient puts it there once the Delivery job is on; this covers a slow answer)
	end
	local close = flat(here :: Vector3, target) < NEAR
	show(if close then "Stop next to the DELIVERY sign to load the parcel" else "Follow the arrow to your first delivery job", target)
end

function Guide.init()
	local remotes = ReplicatedStorage:WaitForChild("Remotes", 20)
	call = remotes and remotes:WaitForChild("GuideCall", 20) :: RemoteFunction?
	if not call then
		warn("[CityLegends] Guide: no GuideCall remote")
		return
	end
	local acc = 0
	RunService.RenderStepped:Connect(function(dt)
		if step() >= DONE then
			if pill and pill.Visible then
				pill.Visible = false
			end
			return
		end
		-- the arrow turns every frame; the rest is checked 5 times a second
		acc += dt
		if acc < 0.2 then
			if pill and pill.Visible and arrow.Visible then
				local cam = Workspace.CurrentCamera
				local drop = Activities.getTarget()
				local root = Driving.getRoot()
				local target = if dropName(drop) then drop else (root and nearestDispatch(root.Position))
				if cam and target then
					local v = cam.CFrame:VectorToObjectSpace(target - cam.CFrame.Position)
					arrow.Rotation = math.deg(math.atan2(v.X, -v.Z))
				end
				arrow.ImageTransparency = 0.15 - 0.15 * math.cos(os.clock() * 4)
			end
			return
		end
		acc = 0
		local ok, err = pcall(tick)
		if not ok then
			warn("[CityLegends] Guide:", err)
		end
	end)
end

return Guide
