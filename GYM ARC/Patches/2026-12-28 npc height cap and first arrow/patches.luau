local SES=game:GetService("ScriptEditorService") local out={}
local function write(m,new) local was=#m.Source SES:UpdateSourceAsync(m,function() return new end) if m.Source~=new then m.Source=new end out[#out+1]=m.Name.." "..was.." -> "..#m.Source.." editor "..tostring(SES:GetEditorSource(m)==new) end
local function patch(m,list) local src=m.Source for i,p in list do local a,b=src:find(p[1],1,true) assert(a,m.Name.." not found "..i) assert(not src:find(p[1],b+1,true),m.Name.." twice "..i) src=src:sub(1,a-1)..p[2]..src:sub(b+1) end write(m,src) end
local SV,SH,SPS=game.ServerScriptService.Server,game.ReplicatedStorage.Shared,game.StarterPlayer.StarterPlayerScripts
patch(SV.NpcService,{
{[=[
local BodyShape = require(ReplicatedStorage.Shared.BodyShape)
]=],[=[
local BodyShape = require(ReplicatedStorage.Shared.BodyShape)
-- (28 Dec, owner: "i think npcs max height should be 6'6 too") the ONE cap for every NPC: Build and ApplyBody both go through it.
-- The number is the players' own (GrowthSpurts.MaxHeightInches). Statues are not built here
local MAX_RATIO = require(ReplicatedStorage.Shared.Config.GrowthSpurts).MaxHeightInches / BodyShape.BaseHeight
]=]},
{"desc.HeightScale = Body.DrawScale(spec.scale.height or 1)","desc.HeightScale = Body.DrawScale(math.min(spec.scale.height or 1, MAX_RATIO))"},
{[=[
function NpcService.ApplyBody(npc, heightScale, headGrowth)
]=],[=[
function NpcService.ApplyBody(npc, heightScale, headGrowth)
	if heightScale then heightScale = math.min(heightScale, MAX_RATIO) end
]=]},
})
patch(SH.Config.Trainers,{
{"Trainers.MaxHeightInches = 84 --","Trainers.MaxHeightInches = require(script.Parent.GrowthSpurts).MaxHeightInches -- (28 Dec, owner: nobody over 6'6\": the players' number; was 84) --"},
{[=[
Trainers.FollowerScalePerStage = 0.03 -- the follower is 3% bigger per stage
]=],[=[
Trainers.FollowerScalePerStage = 0.03 -- the follower is 3% bigger per stage
-- (28 Dec) ... but never taller than 6'6": an evolved Solaris (6'6" already) stood over every player
function Trainers.StageScale(id: string, stage: number): number
	local inches = Trainers.ById[id] and Trainers.ById[id].heightInches or 60
	return math.min(1 + Trainers.FollowerScalePerStage * (stage - 1), math.max(Trainers.MaxHeightInches / inches, 1))
end
]=]},
})
patch(SPS.TrainerFollowClient,{{"(1 + Trainers.FollowerScalePerStage * (stage - 1))","Trainers.StageScale(id, stage)"}})
patch(SV.GymGoerService,{{"local GYM_GIANTS = { Tank = 94, Hank = 96, Bruno = 104, Magnus = 108, Gunnar = 100, Vince = 114, Dolores = 106, Gina = 104, Sal = 108 }",
"-- (28 Dec, owner: nobody over 6'6\") was 94 to 114; Hank and Magnus take their boss height from Config/Story below\nlocal GYM_GIANTS = { Tank = 74, Hank = 70, Bruno = 76, Magnus = 67, Gunnar = 75, Vince = 78, Dolores = 73, Gina = 72, Sal = 77 }"}})
patch(SH.UI.GuidePath,{
{[=[
local GOAL_NEAR = if GLOW then 9 else 6
]=],[=[
local GOAL_NEAR = if GLOW then 9 else 6
-- (28 Dec) the trail went to the spot BESIDE the bench, so at the very first look the strip pointed left, away from the bench
-- straight ahead. Now: this close to the machine's outline there is no trail, and with a free way in STRAIGHT studs it runs
-- straight at the machine
local AT_MACHINE, STRAIGHT = 4.5, 30
local guideBox = nil -- { cf, half } of the machine
local straightNow = false
local FLAT_XZ = Vector3.new(1, 0, 1)
-- only the solid parts: with its loaded bar a bench is 11 studs wide and the benches stand 9 apart, so from the east every way
-- looked blocked by a neighbour. Kept for 60 s: this runs for every waypoint and every machine nearby
local boxes = setmetatable({}, { __mode = "k" })
local function boxOf(model: Model)
	local kept = boxes[model]
	if kept and os.clock() - kept.at < 60 then return kept end
	local cf, size = model:GetBoundingBox()
	local lo, hi = Vector3.one * math.huge, -Vector3.one * math.huge
	for _, part in ipairs(model:GetDescendants()) do
		if not (part:IsA("BasePart") and part.CanCollide) then continue end
		local at, s = cf:ToObjectSpace(part.CFrame), part.Size / 2
		local r, u, l = at.RightVector, at.UpVector, at.LookVector
		local half = Vector3.new(math.abs(r.X) * s.X + math.abs(u.X) * s.Y + math.abs(l.X) * s.Z, 0,
			math.abs(r.Z) * s.X + math.abs(u.Z) * s.Y + math.abs(l.Z) * s.Z)
		lo, hi = lo:Min(at.Position - half), hi:Max(at.Position + half)
	end
	local box = { cf = cf, half = size / 2, at = os.clock() }
	if hi.X > lo.X then
		local mid = (lo + hi) / 2
		box.cf, box.half = cf * CFrame.new(mid.X, 0, mid.Z), (hi - lo) / 2
	end
	boxes[model] = box
	return box
end
local function boxDistance(box, point: Vector3): number
	local p = box.cf:PointToObjectSpace(point)
	return Vector3.new(math.max(math.abs(p.X) - box.half.X, 0), 0, math.max(math.abs(p.Z) - box.half.Z, 0)).Magnitude
end
-- the spot where a straight walk from `from` meets the machine's outline; nil = too far, or something stands in the way
-- (leaving = the end of a found path: a neighbour it already touches doesn't count, and it aims at the machine's nearest corner)
local function straightTo(from: Vector3, model: Model, leaving: boolean?): Vector3?
	local box = boxOf(model)
	if boxDistance(box, from) > STRAIGHT then return nil end
	local to = Vector3.new(box.cf.Position.X, from.Y, box.cf.Position.Z)
	if leaving then
		local p = box.cf:PointToObjectSpace(from)
		local near = box.cf:PointToWorldSpace(Vector3.new(math.clamp(p.X, -box.half.X, box.half.X), 0, math.clamp(p.Z, -box.half.Z, box.half.Z)))
		to = Vector3.new(near.X, from.Y, near.Z)
	end
	local way = to - from
	local steps = math.max(math.ceil(way.Magnitude / 0.5), 1)
	local edge = nil
	for i = 0, steps do
		local at = from + way * (i / steps)
		if boxDistance(box, at) <= 0.15 then edge = at break end
	end
	if not edge or (edge - from).Magnitude < 0.5 then return nil end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { player.Character, Workspace.CurrentCamera, model }
	params.RespectCanCollide = true
	for _, up in ipairs({ -1.5, 0.5 }) do
		if Workspace:Raycast(from + Vector3.new(0, up, 0), edge - from, params) then return nil end
	end
	for _, other in ipairs(CollectionService:GetTagged("Machine")) do -- (the machines are not hit by rays)
		if other == model or not other:IsA("Model") or not other:IsDescendantOf(Workspace) then continue end
		if ((other:GetPivot().Position - from) * FLAT_XZ).Magnitude > STRAIGHT + 8 then continue end
		local b = boxOf(other)
		if leaving and boxDistance(b, from) < 0.4 then continue end
		for i = 0, steps do
			local at = from + way * (i / steps)
			if boxDistance(box, at) <= 0.15 then break end
			if boxDistance(b, at) < 0.4 then return nil end
		end
	end
	return edge
end
]=]},
{[=[
	if guideGoal and (((feet - guideGoal) * Vector3.new(1, 0, 1)).Magnitude < GOAL_NEAR
]=],[=[
	if guideGoal and ((guideBox and boxDistance(guideBox, feet) < AT_MACHINE)
		or ((feet - guideGoal) * Vector3.new(1, 0, 1)).Magnitude < GOAL_NEAR
]=]},
{[=[
	if not force and polyline and offPath < OFF_PATH then return end
	lastFrom = from
	computing = true
	local target = targetPoint -- (the step can end while the path is computing: targetPoint turns nil)
	local model = targetModel
	task.spawn(function()
]=],[=[
	local model = targetModel
	local edge = if model and model.Parent and not (straightNow and not force and offPath < OFF_PATH) then straightTo(from, model) else nil
	if not force and polyline and offPath < OFF_PATH and not edge then return end
	lastFrom = from
	computing = true
	local target = targetPoint -- (the step can end while the path is computing: targetPoint turns nil)
	if edge and model then
		computing = false
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { player.Character, Workspace.CurrentCamera, model }
		params.RespectCanCollide = true
		local hit = Workspace:Raycast(from, Vector3.new(0, -8, 0), params)
		local floorY = if hit then hit.Position.Y else target.Y
		guideGoal, guideBox, straightNow = model:GetPivot().Position, boxOf(model), true
		placeDots({ Vector3.new(from.X, floorY, from.Z), Vector3.new(edge.X, floorY, edge.Z) })
		return
	end
	task.spawn(function()
]=]},
{[=[
			guideGoal = goal
			placeDots(points)
]=],[=[
			guideGoal, straightNow = goal, false
			guideBox = if goal and model then boxOf(model) else nil
			placeDots(points)
]=]},
})
return table.concat(out,"\n")

--[==[ PART 2, applied right after part 1 (28 Dec)
UI/GuidePath, in refreshPath, the block "one more short step toward the machine": before `local last = points[#points]`
			-- (28 Dec) from the first point with a free way on, the path runs straight at the machine (it ended beside the bench)
			local turned = false
			for i, point in ipairs(points) do
				local edgeAt = straightTo(point + Vector3.new(0, 3, 0), model) or (i == #points and straightTo(point + Vector3.new(0, 3, 0), model, true))
				if edgeAt then
					for k = #points, i + 1, -1 do table.remove(points, k) end
					table.insert(points, Vector3.new(edgeAt.X, point.Y, edgeAt.Z))
					turned = true
					break
				end
			end
and the next `if d.Magnitude > 0.6` becomes `if not turned and d.Magnitude > 0.6`

NpcService.ApplyBody, after Body.ApplyTo: `desc.HeightScale = math.min(desc.HeightScale, Body.DrawScale(MAX_RATIO))` (also without a given height)

StarterPlayerScripts/LowGraphicsLights: new BAKED = 0.1, `painted` (player attribute MobilePerf) and overPaint(light);
apply(): `local v = if painted and overPaint(light) then b * BAKED elseif low then b * factor(light) else b`;
refresh() also runs when `painted` changes. BAKED = 1 is the old behaviour.

UNDO: put v5187's text of these scripts back (Version History): NpcService 20838, Config/Trainers 83920, TrainerFollowClient 63169,
GymGoerService 70930, UI/GuidePath 47471, LowGraphicsLights 3852 bytes.
]==]

--[==[ PART 3, on top of v5201 = v5210 (28 Dec): the strip ran through neighbour benches
ServerScriptService.PlayerCollisions, after `CollisionGroupSetCollidable(GROUP, GROUP, false)`:
local ZONE = "GuideZone"
pcall(function() PhysicsService:RegisterCollisionGroup(ZONE) end)
local function freeZone()
	for _, group in ipairs(PhysicsService:GetRegisteredCollisionGroups()) do
		PhysicsService:CollisionGroupSetCollidable(ZONE, group.name, false)
	end
end
freeZone()
and freeZone() once more in the loop that waits for "Trainers".

UI/GuidePath:
- boxOf keeps a box for 60 s (was 5)
- straightTo: its rays also ignore Workspace.NPCs, Workspace.LocalTrainers and every player's character
- new before refreshPath: addZones() (per machine one invisible block, CanCollide on, CanQuery and CanTouch off, group GuideZone, 6 high,
  as big as the machine's solid parts, in Workspace.GuideZones; none at all while the group is missing or touches anything)
  and pushOut(point, model) (out of every other machine's box, to 1 stud beside it)
- refreshPath: `addZones()` first; `agent:ComputeAsync(pushOut(feet, nil), target)`; every waypoint step is split into studs and pushed out
- showPath: `addZones()` right after `wantedTarget = machineId`
UNDO: v5201's text of GuidePath (52680) and PlayerCollisions; nothing else hangs on them.

Tools/GymArcCheck (132002 bytes) = vault Roblox Playbook/Tools/GymArcCheck.luau
]==]
