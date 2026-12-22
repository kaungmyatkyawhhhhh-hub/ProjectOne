-- (23 Dec, worker lifting) the hooks for Shared.VFX.HeavyLift + coloured plates. Run with execute_luau in Edit.
-- WRITE = false: swaps in memory + compile check only. WRITE = true: saves the sources (Founder lock needed).
-- HeavyLift itself (HeavyLift.luau next to this file) must be in Shared.VFX first when WRITE = true.
local WRITE = false
local SES = game:GetService("ScriptEditorService")
local S, SP, SV = game.ReplicatedStorage.Shared, game.StarterPlayer.StarterPlayerScripts, game.ServerScriptService.Server
local P = {}
local function patch(scr, list) table.insert(P, { scr, list }) end

patch(S.VFX.LiftIron, {
{ [[function LiftIron.Flex(model, side: number): CFrame?
	local w = whips[model]
	if not w then return nil end]], [[-- (23 Dec, HeavyLift) a real bend: the ends hang `sag` studs under the collars and follow the curve, the shaft is drawn as a
-- row of short pieces cloned from its own mesh. shake 0..1 = how hard the loaded ends rattle. sag nil = straight again
local bends = {} -- [model] = { sag, shake, ref, hinge, pieces, hidden, conn, bar }
local GRIP = 1 -- studs from the middle: between the hands (or on the back) the bar stays straight
local function sagAxis(ref: BasePart): (Vector3, Vector3) -- down across the bar, in the bar's own space
	local d = ref.CFrame:VectorToObjectSpace(Vector3.new(0, -1, 0))
	d = Vector3.new(0, d.Y, d.Z)
	d = if d.Magnitude > 0.05 then d.Unit else Vector3.new(0, -1, 0)
	return d, Vector3.xAxis:Cross(d)
end
local function curve(b, x: number): (number, number) -- how far down, and the slope there
	local over = math.max(0, math.abs(x) - GRIP)
	local k = b.sag / (b.hinge - GRIP) ^ 2
	return k * over * over, 2 * k * over
end
local function dropBend(model)
	local b = bends[model]
	if not b then return end
	bends[model] = nil
	if b.conn then b.conn:Disconnect() end
	for _, p in ipairs(b.pieces) do p.part:Destroy() end
	for _, part in ipairs(b.hidden) do if part.Parent then part.LocalTransparencyModifier = 0 end end
end
function LiftIron.Bend(model, sag: number?, shake: number?, low: boolean?)
	if not sag then dropBend(model) return end
	local b = bends[model]
	if not b then
		local plates = model:FindFirstChild("Plates")
		local ref = model:FindFirstChild("Bar")
		if not (plates and ref and ref:IsA("BasePart")) or model:GetAttribute("Stack") then return end
		b = { ref = ref, hinge = math.huge, pieces = {}, hidden = {}, sag = 0, shake = 0 }
		for _, part in ipairs(plates:GetDescendants()) do
			if part:IsA("BasePart") then
				local x = math.abs(ref.CFrame:PointToObjectSpace(part.Position).X)
				if x > 0.8 then b.hinge = math.min(b.hinge, x) end
			end
		end
		if b.hinge == math.huge or b.hinge < GRIP + 0.5 then return end
		for _, name in ipairs(if low then { "Shaft" } else { "Shaft", "ShaftKnurl" }) do
			local shaft = plates:FindFirstChild(name)
			if shaft and shaft:IsA("BasePart") then
				local n = if low then 6 else 12
				local length = shaft.Size.X / n
				local turn = ref.CFrame:ToObjectSpace(shaft.CFrame).Rotation
				for i = 1, n do
					local part = shaft:Clone()
					part.Size = Vector3.new(length * 1.06, shaft.Size.Y, shaft.Size.Z)
					part.Parent = getFolder()
					table.insert(b.pieces, { part = part, x = (i - (n + 1) / 2) * length, turn = turn })
				end
			end
		end
		if #b.pieces > 0 then
			for _, part in ipairs(plates:GetDescendants()) do
				if part:IsA("BasePart") and string.sub(part.Name, 1, 5) == "Shaft" then
					part.LocalTransparencyModifier = 1
					table.insert(b.hidden, part)
				end
			end
		end
		b.conn = RunService.RenderStepped:Connect(function()
			if not b.ref:IsDescendantOf(workspace) then dropBend(model) return end
			local at = b.ref.CFrame
			local down, axis = sagAxis(b.ref)
			for _, p in ipairs(b.pieces) do
				local y, slope = curve(b, p.x)
				p.part.CFrame = at * (CFrame.new(Vector3.new(p.x, 0, 0) + down * y) * CFrame.fromAxisAngle(axis, math.atan(slope) * math.sign(p.x)) * p.turn)
			end
		end)
		bends[model] = b
	end
	b.sag, b.shake = sag, shake or 0
end
local function bendEnd(b, side: number): CFrame
	local down, axis = sagAxis(b.ref)
	local y, slope = curve(b, b.hinge)
	local t = clock()
	local rattle = b.shake * (0.6 * math.sin(t * 83 + side) + 0.4 * math.sin(t * 127 + 2 * side))
	local arm = Vector3.new(side * b.hinge, 0, 0)
	return CFrame.new(arm + down * y) * CFrame.fromAxisAngle(axis, side * (math.atan(slope) + math.rad(0.9) * rattle))
		* CFrame.new(-arm) * CFrame.new(side * 0.012 * rattle, 0, 0)
end
function LiftIron.Flex(model, side: number): CFrame?
	local b = bends[model]
	if b then
		local whip = LiftIron.Whip(model, side)
		return if whip then bendEnd(b, side) * whip else bendEnd(b, side)
	end
	return LiftIron.Whip(model, side)
end
function LiftIron.Whip(model, side: number): CFrame?
	local w = whips[model]
	if not w then return nil end]] },
{ [[function LiftIron.Flexing(model): boolean return whips[model] ~= nil end]], [[function LiftIron.Flexing(model): boolean return whips[model] ~= nil or bends[model] ~= nil end]] },
})

