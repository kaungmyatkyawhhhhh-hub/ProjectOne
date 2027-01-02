--[[
	JobsClient (see server/Jobs.lua; owner approved 18 Nov 2026: jobs with ranks and paychecks)
	  * (19 Nov) the job list is the main menu's JOBS tab (E at the kiosk, the job bar or the HUD's
	    JOBS icon open it); this module gives it the state and the calls
	  * the job bar at the top middle: job, rank title, progress to the next rank, the next
	    paycheck (it ticks only while you're on duty)
	  * the target of an active job (bus stop, fare, patrol point) or your post: a ring on the
	    ground, the minimap waypoint; stopping in the ring reports it (the server checks and pays)
	Same look as the other screens (UI.kit, the GOALS screen's panel and rows).
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local JobRules = require(Shared:WaitForChild("JobRules"))
local Strings = require(Shared:WaitForChild("Strings"))
local Ask = require(script.Parent:WaitForChild("Ask"))
local UI = require(script.Parent:WaitForChild("UI"))
local Pack = require(script.Parent:WaitForChild("PackKit"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local SoundPlay = require(script.Parent:WaitForChild("SoundPlay"))
local Driving = require(script.Parent:WaitForChild("Driving"))
local Minimap = require(script.Parent:WaitForChild("Minimap"))
local TaxiGuest = require(script.Parent:WaitForChild("TaxiGuest")) :: any
local Activities = require(script.Parent:WaitForChild("Activities"))
local ActivityData = require(Shared:WaitForChild("ActivityData"))

local JobsClient = {}

local J = Config.Jobs
local Theme = Config.Theme
local kit = UI.kit
local new, tween = kit.new, kit.tween
local GOLD = Theme.Accent2
local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

local call: RemoteFunction? = nil
local state: { [string]: any } = {}
local stateAt = 0
local bar: Frame? = nil
local barLeft: TextLabel? = nil
local barRight: TextLabel? = nil
local barFill: Frame? = nil
local refreshAsk: () -> () = function() end -- (the shift card, below)
local ring: BasePart? = nil
local ringLabel: TextLabel? = nil
local targetKey = ""
local myWaypoint = false
local held = 0
local asking = false

local function invoke(what: string, arg: any?): any
	return Ask.any(call, what, arg)
end

local function clock(s: number): string
	s = math.max(0, math.floor(s))
	return string.format("%d:%02d", math.floor(s / 60), s % 60)
end

---------------------------------------------------------------------
-- The job bar (24 Dec: top middle, outlined words over a thin gold bar; it hides while you drive)
---------------------------------------------------------------------
local function buildBar()
	local hud = UI.screen():FindFirstChild("HUD")
	if not hud then
		return
	end
	local touch = UI.isTouch
	local mid, w = Pack.mid(if touch then 264 else 470)
	local f = Pack.scaled({
		Name = "JobBar",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, mid, 0, if touch then 8 else 16),
		Size = UDim2.fromOffset(w, if touch then 32 else 54),
		Visible = false,
		Parent = hud:FindFirstChild("TopBars") or hud, -- (19 Nov: hidden while driving)
	})
	local size, line = if touch then 12 else 20, if touch then 4 else 6
	local h = if touch then 20 else 32
	barLeft = Pack.text("", size, line, { TextColor3 = Pack.WHITE, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Size = UDim2.new(0.58, -4, 0, h), Parent = f })
	barRight = Pack.text("", size, line, { TextColor3 = Pack.MONEY, TextXAlignment = Enum.TextXAlignment.Right, AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.new(0.42, -4, 0, h), Parent = f })
	local _, fill = Pack.thin({ AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, if touch then 2 else 4), Parent = f })
	barFill = fill
	local b: TextButton = new("TextButton", { Name = "Open", Text = "", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, if touch then 14 else 0), ZIndex = 3, Parent = f })
	b.Activated:Connect(function()
		Audio.click()
		JobsClient.open()
	end)
	bar = f
end

local function refreshBar()
	local b, l, r, f = bar, barLeft, barRight, barFill
	if not (b and l and r and f) then
		return
	end
	local job = JobRules.byId(J, state.job)
	-- (24 Dec: "Off duty" said nothing worth the middle of the screen; a post worker away from his post still sees where to go)
	local go = job ~= nil and job.kind == "post" and not state.asleep
	-- (1 Jan 2027: wanted on foot, the stars stand in this place)
	-- (2 Jan: nor while a task has its own sentence there)
	b.Visible = job ~= nil and not UI.jobLine and (state.onDuty == true or go) and ((Players.LocalPlayer:GetAttribute("Wanted") :: number?) or 0) == 0
	if not job then
		return
	end
	-- (24 Dec) the rank's name only: job and rank together never fitted ("DELIVERY · PARCEL RUNNER...")
	l.Text = string.upper(state.title or job.name) .. "  R" .. tostring(state.rank or 1) .. "/5"
	local k = if (state.span or 0) > 0 then math.clamp((state.into or 0) / state.span, 0, 1) else 1
	tween(f, 0.3, { Size = UDim2.fromScale(k, 1) })
	if not state.onDuty then
		r.Text = if go then "Go to your post" else "Off duty"
		r.TextColor3 = Pack.WHITE
	else
		local left = (state.payIn or 0) - (os.clock() - stateAt)
		r.Text = "PAY " .. UI.formatCash(state.paycheck or 0) .. " in " .. clock(left)
		r.TextColor3 = Pack.MONEY
	end
end

---------------------------------------------------------------------
-- The target ring (stop / fare / patrol point / post) and the minimap waypoint
---------------------------------------------------------------------
local function target(): (Vector3?, string?)
	local job = JobRules.byId(J, state.job)
	if not job then
		return nil, nil
	end
	if job.kind == "post" then
		return job.post, string.upper(job.name) .. " · stand here"
	end
	local t = state.task
	if type(t) == "table" and typeof(t.pos) == "Vector3" then
		if t.by then
			return t.pos, "ALARM · " .. tostring(t.name)
		end
		local what = if t.kind == "stop" then "BUS STOP" elseif t.kind == "pickup" then "PICK UP" elseif t.kind == "fare" then "DROP OFF" else "PATROL · stop for radar"
		return t.pos, what .. " · " .. tostring(t.name)
	end
	-- delivery: the nearest dispatch ring until a run starts (then Activities shows the drop)
	if job.id == "delivery" and not Activities.getTarget() then
		local root = Driving.getRoot()
		local here = if root then root.Position else camera.CFrame.Position
		local best, bestD = nil, math.huge
		for _, d in ActivityData.dispatch do
			local dd = (d.pos - here).Magnitude
			if dd < bestD then
				best, bestD = d, dd
			end
		end
		if best then
			return best.pos, "DELIVERY · stop here"
		end
	end
	return nil, nil
end

local function refreshTarget()
	local pos, text = target()
	local key = if pos then tostring(pos) else ""
	if key == targetKey then
		return
	end
	targetKey = key
	held = 0
	if not pos then
		if ring then
			ring.Transparency = 1
		end
		if ringLabel then
			ringLabel.Text = ""
		end
		if myWaypoint then
			myWaypoint = false
			if not player:GetAttribute("WorkJob") then -- (client/WorkWorld has set its own by now)
				Minimap.setWaypoint(nil)
			end
		end
		return
	end
	local p = ring
	if not p then
		p = Instance.new("Part")
		p.Name = "JobTarget"
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.CastShadow = false
		p.Shape = Enum.PartType.Cylinder
		p.Material = Enum.Material.Neon
		p.Color = GOLD
		p.Parent = workspace
		local bb = Instance.new("BillboardGui")
		bb.Size = UDim2.fromOffset(260, 40)
		bb.StudsOffset = Vector3.new(0, 9, 0)
		bb.MaxDistance = 600
		bb.LightInfluence = 0
		bb.Parent = p
		local t = Pack.text("", 17, 4, { TextColor3 = Pack.WHITE, Parent = bb })
		t:AddTag("LangText")
		ring, ringLabel = p, t
	end
	local job = JobRules.byId(J, state.job)
	local d = if job and job.kind == "post" then J.PostRadius * 2 else J.ArriveRadius * 1.4
	p.Size = Vector3.new(0.3, d, d)
	p.CFrame = CFrame.new(pos + Vector3.new(0, 0.35, 0)) * CFrame.Angles(0, 0, math.rad(90))
	-- (owner, 2026-11-21: "remove the delivery job blue neon circle area"): no ring for delivery, label + waypoint only
	p.Transparency = if job and job.id == "delivery" then 1 else 0.6
	if ringLabel then
		-- (24 Nov, first-5 test: at the dispatch it lay over the dispatch's own DELIVERY JOBS sign) none for delivery
		ringLabel.Text = if job and job.id == "delivery" then "" else text or ""
	end
	myWaypoint = true
	-- (27 Nov, owner: "the delivery job beam are annoying") delivery: the minimap blip only, no light beam in the world
	Minimap.setWaypoint(pos, job ~= nil and job.id == "delivery")
end

local alarmBy: number? = nil
local alarmSaid = -1
local function setState(st: any)
	if type(st) ~= "table" then
		return
	end
	state = st
	stateAt = os.clock()
	TaxiGuest.task(if st.job == "taxi" then st.task else nil)
	local alarm = type(st.task) == "table" and st.task.by
	if alarm and alarm ~= alarmBy then -- (1 Jan) the police radio: an alarm against the clock
		UI.toast(string.format("ALARM! You have %d seconds", math.max(1, math.floor(alarm - workspace:GetServerTimeNow()))), Theme.Danger)
		SoundPlay.play("Spotted", 0.8)
	end
	alarmBy = alarm or nil
	Activities.showDispatch(st.job == "delivery")
	refreshBar()
	refreshTarget()
	refreshAsk()
end

-- stopped in the ring: report it (police hold still RadarSeconds: the radar check)
local function update(dt: number)
	local t = state.task
	local root = Driving.getRoot()
	if ringLabel and type(t) == "table" and t.by then
		local left = math.max(0, math.ceil(t.by - workspace:GetServerTimeNow()))
		if left ~= alarmSaid then
			alarmSaid = left
			ringLabel.Text = if left > 0 then string.format("ALARM · %d s", left) else "TOO LATE · come all the same"
			if left > 0 and left <= 5 then
				Audio.play("RobTick", 0.6, 1.3)
			end
		end
	end
	if asking or type(t) ~= "table" or typeof(t.pos) ~= "Vector3" or not root or not Driving.isDriving() then
		held = 0
		return
	end
	local d = Vector3.new(root.Position.X - t.pos.X, 0, root.Position.Z - t.pos.Z).Magnitude
	if d > J.ArriveRadius * 0.85 or Driving.getSpeed() > J.StopSps * 0.8 then
		held = 0
		return
	end
	held += dt
	if held < (if t.kind == "patrol" and not t.by then J.RadarSeconds else 0.5) then
		return
	end
	held = 0
	asking = true
	task.spawn(function()
		local res = invoke("arrive")
		if type(res) == "table" and res.ok then
			if (res.cash or 0) > 0 then
				UI.popup(tostring(res.what), res.cash, Theme.Money)
				Audio.cutUp(3, "JOB")
			else
				UI.popup(tostring(res.what), 0, Theme.Money)
				Audio.play("tick", 0.7, 1.2)
			end
		end
		task.wait(1)
		asking = false
	end)
end

---------------------------------------------------------------------
-- (19 Nov, owner: jobs like Southwest Florida) the job list is the main menu's JOBS tab now
-- (MainMenu buildJobs); the old JOB CENTER screen is gone. The kiosk, the job bar and the HUD's
-- JOBS icon open that tab through UI.onJobsButton (set in Main.client)
---------------------------------------------------------------------
function JobsClient.open()
	if UI.onJobsButton then
		UI.onJobsButton()
	end
end

function JobsClient.getState(): { [string]: any }
	return state
end

-- a JobCall from the JOBS tab (take / quit / vehicle / keep); its new state goes on the bar too
function JobsClient.call(what: string, arg: any?): any
	local res = invoke(what, arg)
	if type(res) == "table" and res.state then
		setState(res.state)
	end
	return res
end

-- "Still on shift?" under the job bar: the AFK post check (no tap in JobsData.ShiftAnswer: off duty)
local askCard: Frame? = nil
refreshAsk = function()
	local show = state.ask == true or state.asleep == true
	UI.setBadge("Jobs", if show then 1 else 0)
	if not show then
		if askCard then
			askCard.Visible = false
		end
		return
	end
	local card = askCard
	if not card then
		local hud = UI.screen():FindFirstChild("HUD")
		if not hud then
			return
		end
		local touch = UI.isTouch
		local mid, w = Pack.mid(if touch then 340 else 620)
		local h, side = if touch then 60 else 90, if touch then 136 else 236
		local c: Frame = Pack.scaled({
			Name = "JobShiftCheck",
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, mid, 0, if touch then 48 else 84),
			Size = UDim2.fromOffset(w, h),
			ZIndex = 20,
			Parent = hud,
		})
		Pack.strip({ Size = UDim2.fromScale(1, 1), ZIndex = 20, Parent = c })
		Pack.text("", if touch then 13 else 22, 0, { Name = "Q", TextColor3 = Pack.WHITE, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(h * 0.26, 0), Size = UDim2.new(1, -side - h * 0.5, 1, 0), ZIndex = 21, Parent = c })
		local b = Pack.button("green", "KEEP WORKING", if touch then 14 else 24, { Name = "Keep", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -h * 0.12, 0.5, 0), Size = UDim2.fromOffset(side, h * 0.78), ZIndex = 21, Parent = c })
		b.Activated:Connect(function()
			Audio.click()
			JobsClient.call("keep")
		end)
		askCard, card = c, c
	end
	local f = card :: Frame
	f.Visible = true
	local q = f:FindFirstChild("Q") :: TextLabel
	q.Text = "STILL ON SHIFT?" -- (the bar over it says "Off duty")
end

function JobsClient.init()
	if not (J.On and Config.activeMap() == "Yangon") then
		return
	end
	require(script.Parent:WaitForChild("MapSigns")).jobNow = function(): string? -- (the maps show your job's place)
		return state.job
	end
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	call = remotes:WaitForChild("JobCall", 30) :: RemoteFunction?
	local push = remotes:WaitForChild("JobPush", 30) :: RemoteEvent?
	buildBar()
	if push then
		push.OnClientEvent:Connect(function(msg: any)
			if type(msg) ~= "table" then
				return
			end
			if msg.kind == "state" then
				setState(msg.state)
			elseif msg.kind == "open" then
				JobsClient.open()
			elseif msg.kind == "toast" then
				UI.toast(tostring(msg.text))
			elseif msg.kind == "stillthere" then
				UI.toast("Still on shift? Tap KEEP WORKING within " .. math.floor((tonumber(msg.seconds) or 300) / 60) .. " min, or you go off duty", Theme.Warning)
				Audio.play("tick", 0.7, 1.2)
			elseif msg.kind == "offshift" then
				UI.toast("Off duty: no answer. Tap KEEP WORKING to start again", Theme.Warning)
			elseif msg.kind == "paid" then
				UI.popup(if msg.double then "PAYCHECK x2" else "PAYCHECK", tonumber(msg.cash) or 0, Theme.Money)
				Audio.cutUp(4, "PAY")
			elseif msg.kind == "promoted" then
				UI.popup("PROMOTED: " .. string.upper(tostring(msg.title)), 0, Theme.Money)
				UI.toast(tostring(msg.job) .. " rank " .. tostring(msg.rank) .. ": paycheck now " .. UI.formatCash(tonumber(msg.paycheck) or 0), Theme.Money)
				Audio.cutUp(8, "goal")
			elseif msg.kind == "task" then
				UI.popup(tostring(msg.what), tonumber(msg.cash) or 0, Theme.Money)
				UI.toast(tostring(msg.name))
			elseif msg.kind == "work" then -- (1 Jan 2027) a piece of hands-on work is paid (server/Work.lua)
				UI.popup(Strings.get(tostring(msg.name)), tonumber(msg.cash) or 0, Theme.Money)
				Audio.ui("Cash")
			elseif msg.kind == "ticketed" then
				UI.toast("Officer " .. tostring(msg.by) .. " clocked you at " .. tostring(msg.kmh) .. " km/h (limit " .. tostring(msg.limit) .. ")", Theme.Warning)
			end
		end)
	end
	-- (21 Nov, "make the loading screen load fast") asked in the background: this round trip held the start 0.4-0.8 s
	task.spawn(function()
		setState(invoke("state"))
	end)
	RunService.Heartbeat:Connect(update)
	-- (19 Nov) Roblox kicks after 20 idle minutes: a player on duty at a post is rejoined first (the
	-- server decides and teleports; not officially approved by Roblox: watch moderation)
	player.Idled:Connect(function(seconds: number)
		local job = JobRules.byId(J, state.job)
		if job and job.kind == "post" and state.onDuty then
			invoke("idle", seconds)
		end
	end)
	-- the paycheck countdown ticks between server updates
	task.spawn(function()
		while true do
			task.wait(1)
			refreshBar()
			refreshTarget()
		end
	end)
end

return JobsClient
