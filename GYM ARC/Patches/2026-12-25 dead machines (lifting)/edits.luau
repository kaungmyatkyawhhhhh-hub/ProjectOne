-- The text edits (to MachineClient; the last one to MachineHud), shared by patch.luau and test.luau. { name, old, new, script }: each old text must be there exactly once.
return {
	{ "forget: let go of the listeners, put the bar back", [==[
		resetPose(character)
	end
	barRest[model], repState[model], posed[model], stackRest[model] = nil, nil, nil, nil
]==], [==[
		resetPose(character)
	end
	bars.unregister(model)
	barRest[model], repState[model], posed[model], stackRest[model] = nil, nil, nil, nil
]==] },
	{ "stone: a second fit starts from the real size", [==[
	model:GetAttributeChangedSignal("Tier"):Connect(fit)
	fit()
end
-- (owner, 27 Oct: "make the keg grow with weight too")]==], [==[
	bars.listen(model, model:GetAttributeChangedSignal("Tier"), fit)
	local home = bar.CFrame:Inverse() * stone.CFrame -- (where it sits on the bar)
	bars.reg[model].undo = function() stone.Size, stone.CFrame = baseSize, base * home model:SetAttribute("StoneR", nil) end
	fit()
end
-- (owner, 27 Oct: "make the keg grow with weight too")]==] },
	{ "keg: a second fit starts from the real size", [==[
	model:GetAttributeChangedSignal("Tier"):Connect(fit)
	fit()
end
function YARD.hand(]==], [==[
	bars.listen(model, model:GetAttributeChangedSignal("Tier"), fit)
	local home = bar.CFrame:Inverse() * keg.CFrame -- (where it sits on the bar)
	bars.reg[model].undo = function() keg.Size, keg.CFrame = baseSize, base * home model:SetAttribute("KegScale", nil) end
	fit()
end
function YARD.hand(]==] },
	{ "setup: head", [==[
local function setupMachine(model)
	local machine = Machines.ById[model:GetAttribute("MachineId")]
	local loadName = machine and machine.load or "Bar"
	-- The load part comes with the model; "Plates" is made by MachineService when the server starts, and with Workspace
	-- streaming a machine's children can arrive late. Set up once both are there, without yielding: a machine whose
	-- Plates never comes (e.g. the server failed to start) just stays idle, with no infinite-yield warning.
	local ready = false
	local watch
	local function trySetup()
		if ready then return end
		local bar, plates = model:FindFirstChild(loadName), model:FindFirstChild("Plates")
		if not bar or not plates then return end
		ready = true
		if watch then watch:Disconnect() end
		barRest[model] = bar.CFrame
]==], [==[
-- (25 Dec, publish stopper: in one Play 76 of 119 machines were dead on the player's screen) a machine used to be set up only
-- by its one-time "added" signal; when that signal was missed it stayed dead for good. Now bars.sweep looks at every machine
-- twice a second and sets up each complete one that isn't set up yet; stepping on one sets it up at once (open).
bars.reg = {} -- [model] = { bar, plates, rest, rides, conns, undo }: set up on this screen, exactly once
bars.regFail = setmetatable({}, { __mode = "k" }) -- [model] = { n, at }: its setup had an error, tried again at `at`
function bars.listen(model, signal, handler) table.insert(bars.reg[model].conns, signal:Connect(handler)) end
function bars.unregister(model)
	local reg = bars.reg[model]
	if not reg then return end
	bars.reg[model] = nil
	for _, conn in ipairs(reg.conns) do conn:Disconnect() end
	-- everything back where the first setup found it, so the next setup measures the same place
	local ok, err = pcall(function()
		if stackRest[model] then placeStack(model, 1) end
		bars.resetProps(model)
		if reg.bar.Parent == model and barRest[model] then placeBar(model, barRest[model]) end
		if reg.undo then reg.undo() end
		for part, at in pairs(reg.rides) do part.CFrame = at end
		reg.bar.CFrame = reg.rest
	end)
	for _, part in ipairs(reg.plates:GetDescendants()) do plateOffsets[part] = nil end -- (nobody listens for their end any more)
	for part in pairs(reg.rides) do plateOffsets[part] = nil end
	if not ok then warn("[MachineClient] letting go of " .. model.Name .. ": " .. tostring(err)) end
end
do
	-- The load part comes with the model; "Plates" is made by MachineService when the server starts, and with Workspace
	-- streaming a machine's children can arrive late: bars.register calls this once both are there.
	function bars.setup(model, bar, plates)
		barRest[model] = bar.CFrame
]==] },
	{ "setup: PlateLift", [==[
		model:GetAttributeChangedSignal("PlateLift"):Connect(plateLift)
		if model:GetAttribute("PlateLift") then plateLift() end
]==], [==[
		bars.listen(model, model:GetAttributeChangedSignal("PlateLift"), plateLift)
		-- the sled / carriage parts that move with the load (leg press, hack squat): measured before the bar is lifted
		local ridesNow = bars.reg[model].rides
		local function ride(part)
			if part:IsA("BasePart") and not ridesNow[part] then ridesNow[part] = part.CFrame trackPlate(model, part) end
		end
		local ridesFolder = model:FindFirstChild("Rides")
		if ridesFolder then
			for _, part in ipairs(ridesFolder:GetDescendants()) do ride(part) end
			bars.listen(model, ridesFolder.DescendantAdded, ride)
		end
		if model:GetAttribute("PlateLift") then plateLift() end
]==] },
	{ "setup: rides are done above", [==[
		-- the sled / carriage parts that move with the load (leg press, hack squat)
		local rides = model:FindFirstChild("Rides")
		if rides then
			for _, part in ipairs(rides:GetDescendants()) do trackPlate(model, part) end
		end
]==], [==[
		-- (its Rides are measured above, before the lift)
]==] },
	{ "setup: plates added", [==[
		plates.DescendantAdded:Connect(function(plate)
			trackPlate(model, plate)
]==], [==[
		bars.listen(model, plates.DescendantAdded, function(plate)
			trackPlate(model, plate)
]==] },
	{ "setup: plates removed", [==[
		plates.DescendantRemoving:Connect(function(plate)
			plateOffsets[plate] = nil
]==], [==[
		bars.listen(model, plates.DescendantRemoving, function(plate)
			plateOffsets[plate] = nil
]==] },
	{ "setup: reps", [==[
		model:GetAttributeChangedSignal("Reps"):Connect(function()
			-- our own reps start instantly on tap]==], [==[
		bars.listen(model, model:GetAttributeChangedSignal("Reps"), function()
			-- our own reps start instantly on tap]==] },
	{ "setup: tail", [==[
	end
	watch = model.ChildAdded:Connect(trySetup)
	trySetup()
end

for _, model in ipairs(CollectionService:GetTagged("Machine")) do task.spawn(setupMachine, model) end
CollectionService:GetInstanceAddedSignal("Machine"):Connect(setupMachine)
]==], [==[
	end
end

-- Sets the machine up if it is complete and isn't yet; true = it is set up. Never throws, never waits. now = true: try again
-- even right after an error (the player is stepping on it). rescue = true: not the signal but the check / the step-on asked;
-- each machine set up that way counts in the player's MachinesRescued (this screen only; 0 = no signal was missed).
function bars.register(model, now, rescue)
	local reg = bars.reg[model]
	if reg and reg.bar.Parent == model and reg.plates.Parent == model then
		for _, add in ipairs(bars.alsoAdd or {}) do add(model) end -- (the rings and the treadmill belts hang on the same signal)
		return true
	end
	if not model:IsDescendantOf(workspace) or model:GetAttribute("MachineId") == nil then return false end
	local bar, plates = loadPart(model), model:FindFirstChild("Plates")
	if not bar or not bar:IsA("BasePart") or not plates then return false end
	local fail = bars.regFail[model]
	if fail and not now and os.clock() < fail.at then return false end
	if reg then forgetMachine(model) end -- (its bar or plates streamed out and came back as new ones)
	bars.reg[model] = { bar = bar, plates = plates, rest = bar.CFrame, rides = {}, conns = {} }
	local ok, err = xpcall(bars.setup, debug.traceback, model, bar, plates)
	if ok then
		bars.regFail[model] = nil
		if rescue then player:SetAttribute("MachinesRescued", (player:GetAttribute("MachinesRescued") or 0) + 1) end
		for _, add in ipairs(bars.alsoAdd or {}) do add(model) end
		return true
	end
	forgetMachine(model)
	fail = fail or { n = 0 }
	fail.n += 1
	fail.at = os.clock() + math.min(2 ^ fail.n, 30)
	bars.regFail[model] = fail
	if fail.n == 1 then warn("[MachineClient] setting up " .. model.Name .. ": " .. tostring(err)) end
	return false
end
function bars.sweep()
	for _, model in ipairs(CollectionService:GetTagged("Machine")) do
		local ok, err = pcall(bars.register, model, nil, true)
		if not ok and not bars.sweepWarned then bars.sweepWarned = true warn("[MachineClient] check of " .. model.Name .. ": " .. tostring(err)) end
	end
end
bars.watched = setmetatable({}, { __mode = "k" })
player:SetAttribute("MachinesRescued", 0)
function bars.arrive(model)
	if not bars.watched[model] then
		bars.watched[model] = true
		model.ChildAdded:Connect(function() bars.register(model) end) -- (its bar or plates come after it)
	end
	bars.register(model)
end
for _, model in ipairs(CollectionService:GetTagged("Machine")) do bars.arrive(model) end
CollectionService:GetInstanceAddedSignal("Machine"):Connect(bars.arrive)
task.spawn(function()
	while true do
		task.wait(0.5)
		if ReplicatedStorage:GetAttribute("MachineSweepOff") ~= true then bars.sweep() end -- (the off switch: only this check stops)
	end
end)
]==] },
	{ "rings", [==[
	for _, model in ipairs(CollectionService:GetTagged("Machine")) do addStation(model) end
]==], [==[
	bars.alsoAdd = bars.alsoAdd or {}
	table.insert(bars.alsoAdd, addStation)
	for _, model in ipairs(CollectionService:GetTagged("Machine")) do addStation(model) end
]==] },
	{ "treadmills", [==[
	for _, model in ipairs(CollectionService:GetTagged("Machine")) do addTreadmill(model) end
]==], [==[
	bars.alsoAdd = bars.alsoAdd or {}
	table.insert(bars.alsoAdd, addTreadmill)
	for _, model in ipairs(CollectionService:GetTagged("Machine")) do addTreadmill(model) end
]==] },
	{ "stepping on", [==[
	local machine = Machines.ById[model:GetAttribute("MachineId")]
	if not machine then return end
	-- repEnd = now: the first automatic rep]==], [==[
	local machine = Machines.ById[model:GetAttribute("MachineId")]
	if not machine then return end
	bars.register(model, true, true) -- (25 Dec) the safety net: a machine that was missed is set up as you step on
	-- repEnd = now: the first automatic rep]==] },
	{ "HUD: place the weight's text once per frame, not inside its size event", [==[
		lbLine:GetPropertyChangedSignal("TextBounds"):Connect(function() if hud.placeReadout then hud.placeReadout() end end)
]==], [==[
		-- (25 Dec) once per frame: never inside its own size event; Roblox logged "Exponential deferred event growth" here
		lbLine:GetPropertyChangedSignal("TextBounds"):Connect(function() if hud.placeReadout then Layout.Dirty(hud.placeReadout) end end)
]==], "MachineHud" },
}