patch(S.VFX.LiftFX, {
{ [[-- the drive of a heavy rep (a faint cool aura)]], [[-- (23 Dec, HeavyLift) a record's floor: the crack stays ~2x longer than a CRITICAL's; debris = chunks of floor fly (yours only).
-- Returns the floor point under the lifter
function LiftFX.Quake(character, size: number, debris: boolean?): Vector3?
	local ground = floorAt(character)
	if not ground then return nil end
	local s = bodyScale(character) * size
	local flat = CFrame.new(ground) * CFrame.Angles(0, math.random() * math.pi * 2, 0)
	spawn("CrackDark", flat * CFrame.new(0, 0.03, 0), Vector3.new(10, 0.02, 10) * s, CRACK_DARK, 0.95, { material = Enum.Material.SmoothPlastic, speed = 0.45 })
	spawn("GroundCrack", flat * CFrame.new(0, 0.05, 0), Vector3.new(10, 0.02, 10) * s, CRACK_CORE, 0.9, { speed = 0.7 })
	for i = 1, if debris then 5 else 0 do
		local angle = (i / 5) * math.pi * 2 + math.random() * 0.8
		local dir = Vector3.new(math.cos(angle), 0, math.sin(angle))
		local out, up = (6 + math.random() * 5) * s, (12 + math.random() * 6) * s
		local spin = CFrame.Angles(math.random() * 6, math.random() * 6, math.random() * 6)
		local origin = ground + dir * 1.8 * s
		spawn("Shard" .. (i % 3 + 1), CFrame.new(origin), Vector3.new(0.8, 0.28, 0.65) * s, SHARD, 1, { material = Enum.Material.Slate,
			move = function(t)
				local y = up * t - 30 * t * t
				return CFrame.new(origin + dir * out * t + Vector3.new(0, math.max(y, 0) + 0.2 * s, 0)) * spin * CFrame.Angles(t * 9, t * 5, 0)
			end })
	end
	return ground
end

-- the drive of a heavy rep (a faint cool aura)]] },
})

