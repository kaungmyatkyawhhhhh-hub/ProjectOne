-- patch_boss_roam_17Dec (owner via parody-bosses: "dont make boss disappear after beating, they can just walk around the gym
-- and they can be friendly to the players that beat the boss already"): bosses roam and train like regulars, never the
-- pit, 8+ studs from other bosses, and go home to their corner for the signature pose 1 turn in 3. Edit only.
local gg = game.ServerScriptService.Server.GymGoerService
local s = gg.Source
if s:find("BOSS_GAP", 1, true) then return "already patched" end
local function rep(a, b)
	local i, j = s:find(a, 1, true)
	assert(i, "not found: " .. a:sub(1, 80))
	s = s:sub(1, i - 1) .. b .. s:sub(j + 1)
end
local function cut(fromText, toText, b)
	local i = s:find(fromText, 1, true) assert(i, "nf from: " .. fromText:sub(1, 60))
	local _, j = s:find(toText, i, true) assert(j, "nf to: " .. toText:sub(1, 60))
	s = s:sub(1, i - 1) .. b .. s:sub(j + 1)
end

-- train: no machine within 8 studs of another boss (bosses never cluster); a boss never takes the pit fallback
rep([[local function train(state, near: Vector3?, radius: number?)
	local gym = state.gym
	local options = {}
	for _, model in ipairs(gymMachines(gym)) do
		if MachineService.IsFree(model) and not reserved[model] and not playerWants(model)
			and (not near or ((model:GetPivot().Position - near) * Vector3.new(1, 0, 1)).Magnitude < (radius or 30)) then
			table.insert(options, model)
		end
	end]], [[local BOSS_GAP = 8 -- (17 Dec) studs: a roaming boss keeps this far from every other boss
local function nearBoss(state, at: Vector3): boolean
	for other, st in pairs(states) do
		if other ~= state.npc and other:GetAttribute("BossRoam") then
			local r = other:FindFirstChild("HumanoidRootPart")
			if r and ((r.Position - at) * Vector3.new(1, 0, 1)).Magnitude < BOSS_GAP then return true end
		end
	end
	return false
end
local function train(state, near: Vector3?, radius: number?)
	local gym = state.gym
	local options = {}
	local isBoss = state.npc:GetAttribute("BossRoam") ~= nil
	for _, model in ipairs(gymMachines(gym)) do
		if MachineService.IsFree(model) and not reserved[model] and not playerWants(model)
			and (not near or ((model:GetPivot().Position - near) * Vector3.new(1, 0, 1)).Magnitude < (radius or 30))
			and not (isBoss and (model:GetPivot().Y < -4 or nearBoss(state, model:GetPivot().Position))) then
			table.insert(options, model)
		end
	end]])
rep([[			if #pit > 0 and not near then model = pit[rng:NextInteger(1, #pit)] end]], [[			if #pit > 0 and not near and not bossId then model = pit[rng:NextInteger(1, #pit)] end]])

-- boss turn: roam the gym like a regular; home to his corner 1 turn in 3
cut("local function bossTurn(state)", [[	return train(state, home, 30)
end]], [[local function bossTurn(state)
	local home = bossHome(state)
	local root = state.npc:FindFirstChild("HumanoidRootPart")
	if not root then return false end
	-- (17 Dec, owner: beaten bosses "can just walk around the gym") 1 turn in 3: home to his corner, his signature pose
	if home and rng:NextNumber() < 1 / 3 then
		local off = root.Position - home
		if (off * Vector3.new(1, 0, 1)).Magnitude > 6 or math.abs(off.Y) > 5 then
			if not walkTo(state, home) then return false end
		end
		NpcPath.Hold(state.npc, root.Position)
		local toHall = (home * Vector3.new(-1, 0, -1))
		if toHall.Magnitude > 0.1 then faceToward(state.npc, root.Position + toHall.Unit * 10) end
		poseNow(state)
		play(state, "Idle")
		task.wait(rng:NextNumber(3, 6))
		return true
	end
	-- otherwise a regular's turn: mostly a machine (his signature lift first, never the pit), sometimes water / rest
	local roll = rng:NextNumber()
	if roll < 0.7 then
		return train(state)
	elseif roll < 0.85 then
		return goToSpot(state, "Water")
	end
	return goToSpot(state, "Rest")
end]])

local ok, err = loadstring(s)
if not ok then return "FAILED compile, not written: " .. tostring(err) end
local old = game.ServerStorage:FindFirstChild("GymGoerService_Before17DecRoam")
if not old then local b = gg:Clone() b.Name = "GymGoerService_Before17DecRoam" b.Parent = game.ServerStorage end
gg.Source = s
return "compiles; written (" .. #s .. " chars)"
