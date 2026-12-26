--======== step 1 (each runs on its own in the Edit command bar, in this order)
local watch=[==[
-- "npcs always run into some stuff, walk in place, gets stuck" (owner, 26 Dec): every NPC with legs, 5 looks a second, against what his
-- legs and his route really do. `places` = where the player stands, one after the other. Returns { per NPC }, { totals }
function Check.Watch(player: Player, seconds: number, places: { Vector3 }, block: boolean?)
	local NpcPath = require(game:GetService("ServerScriptService").Server.NpcPath)
	local AnimIds = require(ReplicatedStorage.Shared.AnimIds)
	local FLAT = Vector3.new(1, 0, 1)
	local folder = workspace.NPCs
	local all, going = {}, {} -- [npc] = the walk he is on
	local total = { march = 0, stuck = 0, inside = 0, pushes = 0, walks = 0, failed = 0, straight = 0, plans = 0, looks = 0, slowest = 0 }
	local walk, plan = NpcPath.Walk, NpcPath.Plan
	local planning = {}
	NpcPath.Plan = function(npc, from, target)
		planning[npc] = os.clock()
		total.plans += 1
		local a, b2 = plan(npc, from, target)
		total.slowest = math.max(total.slowest, os.clock() - planning[npc])
		planning[npc] = nil
		if a and not b2 then total.straight += 1 if all[npc] then all[npc].straight += 1 end end
		return a, b2
	end
	NpcPath.Walk = function(npc, humanoid, target, opts)
		local before = going[npc]
		local mine = { target = target, at = os.clock(), from = npc:GetPivot().Position }
		going[npc] = mine
		local ok, arrived = pcall(walk, npc, humanoid, target, opts)
		going[npc] = before
		local e = all[npc]
		total.walks += 1
		if e then
			e.walks += 1
			if not (ok and arrived) then
				e.failed += 1
				total.failed += 1
				local now = npc:GetPivot().Position
				e.routes[string.format("(%.0f,%.0f,%.0f)>(%.0f,%.0f,%.0f) ended %.0f away%s", mine.from.X, mine.from.Y, mine.from.Z, target.X, target.Y, target.Z, ((now - target) * FLAT).Magnitude, if ok then "" else " ERROR " .. tostring(arrived))] = true
			end
		end
		if not ok then error(arrived, 0) end
		return arrived
	end
	for _, npc in ipairs(folder:GetChildren()) do
		local hum = npc:FindFirstChildOfClass("Humanoid")
		if npc:IsA("Model") and hum and npc:FindFirstChild("HumanoidRootPart") then
			all[npc] = { name = npc.Name, hum = hum, root = npc.HumanoidRootPart, walkId = string.match(tostring(AnimIds.For(npc).Walk or AnimIds.Walk), "%d+"), past = {}, march = 0, marchNow = 0,
				longest = 0, stuck = 0, inside = 0, pushes = 0, walks = 0, failed = 0, straight = 0, far = 0, why = {}, hits = {}, routes = {}, spots = {} }
		end
	end
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local function bump(t, key) t[key] = (t[key] or 0) + 1 end
	local STEP = 0.2
	local t0, last = os.clock(), os.clock()
	local place, inWay = 0, nil
	while os.clock() - t0 < seconds do
		task.wait(STEP)
		local now = os.clock()
		local dt = now - last
		last = now
		total.looks += 1
		local want = math.min(#places, 1 + math.floor((now - t0) / (seconds / #places)))
		if want ~= place then
			place = want
			if player.Character then player.Character:PivotTo(CFrame.new(places[place])) end
		end
		-- (somebody stands in their way: every 12 s the player goes 7 studs in front of one who walks, for 4 s)
		if block and player.Character then
			local phase = (now - t0) % 12
			if phase < 4 and not inWay then
				local best = nil
				for npc, e in pairs(all) do if going[npc] and (e.root.AssemblyLinearVelocity * FLAT).Magnitude > 5 and not NpcPath.OnStairs(e.root.Position) then best = e end end
				if best then
					inWay = best
					player.Character:PivotTo(CFrame.new(best.root.Position + (best.root.AssemblyLinearVelocity * FLAT).Unit * 7 + Vector3.new(0, 1, 0)))
				end
			elseif phase >= 4 and inWay then
				inWay = nil
				player.Character:PivotTo(CFrame.new(places[place]))
			end
		end
		local bodies = { folder }
		for _, p in ipairs(Players:GetPlayers()) do if p.Character then table.insert(bodies, p.Character) end end
		params.FilterDescendantsInstances = bodies
		for npc, e in pairs(all) do
			local pos = e.root.Position
			table.insert(e.past, 1, { pos = pos, at = now })
			while #e.past > 40 do table.remove(e.past) end
			if e.past[2] then e.far += math.min(((pos - e.past[2].pos) * FLAT).Magnitude, 5) end
			local legs = false
			for _, track in ipairs(e.hum.Animator:GetPlayingAnimationTracks()) do
				if track.IsPlaying and track.Speed > 0.05 and track.WeightTarget > 0.3 and string.match(track.Animation.AnimationId, "%d+") == e.walkId then legs = true end
			end
			local function moved(sec: number): number? -- the farthest he was from here in the last sec
				local far, old = 0, false
				for _, p in ipairs(e.past) do
					far = math.max(far, ((p.pos - pos) * FLAT).Magnitude)
					if now - p.at >= sec then old = true break end
				end
				return if old then far else nil
			end
			e.legsFor = if legs then (e.legsFor or 0) + dt else 0
			local trip = going[npc]
			local slow = moved(2)
			if legs and e.legsFor >= 2 and slow and slow < 1 then
				if e.marchNow == 0 then e.marchNow = 2 e.march += 2 total.march += 2 end
				e.marchNow += dt
				e.march += dt
				total.march += dt
				e.longest = math.max(e.longest, e.marchNow)
				local why = "against something"
				if planning[npc] then why = "still thinking about the way"
				elseif trip then
					local who = NpcPath.Blocker(npc, e.root, (trip.target - pos) * FLAT)
					if who then why = "waits for " .. who.Name elseif e.root.Anchored then why = "frozen" end
				else why = "has nowhere to go" end
				bump(e.why, why)
				bump(e.spots, string.format("(%.0f,%.0f)", pos.X, pos.Z))
			else
				e.marchNow = 0
			end
			local five = moved(5)
			if trip and now - trip.at > 5 and five and five < 1.5 then e.stuck += dt total.stuck += dt end
			if trip and not e.root.Anchored and (e.root.AssemblyLinearVelocity * FLAT).Magnitude > 0.5 then
				-- the trunk, chest high: what is he in?
				for _, part in ipairs(workspace:GetPartBoundsInBox(e.root.CFrame * CFrame.new(0, 0.3, 0), Vector3.new(2.6, 2.6, 1.6), params)) do
					if part.Transparency < 0.9 and part.Size.Magnitude > 0.8 and not part:IsA("Terrain") then
						e.inside += dt
						total.inside += dt
						bump(e.hits, string.gsub(part:GetFullName(), "^Workspace%.", "") .. (if part.CanCollide then "" else " (no collision)"))
						break
					end
				end
				for _, p in ipairs(Players:GetPlayers()) do
					local r = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
					if r and ((r.Position - pos) * FLAT).Magnitude < 2 and math.abs(r.Position.Y - pos.Y) < 4 then e.pushes += dt total.pushes += dt end
				end
			end
		end
	end
	NpcPath.Walk, NpcPath.Plan = walk, plan
	total.seconds = os.clock() - t0
	return all, total
end
function Check.WatchText(all, total): string
	local function top(t, n: number): string
		local list = {}
		for k, v in pairs(t) do table.insert(list, { k, if v == true then 1 else v }) end
		table.sort(list, function(a, b) return a[2] > b[2] end)
		local out = {}
		for i = 1, math.min(n, #list) do table.insert(out, list[i][1] .. (if list[i][2] > 1 then " x" .. list[i][2] else "")) end
		return table.concat(out, "; ")
	end
	local out = { string.format("%.0f s | on the spot with walking legs %.0f s | no progress %.0f s | inside things %.0f s | in a player %.1f s | walks %d, not arrived %d | plans %d, straight lines %d, slowest %.1f s", total.seconds, total.march,
		total.stuck, total.inside, total.pushes, total.walks, total.failed, total.plans, total.straight, total.slowest) }
	for _, e in pairs(all) do
		if e.walks > 0 or e.march > 0 then
			table.insert(out, string.format("%s: walked %.0f studs, %d walks (%d not arrived, %d straight) | on the spot %.0f s, longest %.0f: %s @ %s | no progress %.0f s | inside %.0f s: %s | routes: %s", e.name, e.far, e.walks, e.failed,
				e.straight, e.march, e.longest, top(e.why, 3), top(e.spots, 3), e.stuck, e.inside, top(e.hits, 3), top(e.routes, 3)))
		end
	end
	return table.concat(out, "\n")
end

]==]
local block=[==[
	-- "npcs always run into some stuff, walk in place, gets stuck": nobody's legs may walk while he stands, nobody may get stuck
	table.insert(B, { "roam", 150, false, function(b)
		ready(1)
		local places = { standOn(-20, -30).Position, standOn(60, -50).Position, standOn(-110, -30).Position }
		local all, total = Check.Watch(player, 100, places, true)
		b.want(total.walks >= 8, "only " .. total.walks .. " walks in 100 s: nobody walks")
		for _, e in pairs(all) do
			b.want(e.march < 0.5, string.format("%s: legs walk on the spot for %.0f s", e.name, e.march))
			b.want(e.stuck < 0.5, string.format("%s: on his way without getting anywhere for %.0f s", e.name, e.stuck))
		end
		b.note(string.format("%d walks in 100 s, %d not arrived, inside things %.0f s", total.walks, total.failed, total.inside))
	end })
]==]
local SES=game:GetService("ScriptEditorService") local S=game.ReplicatedStorage.Tools.GymArcCheck local src=S.Source
local function before(a,t) local x,y=string.find(src,a,1,true) assert(x and not string.find(src,a,y+1,true),a) src=string.sub(src,1,x-1)..t..string.sub(src,x) end
before("function Check.ServerMain(holder)\n",string.sub(watch,1)) before("\ttable.insert(B, { \"place\", 30, true, function(b)\n",block)
assert(loadstring(src)) SES:UpdateSourceAsync(S,function() return src end) if S.Source~=src then S.Source=src end return #S.Source

--======== step 2 (each runs on its own in the Edit command bar, in this order)
--PATCH part5
local SES=game:GetService("ScriptEditorService")
local function put(S,src) local f,e=loadstring(src) assert(f,e) SES:UpdateSourceAsync(S,function() return src end) if S.Source~=src then S.Source=src end end
local function span(src,a,b,t) -- replaces from a up to (not including) b
	local x=string.find(src,a,1,true) assert(x,"no "..a) local y=string.find(src,b,x+1,true) assert(y,"no "..b) return string.sub(src,1,x-1)..t..string.sub(src,y) end
local function once(src,a,t) local x,y=string.find(src,a,1,true) assert(x,"no "..a) assert(not string.find(src,a,y+1,true),"twice "..a) return string.sub(src,1,x-1)..t..string.sub(src,y+1) end
local P=game.ServerScriptService.Server.NpcPath local src=P.Source
src=span(src,"-- A path to target; a target inside equipment","------------------------------------------------------------------------\n-- Give way",[==[
-- (26 Dec) may he walk straight from a to b? A box as big as his trunk, from shin to head, meets nothing solid
function NpcPath.Clear(a: Vector3, b: Vector3): boolean
	local way = (b - a) * FLAT
	if way.Magnitude < 0.1 then return true end
	local list = { Workspace:FindFirstChild("NPCs") }
	for _, player in ipairs(Players:GetPlayers()) do if player.Character then table.insert(list, player.Character) end end
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = list
	params.RespectCanCollide = true
	local from = a - Vector3.new(0, 0.5, 0)
	return Workspace:Blockcast(CFrame.lookAt(from, from + way), Vector3.new(2.6, 4, 0.6), way, params) == nil
end

-- is p inside a machine's box?
local function inEquipment(p: Vector3): boolean
	local folder = Workspace:FindFirstChild("NpcAvoid")
	for _, box in ipairs(folder and folder:GetChildren() or {}) do
		local q, half = box.CFrame:PointToObjectSpace(p), box.Size / 2
		if math.abs(q.X) < half.X and math.abs(q.Z) < half.Z and math.abs(q.Y) < half.Y + 3 then return true end
	end
	return false
end

-- A path to target; a target inside equipment / a tight spot is reached from the nearest open point beside it (then a
-- short straight step, only when nothing solid is in it: 26 Dec, he used to press himself against the machine's posts).
-- Returns points, path (nil, nil = no way).
function NpcPath.Plan(npc, from: Vector3, target: Vector3)
	local path = nil
	if not inEquipment(target) then path = compute(npc, from, target) end -- (26 Dec: inside a box it can only fail)
	if not path then
		for _, r in ipairs({ 2.5, 4.5 }) do
			for k = 0, 7 do
				local a = k * math.pi / 4
				local p = target + Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)
				if not inEquipment(p) then path = compute(npc, from, p) end
				if path then break end
			end
			if path then break end
		end
	end
	if path then
		local points = {}
		for _, w in ipairs(path:GetWaypoints()) do
			local last = points[#points]
			if not last or (w.Position - last).Magnitude > 1 then table.insert(points, w.Position) end
		end
		local last = points[#points] + Vector3.new(0, from.Y - points[1].Y, 0) -- (at his own height)
		if ((last - target) * FLAT).Magnitude > 0.8 and NpcPath.Clear(last, target) then table.insert(points, target) end -- (the short last step)
		return points, path
	end
	if math.abs(from.Y - target.Y) < 3 and ((from - target) * FLAT).Magnitude < 14 and NpcPath.Clear(from, target) then return { target }, nil end
	return nil, nil
end

]==])
src=span(src,"------------------------------------------------------------------------\n-- Walking\n","return NpcPath\n",[==[
-- (26 Dec) the way round somebody who is in front: beside him, then past him, and the first point of the old way that can be
-- reached from there. No new path is computed. nil = no room on either side
local function wayRound(root: BasePart, other: BasePart, gap: number, points, index: number, me)
	local dir = (other.Position - root.Position) * FLAT
	if dir.Magnitude < 0.3 then dir = (points[index] - root.Position) * FLAT end
	if dir.Magnitude < 0.05 then return nil end
	dir = dir.Unit
	local at = Vector3.new(other.Position.X, root.Position.Y, other.Position.Z)
	local function free(p)
		local floor = NpcPath.Floor(p)
		if not floor or math.abs(floor.Y - root.Position.Y) > 1.5 or NpcPath.OnStairs(p) then return false end
		for npc in pairs(agents) do
			local r = npc ~= me and rootOf(npc)
			if r and r ~= other and ((r.Position - p) * FLAT).Magnitude < 3 and math.abs(r.Position.Y - p.Y) < 5 then return false end
		end
		return true
	end
	for _, side in ipairs({ 1, -1 }) do -- (his right first: two who meet head-on pass each other)
		local beside = at + dir:Cross(Vector3.yAxis) * gap * side
		local past = beside + dir * gap
		if free(beside) and NpcPath.Clear(root.Position, beside) then
			local out = { beside }
			local from = beside
			if free(past) and NpcPath.Clear(beside, past) then table.insert(out, past) from = past end
			for j = index, math.min(#points, index + 5) do
				local q = Vector3.new(points[j].X, root.Position.Y, points[j].Z)
				if ((q - at) * FLAT):Dot(dir) > 0 and ((q - at) * FLAT).Magnitude > gap * 0.6 and NpcPath.Clear(from, q) then
					for k = j, #points do table.insert(out, points[k]) end
					return out, false
				end
			end
			return out, true -- (true = from the last of these he has to plan again)
		end
	end
	return nil
end

-- (26 Dec) can no player see this place? Far away, or something solid between it and every player's eyes (head and camera height)
function NpcPath.Unseen(p: Vector3): boolean
	local list = { Workspace:FindFirstChild("NPCs") }
	for _, player in ipairs(Players:GetPlayers()) do if player.Character then table.insert(list, player.Character) end end
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = list
	for _, player in ipairs(Players:GetPlayers()) do
		local r = rootOf(player.Character)
		if r and (r.Position - p).Magnitude < 200 then
			for _, up in ipairs({ 1.5, 7 }) do
				local eye = r.Position + Vector3.new(0, up, 0)
				local hit = Workspace:Raycast(eye, p - eye, params)
				if not hit or hit.Instance.Transparency > 0.2 then return false end
			end
		end
	end
	return true
end

------------------------------------------------------------------------
-- Walking (26 Dec, owner: "they always run into some stuff, walk in place, gets stuck")
------------------------------------------------------------------------
-- opts.onPause(): true while the caller wants him standing (a player talking to him)
-- opts.onLegs(on): his legs. On only while he really moves, off within 0.3 s when he stands: nobody walks on the spot.
-- Returns true when he arrived; false, true when a newer walk of the same NPC took over (then the caller leaves him alone).
-- No headway for STILL seconds = a new way; a second time = false (the caller picks another goal).
local ARRIVE = 1.4        -- studs: Roblox itself stops a walker 1 stud before his point (it was 0.9: he never "arrived")
local STILL = 2.5
local walkNo = {}         -- [npc] = the number of his newest walk
function NpcPath.Walk(npc, humanoid: Humanoid, target: Vector3, opts)
	opts = opts or {}
	local root = npc:FindFirstChild("HumanoidRootPart")
	if not root then return false end
	local mine = (walkNo[npc] or 0) + 1
	walkNo[npc] = mine
	holds[npc] = target
	local legs, slowSince = false, nil
	local function feet(stop: boolean?)
		local moving = not stop and not root.Anchored and (root.AssemblyLinearVelocity * FLAT).Magnitude > 2
		if moving then
			slowSince = nil
			if not legs then legs = true if opts.onLegs then opts.onLegs(true) end end
		elseif legs then
			slowSince = slowSince or os.clock()
			if stop or os.clock() - slowSince > 0.15 then legs = false if opts.onLegs then opts.onLegs(false) end end
		end
	end
	local points, path = NpcPath.Plan(npc, root.Position, target)
	if walkNo[npc] ~= mine then return false, true end
	if not points then holds[npc] = nil return false end
	local index = 1
	local blocked = false
	local conn = path and path.Blocked:Connect(function(i) if i >= index then blocked = true end end)
	local planAtEnd = false
	local mark, markAt, strikes = root.Position, os.clock(), 0
	local function replan()
		if conn then conn:Disconnect() conn = nil end
		blocked, planAtEnd = false, false
		local again, newPath = NpcPath.Plan(npc, root.Position, target)
		if not again then return false end
		points, index = again, 1
		conn = newPath and newPath.Blocked:Connect(function(i) if i >= index then blocked = true end end)
		markAt = os.clock()
		return true
	end
	-- (no walk lasts for ever: three times what the way needs, and 15 s)
	local long, from = 0, root.Position
	for _, p in ipairs(points) do long += ((p - from) * FLAT).Magnitude from = p end
	local giveUpAt = os.clock() + 15 + 3 * long / math.max(humanoid.WalkSpeed, 4)
	local round, waitedSince, going = nil, nil, nil -- (whom he is walking round; since when he waits; the point he was sent to)
	while npc.Parent and walkNo[npc] == mine do
		if index > #points then
			if not planAtEnd or not replan() then break end
		end
		local point = points[index]
		if going ~= point then going = point humanoid:MoveTo(point) end
		task.wait(0.1)
		if walkNo[npc] ~= mine or not npc.Parent then break end
		if opts.onPause and opts.onPause() then
			humanoid:MoveTo(root.Position)
			feet(true)
			local t0 = os.clock()
			while opts.onPause() and npc.Parent and walkNo[npc] == mine do task.wait(0.2) end
			going, markAt = nil, os.clock()
			giveUpAt += os.clock() - t0
			continue
		end
		feet()
		local now = os.clock()
		if ((root.Position - mark) * FLAT).Magnitude > 1 then
			if ((root.Position - mark) * FLAT).Magnitude > 8 then strikes = 0 mark = root.Position end
			if strikes == 0 then mark = root.Position end
			markAt = now
			if strikes > 0 then strikes = 1 end
		end
		local isLast = index == #points
		local off = (point - root.Position) * FLAT
		if off.Magnitude < (if isLast then ARRIVE else LOOKAHEAD) then index += 1 continue end
		if now > giveUpAt then break end
		if blocked and not replan() then break end
		if blocked then continue end
		-- somebody in front
		local who = NpcPath.Blocker(npc, root, off)
		local whoRoot = who and rootOf(if who:IsA("Player") then who.Character else who)
		local bump = whoRoot ~= nil and ((whoRoot.Position - root.Position) * FLAT).Magnitude < 2
		if whoRoot and (bump or (who ~= round and not NpcPath.OnStairs(root.Position))) then
			-- he stands where this one wants to go: close enough is there, else another goal
			local still = (whoRoot.AssemblyLinearVelocity * FLAT).Magnitude < 1
			if still and ((whoRoot.Position - target) * FLAT).Magnitude < 3 and ((root.Position - target) * FLAT).Magnitude < 7 then break end
			if not waitedSince then
				waitedSince = now
				humanoid:MoveTo(root.Position)
				going = point
			end
			if now - waitedSince > (if still then 0.3 else 1) then
				waitedSince = nil
				going = nil
				local out, again = nil, false
				if not NpcPath.OnStairs(root.Position) then out, again = wayRound(root, whoRoot, if who:IsA("Player") then 4 else 5, points, index, npc) end
				if out then
					points, index, planAtEnd, round = out, 1, again, who
					if conn then conn:Disconnect() conn = nil end
				else
					waitedSince = now -- (no room: stand and look again)
					humanoid:MoveTo(root.Position)
					going = point
				end
			end
		elseif waitedSince then
			waitedSince, going = nil, nil -- (the way is free again)
		end
		-- the safety net: no headway
		if now - markAt > STILL then
			strikes += 1
			markAt = now
			round, going = nil, nil
			if strikes >= 2 or not replan() then break end
		end
	end
	if conn then conn:Disconnect() end
	if walkNo[npc] ~= mine then return false, true end
	humanoid:MoveTo(root.Position)
	feet(true)
	local arrived = ((root.Position - target) * FLAT).Magnitude < 4 and math.abs(root.Position.Y - target.Y) < 5
	if not arrived then holds[npc] = nil end
	return arrived
end

]==])
src=once(src,"local BLOCK_PLAYER = 3.5     -- ...or for a player","local BLOCK_PLAYER = 4.5     -- ...or for a player (26 Dec: was 3.5, he goes round and never pushes)")
src=once(src,"not Workspace:Spherecast(root.Position, 1.5, p - root.Position, params)","NpcPath.Clear(root.Position, p)")
src=once(src,[==[
	local list = { Workspace:FindFirstChild("NPCs") }
	for _, player in ipairs(Players:GetPlayers()) do if player.Character then table.insert(list, player.Character) end end
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = list
	params.RespectCanCollide = true
	for _, reach in]==],"\tfor _, reach in")
src=span(src,"--   * Walking: the NPC moves on","--   * Spots: an NPC holds",[==[
--   * Walking: the NPC moves on to the next waypoint 2 studs before reaching it (no stop-and-turn at every point, no
--     spinning). (26 Dec) His legs move only while he moves; no headway for 2.5 s = a new way, a second time = another goal.
--   * Give way: another NPC or a player in front = stop, wait a moment, then walk round him on a side that is free (his
--     right first, so head-on pairs pass). On a stair flight it never stops (only for a real bump).
]==])
src=once(src,"function NpcPath.Aside(npc): Vector3?","function NpcPath.Aside(npc): Vector3?") 
-- Clear is used by Aside above its definition: it is a table function, fine at run time
put(P,src)

local G=game.ServerScriptService.Server.GymGoerService local g=G.Source
g=span(g,"local function walkLeg(state, target)","-- (1 Nov) between floors: the stair route.",[==[
local function walkLeg(state, target)
	local npc, humanoid = state.npc, state.humanoid
	if not npc:FindFirstChild("HumanoidRootPart") then return false end
	setWalking(npc, true)
	state.walking = true
	local holding = false
	-- (26 Dec, owner: "walk in place") his legs follow what he really does: NpcPath says when he moves and when he stands
	local opts = { onLegs = function(on) play(state, if on then "Walk" else "Idle") end, onPause = function()
		-- someone is talking to him (Hold): stand, face them, then walk on
		-- (19 Dec, Doctor NPC.Roam FAIL: the admin switch was only read between turns, so a long walk went on) the
		-- admin "NPC roaming" switch also freezes a walk mid-step, like a player talking to him
		local held = os.clock() < (state.holdUntil or 0)
		local on = held or ReplicatedStorage:GetAttribute("NpcRoamingOff") == true
		if on and not holding then
			holding = true
			play(state, "Idle")
			if held and state.holdFace then faceToward(npc, state.holdFace) end
		elseif not on then
			holding = false
		end
		return on
	end }
	local ok, arrived, replaced = pcall(NpcPath.Walk, npc, humanoid, target, opts)
	if ok and not arrived and not replaced then
		-- (never left standing on a stair flight: finish the flight)
		local root = npc:FindFirstChild("HumanoidRootPart")
		local exit = root and NpcPath.StairExit(root.Position)
		if exit then local _, _, other = pcall(NpcPath.Walk, npc, humanoid, exit, opts) replaced = other == true end
	end
	if ok and replaced then return false end -- (a newer walk has him now)
	state.walking = false
	play(state, "Idle")
	setWalking(npc, false)
	if not ok then error(arrived, 0) end
	return arrived
end

]==])
g=once(g,[==[
local function walkTo(state, target)
	local root = state.npc:FindFirstChild("HumanoidRootPart")]==],[==[
local function walkThere(state, target)
	local root = state.npc:FindFirstChild("HumanoidRootPart")]==])
g=once(g,[==[
	return walkLeg(state, target)
end

faceToward = ]==],[==[
	return walkLeg(state, target)
end
local function walkTo(state, target)
	local arrived = walkThere(state, target)
	state.fails = if arrived then 0 else (state.fails or 0) + 1
	return arrived
end

-- (26 Dec) the last resort: three walks in a row got him nowhere, so while no player can see him or the new place he is put
-- somewhere free (where he started, or a water / rest / chat spot)
local function moveUnseen(state)
	local npc, root = state.npc, state.npc:FindFirstChild("HumanoidRootPart")
	if not root or not NpcPath.Unseen(root.Position) then return end
	local list = { state.spawnAt }
	for _, kind in ipairs({ "Rest", "Water", "Chat" }) do for _, sp in ipairs(spots(kind, state.gym)) do table.insert(list, sp.Position) end end
	for _, p in ipairs(list) do
		local floor = NpcPath.Floor(p, npc)
		if floor and (p - root.Position).Magnitude > 6 and not NpcPath.Taken(p, npc) and NpcPath.Unseen(p) then
			local y = floor.Y - 3 + state.humanoid.HipHeight + root.Size.Y / 2
			npc:PivotTo(npc:GetPivot() + Vector3.new(p.X, y, p.Z) - root.Position)
			state.fails = 0
			return
		end
	end
end

faceToward = ]==])
g=once(g,[==[
		walkTo(partner, b)
		faceToward(partner.npc, a)
		play(partner, "Idle")
	end)]==],[==[
		if walkTo(partner, b) then
			faceToward(partner.npc, a)
			play(partner, "Idle")
		end
	end)]==])
g=once(g,[==[
	walkTo(state, a)
	faceToward(state.npc, b)
	play(state, "Idle")
	task.wait(rng:NextNumber(8, 12))]==],[==[
	if walkTo(state, a) then -- (26 Dec: he used to stand there talking to nobody after a walk that failed)
		faceToward(state.npc, b)
		play(state, "Idle")
		task.wait(rng:NextNumber(8, 12))
	end]==])
g=once(g,[==[
		-- (26 Dec) he stands in somebody: step aside first
]==],[==[
		-- (26 Dec) still on his way to a chat: his next turn waits (two walks at once froze him with walking legs)
		if state.walking then task.wait(0.5) continue end
		if (state.fails or 0) >= 3 then moveUnseen(state) end
		-- (26 Dec) he stands in somebody: step aside first
]==])
put(G,g)
local C=game.ReplicatedStorage.Tools.GymArcCheck local c=C.Source
c=once(c,"local ok, arrived = pcall(walk, npc, humanoid, target, opts)","local ok, arrived, replaced = pcall(walk, npc, humanoid, target, opts)")
c=once(c,"\t\treturn arrived\n\tend\n\tfor _, npc in ipairs(folder:GetChildren()) do","\t\treturn arrived, replaced\n\tend\n\tfor _, npc in ipairs(folder:GetChildren()) do")
put(C,c)
return #src.." "..#g.." "..#c

--======== step 3 (each runs on its own in the Edit command bar, in this order)
--PATCH part5b
local SES=game:GetService("ScriptEditorService")
local P=game.ServerScriptService.Server.NpcPath local src=P.Source
local function once(a,t) local x,y=string.find(src,a,1,true) assert(x,"no "..a) assert(not string.find(src,a,y+1,true),"twice") src=string.sub(src,1,x-1)..t..string.sub(src,y+1) end
once([==[
		if ((root.Position - mark) * FLAT).Magnitude > 1 then
			if ((root.Position - mark) * FLAT).Magnitude > 8 then strikes = 0 mark = root.Position end
			if strikes == 0 then mark = root.Position end
			markAt = now
			if strikes > 0 then strikes = 1 end
		end
]==],[==[
		if ((root.Position - mark) * FLAT).Magnitude > 1 then mark, markAt = root.Position, now end
		if strikes > 0 and ((root.Position - struck) * FLAT).Magnitude > 8 then strikes = 0 end -- (well past the place he was stuck at)
]==])
once("local mark, markAt, strikes = root.Position, os.clock(), 0","local mark, markAt, strikes, struck = root.Position, os.clock(), 0, root.Position")
once("\t\t\tstrikes += 1\n\t\t\tmarkAt = now\n","\t\t\tstrikes += 1\n\t\t\tmarkAt, struck = now, root.Position\n")
once("local arrived = ((root.Position - target) * FLAT).Magnitude < 4 and","local arrived = ((root.Position - target) * FLAT).Magnitude < 5.2 and")
assert(loadstring(src)) SES:UpdateSourceAsync(P,function() return src end) if P.Source~=src then P.Source=src end return #src

--======== step 4 (each runs on its own in the Edit command bar, in this order)
--PATCH part5c
local SES=game:GetService("ScriptEditorService") local src
local function once(a,t) local x,y=string.find(src,a,1,true) assert(x,"no "..a) assert(not string.find(src,a,y+1,true),"twice "..a) src=string.sub(src,1,x-1)..t..string.sub(src,y+1) end
local function put(S) local f,e=loadstring(src) assert(f,e) SES:UpdateSourceAsync(S,function() return src end) if S.Source~=src then S.Source=src end return #src end
local P=game.ServerScriptService.Server.NpcPath src=P.Source
once("and ((root.Position - target) * FLAT).Magnitude < 7 then break end","and ((root.Position - target) * FLAT).Magnitude < 7 then why = who.Name .. \" stands there\" break end")
once("if now > giveUpAt then break end","if now > giveUpAt then why = \"took too long\" break end")
once("if blocked and not replan() then break end\n\t\tif blocked then continue end","if blocked then\n\t\t\tif replan() then continue end\n\t\t\twhy = \"the way closed\"\n\t\t\tbreak\n\t\tend")
once("if strikes >= 2 or not replan() then break end","if strikes >= 2 or not replan() then why = string.format(\"no headway at (%.0f,%.0f)\", root.Position.X, root.Position.Z) break end")
once("local planAtEnd = false\n\tlocal mark","local planAtEnd, why = false, \"end of the way\" -- (why: for GymArcCheck)\n\tlocal mark")
once("if not points then holds[npc] = nil return false end","if not points then holds[npc] = nil return false, false, \"no way there\" end")
once("\treturn arrived\nend","\treturn arrived, false, why\nend")
local a=put(P)
local C=game.ReplicatedStorage.Tools.GymArcCheck src=C.Source
once("local ok, arrived, replaced = pcall(walk, npc, humanoid, target, opts)","local ok, arrived, replaced, why = pcall(walk, npc, humanoid, target, opts)")
once("if ok then \"\" else \" ERROR \" .. tostring(arrived)","if ok then \", \" .. tostring(why) else \" ERROR \" .. tostring(arrived)")
once("\t\t\tlocal five = moved(5)\n",[==[
			-- (the other way round: he glides along with standing legs)
			if trip and not legs and not e.root.Anchored and (e.root.AssemblyLinearVelocity * FLAT).Magnitude > 3 then
				e.glideFor = (e.glideFor or 0) + dt
				if e.glideFor > 0.7 then e.glide += dt total.glide += dt end
			else e.glideFor = 0 end
			local five = moved(5)
]==])
once("march = 0, stuck = 0, inside = 0, pushes = 0, walks = 0, failed = 0, straight = 0, plans","march = 0, glide = 0, stuck = 0, inside = 0, pushes = 0, walks = 0, failed = 0, straight = 0, plans")
once("longest = 0, stuck = 0,","longest = 0, glide = 0, stuck = 0,")
once("on the spot with walking legs %.0f s | no progress","on the spot with walking legs %.0f s | gliding %.0f s | no progress")
once("total.seconds, total.march,\n","total.seconds, total.march, total.glide,\n")
once("| no progress %.0f s | inside %.0f s: %s | routes: %s\"","| gliding %.0f s | no progress %.0f s | inside %.0f s: %s | routes: %s\"")
once("top(e.spots, 3), e.stuck,","top(e.spots, 3), e.glide, e.stuck,")
once("\t\t\tb.want(e.stuck < 0.5,","\t\t\tb.want(e.glide < 0.5, string.format(\"%s: glides along on standing legs for %.0f s\", e.name, e.glide))\n\t\t\tb.want(e.stuck < 0.5,")
return a.." "..put(C)

--======== step 5 (each runs on its own in the Edit command bar, in this order)
--PATCH part5d
local SES=game:GetService("ScriptEditorService") local src
local function once(a,t) local x,y=string.find(src,a,1,true) assert(x,"no "..a) assert(not string.find(src,a,y+1,true),"twice "..a) src=string.sub(src,1,x-1)..t..string.sub(src,y+1) end
local function put(S) local f,e=loadstring(src) assert(f,e) SES:UpdateSourceAsync(S,function() return src end) if S.Source~=src then S.Source=src end return #src end
local P=game.ServerScriptService.Server.NpcPath src=P.Source
once("box.Anchored, box.CanCollide, box.CanQuery, box.CanTouch, box.CastShadow = true, false, false, false, false",
"-- (26 Dec) CanTouch has to be ON: with touch and query both off Roblox leaves the box out of its walking map, and every\n\t\t\t\t-- path since 17 Dec went right through the machines. Query stays off: camera and floor rays must not hit it\n\t\t\t\tbox.Anchored, box.CanCollide, box.CanQuery, box.CanTouch, box.CastShadow = true, false, false, true, false")
once("box.Size = Vector3.new(math.max(1, size.X * 0.85), math.max(4, size.Y), math.max(1, size.Z * 0.85))","box.Size = Vector3.new(math.max(1, size.X), math.max(4, size.Y), math.max(1, size.Z))")
once("local path = nil\n\tif not inEquipment(target) then path = compute(npc, from, target) end -- (26 Dec: inside a box it can only fail)\n","local path = compute(npc, from, target)\n")
local a=put(P)
local C=game.ReplicatedStorage.Tools.GymArcCheck src=C.Source
once("\tlocal params = OverlapParams.new()\n\tparams.FilterType = Enum.RaycastFilterType.Exclude\n\tlocal function bump",[==[
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.RespectCanCollide = true
	-- his trunk as a part: real shapes are compared (a box around a curved rail is no rail)
	local trunk = Instance.new("Part")
	trunk.Name, trunk.Anchored, trunk.CanCollide, trunk.CanTouch, trunk.CanQuery, trunk.Transparency = "GymArcCheckTrunk", true, false, false, false, 1
	trunk.Size = Vector3.new(2.2, 2.6, 1.4)
	trunk.Parent = workspace
	local function bump]==])
once("for _, part in ipairs(workspace:GetPartBoundsInBox(e.root.CFrame * CFrame.new(0, 0.3, 0), Vector3.new(2.6, 2.6, 1.6), params)) do","trunk.CFrame = e.root.CFrame * CFrame.new(0, 0.3, 0)\n\t\t\t\tfor _, part in ipairs(workspace:GetPartsInPart(trunk, params)) do")
once("\tNpcPath.Walk, NpcPath.Plan = walk, plan\n","\ttrunk:Destroy()\n\tNpcPath.Walk, NpcPath.Plan = walk, plan\n")
once("\t\tb.want(total.walks >= 8,",[==[
		-- the ways themselves: from the hall to every machine on the main floor, never through a machine
		local NpcPath = require(game:GetService("ServerScriptService").Server.NpcPath)
		local machines, boxes, walker = {}, {}, workspace.NPCs:FindFirstChild("Dante")
		for _, model in ipairs(game:GetService("CollectionService"):GetTagged("Machine")) do
			local cf, size = model:GetBoundingBox()
			if size.X < 40 and size.Z < 40 then table.insert(boxes, { cf = cf, half = size / 2, model = model }) end
			if (model:FindFirstAncestor("Gym") or model:FindFirstAncestor("ProGym")) and not model:GetAttribute("Members") then table.insert(machines, model) end
		end
		local points, through, noWay = 0, 0, 0
		for i = 1, #machines, 3 do
			local goal = machines[i]:GetPivot() * CFrame.new(0, 0, 6)
			local way = NpcPath.Plan(walker, Vector3.new(0, 3.6, -20), goal.Position)
			if not way then noWay += 1 end
			for j = 1, #(way or {}) - 2 do
				points += 1
				for _, box in ipairs(boxes) do
					local q = box.cf:PointToObjectSpace(way[j])
					if math.abs(q.X) < box.half.X and math.abs(q.Z) < box.half.Z and math.abs(q.Y) < box.half.Y + 2 then through += 1 break end
				end
			end
		end
		b.want(points > 50 and through / math.max(points, 1) < 0.02, string.format("ways go through machines: %d of %d points", through, points))
		b.want(noWay <= 2, noWay .. " machines without a way")
		b.want(total.walks >= 8,]==])
once("inside things %.0f s\", total.walks, total.failed, total.inside)","inside things %.0f s; ways: %d of %d points in a machine, %d without a way\", total.walks, total.failed, total.inside, through, points, noWay)")
return a.." "..put(C)

--======== step 6 (each runs on its own in the Edit command bar, in this order)
--PATCH part5e
local SES=game:GetService("ScriptEditorService") local C=game.ReplicatedStorage.Tools.GymArcCheck local src=C.Source
local function once(a,t) local x,y=string.find(src,a,1,true) assert(x,"no "..a) assert(not string.find(src,a,y+1,true),"twice "..a) src=string.sub(src,1,x-1)..t..string.sub(src,y+1) end
once("\t\t\tfor j = 1, #(way or {}) - 2 do\n\t\t\t\tpoints += 1\n","\t\t\tfor j = 1, #(way or {}) do\n\t\t\t\tif ((way[j] - goal.Position) * Vector3.new(1, 0, 1)).Magnitude < 10 then break end -- (the goal itself may be beside the next machine)\n\t\t\t\tpoints += 1\n")
once("through / math.max(points, 1) < 0.02","through / math.max(points, 1) < 0.01")
assert(loadstring(src)) SES:UpdateSourceAsync(C,function() return src end) if C.Source~=src then C.Source=src end
local o={#src} local function grep(pat,where) for _,r in ipairs(where) do for _,s in ipairs(r:GetDescendants()) do if s:IsA("LuaSourceContainer") and s.Name~="GymArcCheck" then local n=0 for l in (s.Source.."\n"):gmatch("(.-)\n") do n+=1 if l:find(pat) then table.insert(o,s.Name..":"..n..": "..l:sub(1,170)) end end end end end end
grep("LocalTrainers",{game.StarterPlayer,game.ReplicatedStorage.Shared}) grep("^function TrainerService%.",{game.ServerScriptService}) return table.concat(o,"\n")