patch(SP.MachineClient, {
{ [[	if state.maxOut then return FEEL.MaxOutDepth(state, now) end
	if state.family then]], [[	if state.maxOut then return FEEL.MaxOutDepth(state, now) end
	if state.heavy then return require(Shared.VFX.HeavyLift).Depth(state, now) end -- (23 Dec) a record's grind
	if state.family then]] },
{ [[local function showPersonalRecord(weightText)
	if not current then return end]], [[local function showPersonalRecord(weightText, seq: number?)
	if not current then return end]] },
{ [[	local waited = not UIBus.SpurtReady and UIBus.TopBusy("Record")
]], [[	local waited = not UIBus.SpurtReady and UIBus.TopBusy("Record")
	-- (23 Dec, the insane lift) the record's own rep becomes the big moment: Shared.VFX.HeavyLift (off unless its switch is on)
	if not UIBus.SpurtReady and not waited then
		local state = repState[model]
		local depth, phase = 0, "done"
		if state and not state.maxOut then depth, phase = repDepth(state, os.clock()) end
		if require(Shared.VFX.HeavyLift).Record({ session = current, state = state, same = state ~= nil and state.seq == seq, depth = depth, phase = phase,
			frac = frac, weight = weightText, hudGui = prBanner:FindFirstAncestorOfClass("ScreenGui"), alive = function() return repState[model] == state end }) then
			prBanner:SetAttribute("ShownAt", os.clock())
			if current.machine.pose ~= "BenchPress" then task.delay(5, function() UIBus.PersonalRecord:Fire(weightText) end) end
			return
		end
	end
]] },
{ [[	if current.repEnd and now < current.repEnd then
		current.queued = true
		return
	end
	beginRep()]], [[	if current.repEnd and now < current.repEnd then
		current.queued = true
		local running = repState[current.model]
		if running and running.heavy then current.repEnd = require(Shared.VFX.HeavyLift).Push(running, now) or current.repEnd end -- (23 Dec) a tap pushes the bar up
		return
	end
	beginRep()]] },
{ [[						if state.big or state.testBig then require(Shared.VFX.LiftFX).Critical(]], [[						if (state.big or state.testBig) and not state.heavy then require(Shared.VFX.LiftFX).Critical(]] },
{ [[task.spawn(showPersonalRecord, result.pr)]], [[task.spawn(showPersonalRecord, result.pr, seq)]] },
{ [[					repState[model].failed = model:GetAttribute("RepFailed") == true
]], [[					repState[model].failed = model:GetAttribute("RepFailed") == true
					if model:GetAttribute("RecordRep") == model:GetAttribute("Reps") then -- (23 Dec) their record: you see the grind too
						local machine, who = Machines.ById[model:GetAttribute("MachineId")], userCharacter(model)
						if machine and who then require(Shared.VFX.HeavyLift).Other(model, who, machine, repState[model], (model:GetAttribute("Tier") or 1) / math.max(1, #machine.tiers)) end
					end
]] },
})

patch(S.UI.PRAttempt, {
{ [[	local state = run.state
	if run.repState[run.model] == state then]], [[	pcall(function() -- (23 Dec) the attempt was the grind: its record rep only plays the lockout
		local heavy = require(Shared.VFX.HeavyLift)
		heavy.Struggle(run.model, nil)
		if ok then heavy.AttemptAt = os.clock() + 1.4 end
	end)
	local state = run.state
	if run.repState[run.model] == state then]] },
{ [[			UIBus.TakeMoment("PRAttempt") -- hold the gate while it runs
]], [[			UIBus.TakeMoment("PRAttempt") -- hold the gate while it runs
			require(Shared.VFX.HeavyLift).Struggle(run.model, math.clamp((now - run.startedAt - 0.5) / 0.6, 0, 1) * (0.55 + 0.45 * state.fill))
]] },
})

patch(SV.MachineService, {
{ [[	session.model:SetAttribute("Reps", (session.model:GetAttribute("Reps") or 0) + 1)
]], [[	-- (23 Dec, the insane lift) players nearby play this rep as a record (MachineClient), and the regulars walking close by stop
	-- and turn to him, at most once in 45 s per player
	session.model:SetAttribute("RecordRep", if pr then (session.model:GetAttribute("Reps") or 0) + 1 else nil)
	if pr then
		if game:GetService("ReplicatedStorage"):GetAttribute("HeavyLift") == true and now - (session.crowdAt or -math.huge) > 45 then
			session.crowdAt = now
			task.spawn(function()
				local Goers = require(script.Parent.GymGoerService)
				local folder, at = workspace:FindFirstChild("NPCs"), session.model:GetPivot().Position
				local held = 0
				for _, npc in ipairs(folder and folder:GetChildren() or {}) do
					if held < 6 and npc:IsA("Model") and npc:HasTag("GymNpc") and (npc:GetPivot().Position - at).Magnitude < 40 then
						held += 1
						pcall(Goers.Hold, npc, 5, at)
					end
				end
			end)
		end
	end
	session.model:SetAttribute("Reps", (session.model:GetAttribute("Reps") or 0) + 1)
]] },
})

patch(S.PlateLook, {
{ [[PlateLook.StandardColor = "#2B2E35"]], [[PlateLook.StandardColor = "#2B2E35"
-- (23 Dec, build sheet "beat Power Lifters": coloured plates by weight, satin) one colour per weight, a matte-satin finish. OFF
-- unless ReplicatedStorage attribute ColourPlates = true (Studio: workspace TestColourPlates = true); off = the dark plates.
-- 300 LB and up keep their own opaque steel maps.
PlateLook.ByWeight = { [100] = "#A3161F", [45] = "#1C4C9E", [35] = "#C2571A", [25] = "#D0A416", [10] = "#24793F", [5] = "#C9CDD3" }
PlateLook.ByWeightForged = { "#8A3F1C", "#AEB5BF", "#A87A12", "#17307A", "#6E1030", "#117FA8", "#5526B0", "#4C6420" }
PlateLook.SatinReflect = 0.1
function PlateLook.Coloured(): boolean
	if ReplicatedStorage:GetAttribute("ColourPlates") == true then return true end
	return game:GetService("RunService"):IsStudio() and workspace:GetAttribute("TestColourPlates") == true
end]] },
{ [[			shine = 0.06
		end
]], [[			shine = 0.06
		end
		local coloured = PlateLook.Coloured()
		if coloured then
			color = if tierIndex > 0 then PlateLook.ByWeightForged[tierIndex] or color else PlateLook.ByWeight[plate.lb or PlateTiers.NearestSize(value)] or color
			shine = PlateLook.SatinReflect
		end
]] },
{ [[reflect = if tierIndex > 0 then shine else PlateLook.GlossReflect,]], [[reflect = if tierIndex > 0 or coloured then shine else PlateLook.GlossReflect,]] },
})

local out, sources = {}, {}
for _, e in ipairs(P) do
	local scr, src = e[1], e[1].Source
	for i, sw in ipairs(e[2]) do
		local a, b = src:find(sw[1], 1, true)
		if not a then error(scr.Name .. " swap " .. i .. ": not found") end
		if src:find(sw[1], b + 1, true) then error(scr.Name .. " swap " .. i .. ": not unique") end
		src = src:sub(1, a - 1) .. sw[2] .. src:sub(b + 1)
	end
	local fn, err = loadstring(src)
	table.insert(out, scr.Name .. (if fn then " compiles" else " FAILS " .. tostring(err)))
	if not fn then return table.concat(out, "\n") end
	sources[scr] = src
end
if WRITE then
	if not S.VFX:FindFirstChild("HeavyLift") then error("put HeavyLift in Shared.VFX first") end
	for scr, src in pairs(sources) do SES:UpdateSourceAsync(scr, function() return src end) end
	table.insert(out, "WRITTEN")
end
return table.concat(out, "\n")
