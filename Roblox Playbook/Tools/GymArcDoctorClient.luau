--[[ GymArcDoctorClient (GYM ARC, 19 Dec 2026; owner "Build it", vault GYM ARC/Research/2026-12-19 Lauren Tan - agent methods.md s.7)
The CLIENT half of GymArcDoctor: what a player sees. Read-only. A ModuleScript in ReplicatedStorage.Tools (game code never
requires it). Run it in a Studio Play on TEMPORARY data, from the Client datamodel:
    local D = require(game.ReplicatedStorage.Tools.GymArcDoctorClient)
    return D.Run({ watch = 8 })                -- every check; returns the report text (also printed)
    return D.Run({ only = { "bodies" } })      -- one group: bodies, clothes, prompts, ui, guide, lighting
Every line: PASS / FAIL / WARN / SKIP, the check, the instance path, the measured numbers. The last line counts them.

Checks (each one is a bug the owner hit; add one per new owner bug report, with the date and his words):
  HEAD      (17-19 Dec "sunk heads")      head centre above the upper torso's top + 15% of the head height
  FEET      (17-19 Dec "no feet")         a visible foot whose sole is at or below the shin's bottom
  WAIST     (19 Dec "gap at the waist")   upper torso bottom no more than 0.15 studs above the lower torso top
  SPIKE     (18 Dec Mike's elbow spike)   no limb box reaches farther from its bone than 1.25 x the bone + 0.6 studs
  TIER      (19 Dec "odd bodies")         arm, leg and torso neighbours at most one mesh tier apart (StageBodyClient MESH_TIERS)
  CLOTHES   (18 Dec "NPCs naked")         every VISIBLE NPC has a Shirt and Pants with a template; watch = seconds to also
                                          catch NPCs that stream in (the moment they become visible)
  PROMPT    (17-18 Dec Ned's F, the arm-table prompt, the Agency desk) every machine / table / NPC / desk prompt can be
                                          used: Enabled (or held off with a locked twin), reach > 0 (BaseReach counts),
                                          key E for machines and tables, F for NPCs and desk NPCs
  LOCKLABEL (18 Dec the stale "Locked")   a gated prompt (UnlockGateClient TAGS) is locked exactly when the server's data
                                          fails Guides.Met, and the twin says "Unlocks at ..."; run at Growth Spurt 0 and 1
  OVERLAP   (18 Dec "screen is so packed") no two visible HUD blocks overlap (run at 844x390 and PC, weight picker open too)
  CENTRE    (18 Dec)                      while lifting nothing covers the middle 50% of the screen
  GUIDE     (18 Dec "the arrow points at wrong direction") the last chevron of the guide path points INTO its target;
                                          within 6 studs of the target no arrows show, only the outline (v4410)
  BOSSLABEL (18 Dec "it says locked but i press f and i can arm wrestle") a boss's BossPrompt says "Locked ..." exactly
                                          when Story.NeedMet says no (inside the BOSSES group; run at GS0 and GS1)
  GYMLIGHTS (16 Dec "the entire gym lighting never load") inside the one building (Starter, Pro, Members, VIP) every part
                                          of it keeps at least half its lamps on (GymLightsClient used to switch Pro's 89 off)
  MACHINES  (25 Dec, 76 of 119 dead on one start) every free machine answers to MachineClient (only = {"machines"}, after PLAY)
  GRIPS     (22 Dec leg press hands in the air) on a machine with handles both fists stay within 0.3 studs of a handle for the
                                          whole rep (only = {"grips"} while on the machine)
  FILL      (17 Dec "it only lights up the one near me") inside the hall the fill (Lighting.Ambient, max channel) is at
                                          least 0.85, so the room reads lit when Roblox drops far lamps; lamps are accents
]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local Workspace = game:GetService("Workspace")

local D = {}
local lines, counts = {}, { PASS = 0, FAIL = 0, WARN = 0, SKIP = 0 }
local function out(status: string, check: string, path: string, detail: string?)
	counts[status] += 1
	table.insert(lines, string.format("%s  %-9s %s  %s", status, check, path, detail or ""))
end
local function r2(x: number): string return string.format("%.2f", x) end

------------------------------------------------------------------------
-- geometry helpers (world boxes of rotated parts)
------------------------------------------------------------------------
local function extentY(p: BasePart): number -- half height of the part's box along world up
	local cf, s = p.CFrame, p.Size / 2
	return math.abs(cf.RightVector.Y) * s.X + math.abs(cf.UpVector.Y) * s.Y + math.abs(cf.LookVector.Y) * s.Z
end
local function topY(p: BasePart): number return p.Position.Y + extentY(p) end
local function bottomY(p: BasePart): number return p.Position.Y - extentY(p) end
local function corners(p: BasePart)
	local cf, s, list = p.CFrame, p.Size / 2, {}
	for _, x in ipairs({ -1, 1 }) do for _, y in ipairs({ -1, 1 }) do for _, z in ipairs({ -1, 1 }) do
		table.insert(list, cf:PointToWorldSpace(Vector3.new(x * s.X, y * s.Y, z * s.Z)))
	end end end
	return list
end
local function distToSegment(p: Vector3, a: Vector3, b: Vector3): number
	local ab = b - a
	local t = if ab.Magnitude < 1e-4 then 0 else math.clamp((p - a):Dot(ab) / ab:Dot(ab), 0, 1)
	return (p - (a + ab * t)).Magnitude
end
local function jointWorld(character: Model, motorName: string, partName: string): Vector3?
	local part = character:FindFirstChild(partName)
	local motor = part and part:FindFirstChild(motorName)
	if motor and motor:IsA("Motor6D") and motor.Part1 then return (motor.Part1.CFrame * motor.C1).Position end
	return nil
end
local function shown(p: Instance?): boolean
	return p ~= nil and p:IsA("BasePart") and p.Transparency < 0.99 and p.LocalTransparencyModifier < 0.99
end

------------------------------------------------------------------------
-- bodies
------------------------------------------------------------------------
-- (19 Dec calibration) GYM ARC bodies hide the R15 Head and draw a block ClassicHead: the visible head is that one
local function headOf(m: Model): Instance?
	local c = m:FindFirstChild("ClassicHead")
	if c and c:IsA("BasePart") and shown(c) then return c end
	return m:FindFirstChild("Head")
end

local MESH_TIERS = { 0, 6, 9, 13, 17, 20, 24, 26 } -- (StageBodyClient)
local function tierOf(g: number): number
	local k = 1
	for i = 1, #MESH_TIERS - 1 do if g >= MESH_TIERS[i] then k = i end end
	return k
end
local stageOfMesh = nil -- [MeshId] = stage (built once from ReplicatedStorage.BodyStagesR15)
local function meshStages()
	if stageOfMesh then return stageOfMesh end
	stageOfMesh = {}
	local folder = ReplicatedStorage:FindFirstChild("BodyStagesR15")
	if folder then
		for _, rig in ipairs(folder:GetChildren()) do
			local g = tonumber(string.match(rig.Name, "^GS(%d+)$"))
			if g then
				for _, d in ipairs(rig:GetDescendants()) do
					if d:IsA("MeshPart") and d.MeshId ~= "" then stageOfMesh[d.MeshId] = g end
				end
			end
		end
	end
	return stageOfMesh
end
local function bodies(): { Model }
	local list = {}
	for _, p in ipairs(Players:GetPlayers()) do if p.Character then table.insert(list, p.Character) end end
	for _, folderName in ipairs({ "NPCs", "LocalTrainers" }) do
		local f = Workspace:FindFirstChild(folderName)
		if f then
			for _, m in ipairs(f:GetChildren()) do
				if m:IsA("Model") and m:FindFirstChildOfClass("Humanoid") and m:FindFirstChild("UpperTorso") then table.insert(list, m) end
			end
		end
	end
	return list
end
local LIMBS = { -- part, its joint, the next joint down the chain (in which part)
	{ "LeftUpperArm", "LeftShoulder", "LeftElbow", "LeftLowerArm" }, { "RightUpperArm", "RightShoulder", "RightElbow", "RightLowerArm" },
	{ "LeftLowerArm", "LeftElbow", "LeftWrist", "LeftHand" }, { "RightLowerArm", "RightElbow", "RightWrist", "RightHand" },
	{ "LeftUpperLeg", "LeftHip", "LeftKnee", "LeftLowerLeg" }, { "RightUpperLeg", "RightHip", "RightKnee", "RightLowerLeg" },
	{ "LeftLowerLeg", "LeftKnee", "LeftAnkle", "LeftFoot" }, { "RightLowerLeg", "RightKnee", "RightAnkle", "RightFoot" },
}
function D.Bodies(opts)
	local stages = meshStages()
	for _, m in ipairs(bodies()) do
		local path = m:GetFullName()
		local head, up, low = headOf(m), m:FindFirstChild("UpperTorso"), m:FindFirstChild("LowerTorso")
		if not (shown(up) or shown(head)) then
			out("SKIP", "BODY", path, "not visible on this client (veiled / culled)")
			continue
		end
		-- HEAD
		if head and up and head:IsA("BasePart") and up:IsA("BasePart") then
			-- (19 Dec calibration) measured along the torso's own up axis, so a body lying on a bench or leaning at a desk counts too
			local axis = up.CFrame.UpVector
			local top = up.Size.Y / 2
			local need = top + 0.15 * head.Size.Y
			local hy = (head.Position - up.Position):Dot(axis)
			out(if hy >= need then "PASS" elseif hy >= top then "WARN" else "FAIL", "HEAD", head:GetFullName(),
				"head centre " .. r2(hy) .. " above the torso centre, torso top " .. r2(top) .. " (FAIL below it, WARN under top + 15% head " .. r2(need) .. ")")
		end
		-- FEET
		for _, side in ipairs({ "Left", "Right" }) do
			local foot, shin = m:FindFirstChild(side .. "Foot"), m:FindFirstChild(side .. "LowerLeg")
			if not (shin and shin:IsA("BasePart")) then continue end
			if not shown(foot) then
				out("FAIL", "FEET", path .. "." .. side .. "Foot", "missing or invisible")
			else
				local fb, sb = bottomY(foot :: BasePart), bottomY(shin)
				out(if fb <= sb + 0.05 then "PASS" else "FAIL", "FEET", (foot :: Instance):GetFullName(), "sole " .. r2(fb) .. " vs shin bottom " .. r2(sb))
			end
		end
		-- WAIST
		if up and low and up:IsA("BasePart") and low:IsA("BasePart") then
			local gap = bottomY(up) - topY(low)
			out(if gap <= 0.15 then "PASS" else "FAIL", "WAIST", up:GetFullName(), "seam gap " .. r2(gap) .. " (max 0.15)")
		end
		-- ARMGAP (22 Dec, body-limbs): a grown arm on the stock torso floated off the shoulder
		for _, side in ipairs({ "Left", "Right" }) do
			local arm = m:FindFirstChild(side .. "UpperArm")
			local at, aa = up and up:FindFirstChild(side .. "ShoulderRigAttachment"), arm and arm:FindFirstChild(side .. "ShoulderRigAttachment")
			if not (at and aa and up:IsA("BasePart") and arm:IsA("BasePart") and shown(up) and shown(arm)) then continue end
			local gap = math.abs(at.Position.X - aa.Position.X) - arm.Size.X / 2 - up.Size.X / 2
			out(if gap <= 0.02 then "PASS" else "FAIL", "ARMGAP", arm:GetFullName(), "arm sits " .. r2(gap) .. " outside the torso (max 0.02)")
		end
		-- SPIKE
		for _, l in ipairs(LIMBS) do
			local part = m:FindFirstChild(l[1])
			local a, b = jointWorld(m, l[2], l[1]), jointWorld(m, l[3], l[4])
			if not (part and part:IsA("BasePart") and a and b and shown(part)) then continue end
			local bone = (b - a).Magnitude
			local far = 0
			for _, c in ipairs(corners(part)) do far = math.max(far, distToSegment(c, a, b)) end
			local limit = 1.25 * bone + 0.6
			out(if far <= limit then "PASS" else "FAIL", "SPIKE", part:GetFullName(), "box reaches " .. r2(far) .. " from the bone (limit " .. r2(limit) .. ")")
		end
		-- TIER
		local stageOf = {}
		for _, name in ipairs({ "UpperTorso", "LowerTorso", "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm",
			"LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg" }) do
			local p = m:FindFirstChild(name)
			if p and p:IsA("MeshPart") then stageOf[name] = stages[p.MeshId] end
		end
		local pairsList = { { "UpperTorso", "LowerTorso" } }
		for _, side in ipairs({ "Left", "Right" }) do
			table.insert(pairsList, { side .. "UpperArm", side .. "LowerArm" })
			table.insert(pairsList, { side .. "UpperLeg", side .. "LowerLeg" })
		end
		local any = false
		for _, pr in ipairs(pairsList) do
			local g1, g2 = stageOf[pr[1]], stageOf[pr[2]]
			if g1 and g2 then
				any = true
				local d = math.abs(tierOf(g1) - tierOf(g2))
				out(if d <= 1 then "PASS" else "FAIL", "TIER", path .. "." .. pr[1], pr[1] .. " GS" .. g1 .. " / " .. pr[2] .. " GS" .. g2 .. ": " .. d .. " tier(s) apart")
			end
		end
		if not any then out("SKIP", "TIER", path, "no stage meshes on this body") end
	end
end

------------------------------------------------------------------------
-- clothes (NPCs): visible = dressed
------------------------------------------------------------------------
local function dressed(m: Model): (boolean, string)
	local sh, pa = m:FindFirstChildOfClass("Shirt"), m:FindFirstChildOfClass("Pants")
	local ok = sh ~= nil and sh.ShirtTemplate ~= "" and pa ~= nil and pa.PantsTemplate ~= ""
	return ok, "Shirt " .. (if sh and sh.ShirtTemplate ~= "" then "yes" else "NO") .. ", Pants " .. (if pa and pa.PantsTemplate ~= "" then "yes" else "NO")
end
local function npcModels(): { Model }
	local list = {}
	for _, folderName in ipairs({ "NPCs", "LocalTrainers" }) do
		local f = Workspace:FindFirstChild(folderName)
		if f then for _, m in ipairs(f:GetChildren()) do if m:IsA("Model") and m:FindFirstChildOfClass("Humanoid") then table.insert(list, m) end end end
	end
	return list
end
local NO_CLOTHES = { GymCat = true, FrostTitanStatue = true } -- (not people)
function D.Clothes(opts)
	for _, m in ipairs(npcModels()) do
		if NO_CLOTHES[m.Name] then continue end
		if not (shown(m:FindFirstChild("UpperTorso")) or shown(m:FindFirstChild("Torso"))) then continue end
		local ok, what = dressed(m)
		out(if ok then "PASS" else "FAIL", "CLOTHES", m:GetFullName(), "visible: " .. what)
	end
	local secs = opts and opts.watch or 0
	if secs <= 0 then return end
	-- NPCs that appear while we watch: judged the first moment their body is visible
	local seen, conns, judged = {}, {}, 0
	local function track(m: Instance)
		if not (m:IsA("Model") and m:FindFirstChildOfClass("Humanoid")) or NO_CLOTHES[m.Name] then return end
		seen[m] = false
	end
	for _, folderName in ipairs({ "NPCs", "LocalTrainers" }) do
		local f = Workspace:FindFirstChild(folderName)
		if f then table.insert(conns, f.ChildAdded:Connect(function(m) task.defer(track, m) end)) end
	end
	local t0 = os.clock()
	while os.clock() - t0 < secs do
		for m, done in pairs(seen) do
			if not done and m.Parent and shown(m:FindFirstChild("UpperTorso")) then
				seen[m] = true judged += 1
				local ok, what = dressed(m)
				out(if ok then "PASS" else "FAIL", "CLOTHES", m:GetFullName(), "first visible frame: " .. what)
			end
		end
		task.wait(0.05)
	end
	for _, c in ipairs(conns) do c:Disconnect() end
	out("PASS", "CLOTHES", "(watch)", judged .. " NPC(s) streamed in during " .. secs .. " s")
end

------------------------------------------------------------------------
-- prompts
------------------------------------------------------------------------
local GATE_TAGS = { -- (UnlockGateClient TAGS)
	ArmWrestleTable = "ArmWrestle", BullyTable = "ArmWrestle", ArmWrestleRookie = "ArmWrestle",
	PumpShopCounter = "Supplements", CoconutStand = "Supplements", MealShop = "Supplements",
	PumpShopClerk = "Supplements", TrainerDesk = "Trainers", AgencyBoard = "Trainers", AuraStand = "Inventory/Auras",
}
local TABLE_TAGS = { ArmWrestleTable = true, BullyTable = true, ArmWrestleRookie = true, ArmHallTable = true }
local function kindOf(prompt: ProximityPrompt): (string?, string?) -- "npc" / "machine" / "table", gate key
	local key, kind = nil, nil
	local a = prompt.Parent
	while a and a ~= Workspace do
		for tag, k in pairs(GATE_TAGS) do if CollectionService:HasTag(a, tag) then key = key or k end end
		for tag in pairs(TABLE_TAGS) do if CollectionService:HasTag(a, tag) then kind = kind or "table" end end
		if not kind and a:IsA("Model") then
			if a:FindFirstChildOfClass("Humanoid") and not Players:GetPlayerFromCharacter(a) then kind = "npc"
			elseif a:GetAttribute("MachineId") ~= nil then kind = "machine" end
		end
		a = a.Parent
	end
	if not kind and prompt:HasTag("NpcPrompt") then kind = "npc" end
	return kind, key
end
local function serverData()
	local remote = ReplicatedStorage:FindFirstChild("Remotes") and ReplicatedStorage.Remotes:FindFirstChild("GetData")
	if not remote then return nil end
	local ok, data = pcall(function() return remote:InvokeServer() end)
	return if ok then data else nil
end
function D.Prompts(opts)
	local Guides = require(ReplicatedStorage.Shared.Config.Guides)
	local data = serverData()
	local spurts = type(data) == "table" and data.growthSpurts or "?"
	local checked = 0
	for _, prompt in ipairs(Workspace:GetDescendants()) do
		if not prompt:IsA("ProximityPrompt") or prompt:GetAttribute("LockTwin") then continue end
		local kind, key = kindOf(prompt)
		if not kind then continue end
		checked += 1
		local path = prompt:GetFullName()
		local twin = nil
		for _, s in ipairs(prompt.Parent:GetChildren()) do if s:IsA("ProximityPrompt") and s:GetAttribute("LockTwin") then twin = s end end
		-- the one the player really gets: the prompt, or its locked twin while the feature is locked
		local live = if not prompt.Enabled and twin and twin.Enabled then twin else prompt
		local reach = live.MaxActivationDistance
		local base = live:GetAttribute("BaseReach")
		if reach <= 0 and type(base) == "number" then reach = base end -- (MachineKeyClient: unpicked tables wait at 0)
		local wantKey = if kind == "npc" then Enum.KeyCode.F else Enum.KeyCode.E
		local deskNpc = key == "Trainers" or key == "Supplements"
		if deskNpc and live.KeyboardKeyCode == Enum.KeyCode.F then wantKey = Enum.KeyCode.F end
		local okUse = live.Enabled and reach > 0
		local tutGui = Players.LocalPlayer.PlayerGui:FindFirstChild("Tutorial")
		if not okUse and tutGui and tutGui:IsA("ScreenGui") and tutGui.Enabled and reach > 0 then
			out("SKIP", "PROMPT", path, kind .. ": held off during the tutorial (run again after it)")
			continue
		end
		out(if okUse then "PASS" else "FAIL", "PROMPT", path,
			kind .. ": Enabled " .. tostring(live.Enabled) .. ", reach " .. r2(reach) .. (if live == twin then " (locked twin)" else ""))
		out(if live.KeyboardKeyCode == wantKey then "PASS" else "FAIL", "PROMPT", path, "key " .. live.KeyboardKeyCode.Name .. " (want " .. wantKey.Name .. " for " .. kind .. ")")
		if key then
			local lock = Guides.LockOf and Guides.LockOf(key)
			if lock and type(data) == "table" then
				local okMet, met = pcall(Guides.Met, lock.need, data)
				local shouldLock = okMet and not met
				local isLocked = twin ~= nil and not prompt.Enabled
				local label = if twin then twin.ActionText else prompt.ActionText
				local labelOk = (not isLocked) or (string.find(label, "Unlocks") ~= nil)
				out(if (shouldLock == isLocked) and labelOk then "PASS" else "FAIL", "LOCKLABEL", path,
					key .. " at GS" .. tostring(spurts) .. ": server says " .. (if shouldLock then "LOCKED" else "open") ..
					", prompt shows " .. (if isLocked then "LOCKED \"" .. label .. "\"" else "open \"" .. prompt.ActionText .. "\""))
			end
		end
	end
	if checked == 0 then out("SKIP", "PROMPT", "workspace", "no machine / table / NPC prompts streamed in") end
end

------------------------------------------------------------------------
-- HUD overlap + the centre while lifting
------------------------------------------------------------------------
-- (19 Dec calibration) TestPhoneSize only changes the LAYOUT (Kit draws the phone layout across the real window), so the
-- geometry is always measured in the real viewport
local function screenSize(): Vector2
	return Workspace.CurrentCamera.ViewportSize
end
local function reallyVisible(g: GuiObject): boolean
	local a: Instance? = g
	while a and not a:IsA("ScreenGui") do
		if a:IsA("GuiObject") and not a.Visible then return false end
		if a:IsA("CanvasGroup") and a.GroupTransparency > 0.95 then return false end
		a = a.Parent
	end
	return a ~= nil and (a :: ScreenGui).Enabled
end
local function draws(g: GuiObject): boolean -- the block itself, or something in it, puts pixels on screen
	local function one(x: Instance): boolean
		if not x:IsA("GuiObject") or not x.Visible then return false end
		if x.BackgroundTransparency < 0.95 then return true end
		if (x:IsA("ImageLabel") or x:IsA("ImageButton")) and x.Image ~= "" and x.ImageTransparency < 0.95 then return true end
		if (x:IsA("TextLabel") or x:IsA("TextButton")) and x.Text ~= "" and x.TextTransparency < 0.95 then return true end
		return false
	end
	if one(g) then return true end
	for _, d in ipairs(g:GetDescendants()) do if one(d) and reallyVisible(d :: GuiObject) then return true end end
	return false
end
local SKIP_GUIS = { AdminPanel = true, Chat = true, TouchGui = true, Freecam = true, BubbleChat = true, ScreenSize = true }
-- HUD blocks: walk down from each HUD ScreenGui through full-screen holders; the first smaller visible things are blocks
local function hudBlocks(): { GuiObject }
	local pg = Players.LocalPlayer:WaitForChild("PlayerGui")
	local scr = screenSize()
	local blocks = {}
	local function walk(x: Instance, depth: number)
		for _, c in ipairs(x:GetChildren()) do
			if not c:IsA("GuiObject") or not c.Visible then continue end
			local s = c.AbsoluteSize
			if s.X >= scr.X * 0.7 and s.Y >= scr.Y * 0.7 and depth < 4 then
				walk(c, depth + 1)
			elseif s.X > 4 and s.Y > 4 and draws(c) then
				table.insert(blocks, c)
			end
		end
	end
	for _, gui in ipairs(pg:GetChildren()) do
		if gui:IsA("ScreenGui") and gui.Enabled and not SKIP_GUIS[gui.Name] and gui.DisplayOrder <= 22 then walk(gui, 0) end
	end
	return blocks
end
local function overlapArea(a: GuiObject, b: GuiObject): number
	local ap, as, bp, bs = a.AbsolutePosition, a.AbsoluteSize, b.AbsolutePosition, b.AbsoluteSize
	local w = math.min(ap.X + as.X, bp.X + bs.X) - math.max(ap.X, bp.X)
	local h = math.min(ap.Y + as.Y, bp.Y + bs.Y) - math.max(ap.Y, bp.Y)
	return if w > 0 and h > 0 then w * h else 0
end
function D.UI(opts)
	local label = (opts and opts.uiLabel) or ""
	local scr = screenSize()
	local blocks = hudBlocks()
	local bad = 0
	local function drawsSelf(x: Instance): boolean
		if not x:IsA("GuiObject") or not x.Visible then return false end
		if x.BackgroundTransparency < 0.95 then return true end
		if (x:IsA("ImageLabel") or x:IsA("ImageButton")) and x.Image ~= "" and x.ImageTransparency < 0.95 then return true end
		if (x:IsA("TextLabel") or x:IsA("TextButton")) and x.Text ~= "" and x.TextTransparency < 0.95 then return true end
		return false
	end
	local function rectOverlap(ap: Vector2, as: Vector2, bp: Vector2, bs: Vector2): number
		local w = math.min(ap.X + as.X, bp.X + bs.X) - math.max(ap.X, bp.X)
		local h = math.min(ap.Y + as.Y, bp.Y + bs.Y) - math.max(ap.Y, bp.Y)
		return if w > 0 and h > 0 then w * h else 0
	end
	-- (19 Dec calibration) judge a spill against what the other block really DRAWS: a see-through text label draws only
	-- its text (TextBounds, by alignment), not its whole box (a 250 px readout box drew "0 Reps 95 LB" in its right 145 px)
	local function drawnRects(o: GuiObject): { { Vector2 } }
		local rs = {}
		local list = o:GetDescendants()
		table.insert(list, o)
		for _, d in ipairs(list) do
			if not (d:IsA("GuiObject") and reallyVisible(d) and drawsSelf(d)) then continue end
			local p, sz = d.AbsolutePosition, d.AbsoluteSize
			if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.BackgroundTransparency >= 0.95 then
				local tb = d.TextBounds
				local x = if d.TextXAlignment == Enum.TextXAlignment.Right then p.X + sz.X - tb.X
					elseif d.TextXAlignment == Enum.TextXAlignment.Left then p.X else p.X + (sz.X - tb.X) / 2
				local y = if d.TextYAlignment == Enum.TextYAlignment.Bottom then p.Y + sz.Y - tb.Y
					elseif d.TextYAlignment == Enum.TextYAlignment.Top then p.Y else p.Y + (sz.Y - tb.Y) / 2
				p, sz = Vector2.new(x, y), tb
			end
			table.insert(rs, { p, sz })
		end
		return rs
	end
	-- (19 Dec calibration) OVERLAP too is judged by what both blocks DRAW (a see-through readout box is mostly air: the
	-- active-rep bar "overlapped" its empty left 140 px); rawOverlap replays the box maths
	local function drawnOverlap(a: GuiObject, b: GuiObject): number
		if opts and opts.rawOverlap then return overlapArea(a, b) end
		local best = 0
		for _, ra in ipairs(drawnRects(a)) do
			for _, rb in ipairs(drawnRects(b)) do best = math.max(best, rectOverlap(ra[1], ra[2], rb[1], rb[2])) end
		end
		return best
	end
	for i = 1, #blocks do
		for j = i + 1, #blocks do
			local a, b = blocks[i], blocks[j]
			if a:IsDescendantOf(b) or b:IsDescendantOf(a) then continue end
			local area = drawnOverlap(a, b)
			local small = math.min(a.AbsoluteSize.X * a.AbsoluteSize.Y, b.AbsoluteSize.X * b.AbsoluteSize.Y)
			if small > 0 and area / small > 0.06 then
				bad += 1
				out("FAIL", "OVERLAP", a:GetFullName(), "overlaps " .. b:GetFullName() .. " by " .. math.floor(area / small * 100) .. "% " .. label)
			end
		end
	end
	if bad == 0 then out("PASS", "OVERLAP", "PlayerGui", #blocks .. " HUD blocks, none overlap at " .. scr.X .. "x" .. scr.Y .. " " .. label) end
	-- (19 Dec, verifier) SPILL: a piece that draws OUTSIDE its own block is measured too (the tab row's PinRail bars drew
	-- across AUTO REP on a phone while the block boxes looked clean)
	local spills, texts = 0, 0
	for _, b in ipairs(blocks) do
		local bp, bs = b.AbsolutePosition, b.AbsoluteSize
		local list = b:GetDescendants()
		table.insert(list, b)
		for _, d in ipairs(list) do
			if not (d:IsA("GuiObject") and reallyVisible(d)) then continue end
			local dp, ds = d.AbsolutePosition, d.AbsoluteSize
			if d ~= b and drawsSelf(d) and (dp.X < bp.X - 4 or dp.Y < bp.Y - 4 or dp.X + ds.X > bp.X + bs.X + 4 or dp.Y + ds.Y > bp.Y + bs.Y + 4) then
				for _, o in ipairs(blocks) do
					if o == b or o:IsDescendantOf(b) or b:IsDescendantOf(o) then continue end
					local area = 0
					for _, r in ipairs(drawnRects(o)) do area = math.max(area, rectOverlap(dp, ds, r[1], r[2])) end
					if opts and opts.rawSpill then area = rectOverlap(dp, ds, o.AbsolutePosition, o.AbsoluteSize) end
					if area > 16 and area > 0.06 * math.min(ds.X * ds.Y, o.AbsoluteSize.X * o.AbsoluteSize.Y) then
						spills += 1
						out("FAIL", "SPILL", d:GetFullName(), "draws outside its block and over " .. o:GetFullName() .. " (" .. math.floor(area) .. " px) " .. label)
					end
				end
			end
			-- (19 Dec, verifier) TEXTFIT: fixed-size text that does not fit its box spills out of the button ("Working Set")
			if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text ~= "" and d.TextTransparency < 0.95 and not d.TextScaled
				and d.TextTruncate == Enum.TextTruncate.None and not d.TextFits and ds.X > 0 then
				texts += 1
				out("FAIL", "TEXTFIT", d:GetFullName(), "\"" .. string.sub(d.Text, 1, 30) .. "\" needs " .. math.floor(d.TextBounds.X) .. "x" .. math.floor(d.TextBounds.Y)
					.. " px, box " .. math.floor(ds.X) .. "x" .. math.floor(ds.Y) .. " " .. label)
			end
		end
	end
	if spills == 0 then out("PASS", "SPILL", "PlayerGui", "no piece draws outside its block over another " .. label) end
	if texts == 0 then out("PASS", "TEXTFIT", "PlayerGui", "every fixed-size text fits its box " .. label) end
	-- the centre while lifting (MachineHud on screen)
	local pg = Players.LocalPlayer.PlayerGui
	local hud = pg:FindFirstChild("MachineHud")
	local lifting = hud and hud:IsA("ScreenGui") and hud.Enabled and Players.LocalPlayer:GetAttribute("OnMachine") ~= false
	local onMachine = Players.LocalPlayer:GetAttribute("MachineId") or Players.LocalPlayer:GetAttribute("OnMachine")
	if not (lifting and onMachine) then
		out("SKIP", "CENTRE", "PlayerGui", "not lifting (get on a machine, then run with only = {\"ui\"}) " .. label)
		return
	end
	local hits = 0
	-- (19 Dec calibration) AbsolutePosition is measured below the top-bar inset for every ScreenGui (an IgnoreGuiInset
	-- gui's top is at -inset), while scr is the whole screen: add the inset to get screen y (was 58 px too high on a phone)
	local insetY = game:GetService("GuiService"):GetGuiInset().Y
	if opts and opts.rawCentre then insetY = 0 end
	-- (19 Dec calibration) the middle is that of the canvas the HUD draws on (MachineHud.Root): with TestPhoneSize the
	-- phone canvas is only the top part of a PC window, and judging the whole window put the phone's bottom row in the middle
	local ox, oy, sw, sh = 0, 0, scr.X, scr.Y
	local root = hud and hud:FindFirstChild("Root")
	if root and root:IsA("GuiObject") and not (opts and opts.rawCentre) then
		ox, oy, sw, sh = root.AbsolutePosition.X, root.AbsolutePosition.Y + insetY, root.AbsoluteSize.X, root.AbsoluteSize.Y
	end
	local cx0, cy0, cx1, cy1 = ox + sw * 0.25, oy + sh * 0.25, ox + sw * 0.75, oy + sh * 0.75
	for _, g in ipairs(blocks) do
		local p, s = g.AbsolutePosition + Vector2.new(0, insetY), g.AbsoluteSize
		-- (19 Dec, design call) the PUSH meter (RepFeel.Meter) is the rep's own feedback, beside the lifter and only while
		-- tapping: not HUD chrome. Exempt while it stays slim (at most 12% of the canvas width)
		if g.Name == "Meter" and g.Parent and g.Parent.Name == "RepFeel" and s.X <= 0.12 * sw then continue end
		local w = math.min(p.X + s.X, cx1) - math.max(p.X, cx0)
		local h = math.min(p.Y + s.Y, cy1) - math.max(p.Y, cy0)
		-- (19 Dec calibration) a block's frame box can be wider than what it draws (right-aligned words): only more than 1.5%
		-- of the middle area counts
		if w > 8 and h > 8 and w * h > 0.015 * (cx1 - cx0) * (cy1 - cy0) then
			hits += 1
			out("FAIL", "CENTRE", g:GetFullName(), "covers " .. math.floor(w) .. "x" .. math.floor(h) .. " px of the middle 50% " .. label)
		end
	end
	if hits == 0 then out("PASS", "CENTRE", "PlayerGui", "the middle 50% is clear while lifting " .. label) end
end

------------------------------------------------------------------------
-- guide: the last chevron points into its target
------------------------------------------------------------------------
function D.Guide(opts)
	local cam = Workspace.CurrentCamera
	local folder = cam and cam:FindFirstChild("GuidePath")
	local outline = nil
	for _, d in ipairs(Workspace:GetDescendants()) do
		if d:IsA("Highlight") and d.Name == "GuideOutline" and d.Enabled then outline = d break end
	end
	if not outline then
		for _, d in ipairs(Players.LocalPlayer.PlayerGui:GetDescendants()) do
			if d:IsA("Highlight") and d.Name == "GuideOutline" and d.Enabled then outline = d break end
		end
	end
	if not folder then out("SKIP", "GUIDE", "Camera", "no guide path showing") return end
	local bars = {}
	for _, p in ipairs(folder:GetChildren()) do
		if p:IsA("BasePart") and p.Name == "Arrow" and p.Transparency < 0.99 then table.insert(bars, p) end
	end
	local target = outline and outline.Adornee
	if not target then out("SKIP", "GUIDE", folder:GetFullName(), #bars .. " arrow bars visible, no outlined target") return end
	local tpos = if target:IsA("Model") then target:GetBoundingBox().Position else (target :: BasePart).Position
	-- (19 Dec, tutorial-audit) within 6 studs of the target the trail hides and only the outline stays (GuidePath GOAL_NEAR)
	local root = Players.LocalPlayer.Character and Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	if root and ((root.Position - tpos) * Vector3.new(1, 0, 1)).Magnitude < 5.5 then
		out(if #bars == 0 then "PASS" else "FAIL", "GUIDE", target:GetFullName(),
			#bars .. " arrow bars visible with the player " .. r2(((root.Position - tpos) * Vector3.new(1, 0, 1)).Magnitude) .. " studs from the target (want 0 within 6)")
		return
	end
	if #bars < 2 then out("SKIP", "GUIDE", folder:GetFullName(), #bars .. " arrow bars visible") return end
	-- (19 Dec calibration) pair the bars into chevrons by their TIPS: the two bars of one chevron meet at an end; chevrons
	-- along a path sit closer than a bar's length, so pairing by centre distance mixed two chevrons
	local function ends(p: BasePart) return { p.CFrame:PointToWorldSpace(Vector3.new(0, 0, p.Size.Z / 2)), p.CFrame:PointToWorldSpace(Vector3.new(0, 0, -p.Size.Z / 2)) } end
	local cands = {}
	for i = 1, #bars do
		for j = i + 1, #bars do
			local ea, eb = ends(bars[i]), ends(bars[j])
			local tip, td = nil, math.huge
			for _, x in ipairs(ea) do for _, y in ipairs(eb) do local d = (x - y).Magnitude if d < td then tip, td = (x + y) / 2, d end end end
			if td < 0.35 then table.insert(cands, { a = bars[i], b = bars[j], tip = tip, d = td }) end
		end
	end
	table.sort(cands, function(x, y) return x.d < y.d end)
	local used, chevrons = {}, {}
	for _, c in ipairs(cands) do
		if not used[c.a] and not used[c.b] then
			used[c.a], used[c.b] = true, true
			local centre = (c.a.Position + c.b.Position) / 2
			table.insert(chevrons, { centre = centre, dir = (c.tip - centre) * Vector3.new(1, 0, 1) })
		end
	end
	if #chevrons == 0 then out("SKIP", "GUIDE", folder:GetFullName(), "no chevrons") return end
	-- the LAST chevron: no other chevron ahead of it (within 3 studs, inside 60 deg of where it points); a path can curve,
	-- so the one nearest the target is not always the last (19 Dec calibration); ties: the one nearest the target
	local function successor(c): boolean
		for _, o in ipairs(chevrons) do
			local v = (o.centre - c.centre) * Vector3.new(1, 0, 1)
			if o ~= c and v.Magnitude < 3 and c.dir.Magnitude > 1e-3 and v.Unit:Dot(c.dir.Unit) > 0.5 then return true end
		end
		return false
	end
	local ends = {}
	for _, c in ipairs(chevrons) do if not successor(c) then table.insert(ends, c) end end
	if #ends == 0 then ends = chevrons end
	table.sort(ends, function(x, y) return ((x.centre - tpos) * Vector3.new(1, 0, 1)).Magnitude < ((y.centre - tpos) * Vector3.new(1, 0, 1)).Magnitude end)
	local last = ends[1]
	local to = (tpos - last.centre) * Vector3.new(1, 0, 1)
	local cos = if last.dir.Magnitude > 1e-3 and to.Magnitude > 1e-3 then last.dir.Unit:Dot(to.Unit) else -1
	local deg = math.deg(math.acos(math.clamp(cos, -1, 1)))
	out(if deg <= 50 then "PASS" else "FAIL", "GUIDE", target:GetFullName(),
		"last arrow points " .. math.floor(deg) .. " deg off its target (max 50), " .. r2(to.Magnitude) .. " studs away")
end

------------------------------------------------------------------------
-- (18 Dec owner reports, added 19 Dec) six more
------------------------------------------------------------------------
-- HEADLESS (18 Dec "headless after using a machine"): every visible body shows its head (run again after leaving a machine)
function D.Headless(opts)
	for _, m in ipairs(bodies()) do
		local up = m:FindFirstChild("UpperTorso")
		if not shown(up) then continue end
		local head = headOf(m)
		local ok = shown(head)
		out(if ok then "PASS" else "FAIL", "HEADLESS", m:GetFullName() .. ".Head",
			if head then "Transparency " .. r2((head :: BasePart).Transparency) .. ", local " .. r2((head :: BasePart).LocalTransparencyModifier) else "no Head")
	end
end
-- TRAINER (18 Dec "trainer goes invisible"): a trainer within 60 studs of the player shows at least half its body
function D.Trainer(opts)
	-- (21 Dec calibration) on a machine your trainer hides whole on purpose (owner chose MOCK C, 9 Dec: TrainerCameraFade)
	if Players.LocalPlayer:GetAttribute("OnMachine") == true then
		out("SKIP", "TRAINER", "workspace.LocalTrainers", "hidden while you lift, by design (MOCK C, 9 Dec); run again off the machine")
		return
	end
	local f = Workspace:FindFirstChild("LocalTrainers")
	local char = Players.LocalPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local n = 0
	for _, m in ipairs(if f then f:GetChildren() else {}) do
		if not m:IsA("Model") then continue end
		local parts, seen = 0, 0
		for _, p in ipairs(m:GetDescendants()) do
			if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" and p.Size.Magnitude > 0.3 then
				parts += 1
				if p.Transparency < 0.9 and p.LocalTransparencyModifier < 0.9 then seen += 1 end
			end
		end
		local dist = if root then (m:GetPivot().Position - root.Position).Magnitude else 0
		if dist > 60 or parts == 0 then continue end
		n += 1
		out(if seen >= parts / 2 then "PASS" else "FAIL", "TRAINER", m:GetFullName(), seen .. " of " .. parts .. " parts visible, " .. math.floor(dist) .. " studs away")
	end
	if n == 0 then out("SKIP", "TRAINER", "workspace.LocalTrainers", "no trainer within 60 studs") end
end
-- CHEST (18 Dec "chest doesn't grow after lots of chest training"): D.ChestSnapshot() before, raise the chest EXP (server:
-- GymArcDoctor.SetMuscle("Chest", ...)), then D.Chest(): the upper torso must be visibly bigger (width or depth +3%)
function D.ChestSnapshot()
	local up = Players.LocalPlayer.Character and Players.LocalPlayer.Character:FindFirstChild("UpperTorso")
	if up then Players.LocalPlayer:SetAttribute("DoctorChest", (up :: BasePart).Size) end
	return up and tostring((up :: BasePart).Size)
end
function D.Chest(opts)
	local before = Players.LocalPlayer:GetAttribute("DoctorChest")
	local up = Players.LocalPlayer.Character and Players.LocalPlayer.Character:FindFirstChild("UpperTorso")
	if typeof(before) ~= "Vector3" or not up then out("SKIP", "CHEST", "LocalPlayer", "no snapshot (D.ChestSnapshot first)") return end
	local now = (up :: BasePart).Size
	local grew = math.max(now.X / before.X, now.Z / before.Z)
	out(if grew >= 1.03 then "PASS" else "FAIL", "CHEST", up:GetFullName(),
		"width x" .. string.format("%.3f", now.X / before.X) .. ", depth x" .. string.format("%.3f", now.Z / before.Z) .. " after chest training (want +3%)")
	Players.LocalPlayer:SetAttribute("DoctorChest", nil)
end
-- STAMINA (18 Dec "stamina refills during a heavy rep"): while lifting (AutoLiftOn), stamina never goes UP between two reps
-- of one set (a rise with a rep drop less than 1.5 s before AND after it). opts.seconds of sampling (default 12)
function D.Stamina(opts)
	local remote = ReplicatedStorage.Remotes:FindFirstChild("GetData")
	if not remote then out("SKIP", "STAMINA", "Remotes", "no GetData") return end
	local samples = {}
	local t0 = os.clock()
	while os.clock() - t0 < ((opts and opts.seconds) or 12) do
		local ok, data = pcall(function() return remote:InvokeServer() end)
		if ok and type(data) == "table" and type(data.stamina) == "number" then table.insert(samples, { t = os.clock(), v = data.stamina }) end
		task.wait(0.2)
	end
	local drops, rises = {}, {}
	for i = 2, #samples do
		local d = samples[i].v - samples[i - 1].v
		if d < -0.01 then table.insert(drops, samples[i].t) elseif d > 0.01 then table.insert(rises, { t = samples[i].t, d = d }) end
	end
	if #drops < 2 then out("SKIP", "STAMINA", "LocalPlayer", "no reps seen (" .. #samples .. " samples): get on a machine with AutoLiftOn") return end
	local bad = 0
	for _, r in ipairs(rises) do
		local before, after = false, false
		for _, t in ipairs(drops) do
			if t < r.t and r.t - t < 1.5 then before = true end
			if t > r.t and t - r.t < 1.5 then after = true end
		end
		if before and after then bad += 1 end
	end
	out(if bad == 0 then "PASS" else "FAIL", "STAMINA", "data.stamina",
		#drops .. " rep drops, " .. #rises .. " rises, " .. bad .. " rise(s) in the middle of a set")
end
-- MACHINES (25 Dec, verifier: on 1 of 7 starts 76 of 119 machines were dead on the player's screen: hands off the bar, no
-- rep shown, while the server counted): every free machine must answer to MachineClient. Its bar is lifted 2 studs through
-- PlateLift for 3 frames, on this screen only, then put back. Only a machine MachineClient has set up moves its bar.
function D.Machines()
	local cfg = require(ReplicatedStorage.Shared.Config.Machines)
	local asked, skipped, dead = {}, 0, {}
	local all = game:GetService("CollectionService"):GetTagged("Machine")
	for _, m in ipairs(all) do
		local id = m:GetAttribute("MachineId")
		local def = cfg.ById[id]
		local bar = m:FindFirstChild(def and def.load or "Bar")
		local occupant = m:FindFirstChild("Occupant")
		-- (the stone and the keg are fitted by hand: the lift would put them at the wrong height)
		if not bar or not bar:IsA("BasePart") or m:GetAttribute("UserId") or (occupant and occupant.Value) or id == "AtlasStone" or id == "KegToss" then skipped += 1 continue end
		table.insert(asked, { m = m, bar = bar, was = m:GetAttribute("PlateLift"), at = bar.Position })
	end
	for _, a in ipairs(asked) do a.m:SetAttribute("PlateLift", (a.was or 0) + 2) end
	for _ = 1, 3 do task.wait() end
	for _, a in ipairs(asked) do
		-- (somebody got on in these 3 frames: the bar is in their hands now, no answer)
		local occupant = a.m:FindFirstChild("Occupant")
		if a.m:GetAttribute("UserId") or (occupant and occupant.Value) then skipped += 1
		elseif (a.bar.Position - a.at).Magnitude < 1 then table.insert(dead, a.m.Name .. "@" .. math.floor(a.at.X) .. "," .. math.floor(a.at.Z)) end
		a.m:SetAttribute("PlateLift", a.was)
	end
	for _ = 1, 3 do task.wait() end
	local rescued = Players.LocalPlayer:GetAttribute("MachinesRescued")
	local text = string.format("%d of %d answer, %d dead, %d busy or not askable%s", #all - skipped - #dead, #all, #dead, skipped,
		if rescued then ", rescued " .. tostring(rescued) else "")
	if #all < 100 then out("SKIP", "MACHINES", "Machine tag", "only " .. #all .. " here yet (press PLAY and wait 5 s): " .. text) if #dead == 0 then return end end
	out(if #dead == 0 then "PASS" else "FAIL", "MACHINES", "MachineClient", text .. (if #dead > 0 then ": " .. table.concat(dead, " ") else ""))
end
-- GRIPS (22 Dec, verifier: "leg press fists 1.43 studs from the handles at stage 6, 2.07 at stage 25"): on a machine with
-- handles both fists stay within 0.3 studs of a handle's middle line for the whole rep. Get on a machine first;
-- opts.seconds of sampling (default 2, the worst sample counts), opts.machine = the model (default: the nearest one).
local GRIP_MAX = 0.3
-- (22 Dec) machines whose handhold has its own part name; on a weight-stack machine "Bar" is the selector pin, never a handhold
local GRIP_NAME = { LegCurl = "HandleBar", CalfRaise = "Arm" }
local function gripParts(model: Model): { BasePart }
	local list = {}
	local own = GRIP_NAME[model:GetAttribute("MachineId")]
	if own then
		for _, x in ipairs(model:GetChildren()) do if x.Name == own and x:IsA("BasePart") then table.insert(list, x) end end
		return list
	end
	local stack = model:GetAttribute("Stack")
	for _, x in ipairs(model:GetDescendants()) do
		if x:IsA("BasePart") and x.Transparency < 0.95 then
			local holder = x:FindFirstAncestorWhichIsA("Model")
			local named = x.Name == "Grip" or x.Name == "Handle" or (x.Name == "Bar" and not stack) or x.Name == "HangBar" or x.Name == "HandleGrip"
			local inHandle = holder and holder ~= model and (holder.Name == "HandleR" or holder.Name == "HandleL" or holder.Name == "HandleBoth")
			if named or (inHandle and not (holder :: Model):FindFirstChild("HandleGrip", true)) then table.insert(list, x) end
		end
	end
	return list
end
local function axisDistance(p: Vector3, part: BasePart): number -- from a point to the middle line of the part's longest side
	local s, cf = part.Size, part.CFrame
	local axis, half = cf.XVector, s.X / 2
	if s.Y > s.X and s.Y >= s.Z then axis, half = cf.YVector, s.Y / 2 elseif s.Z > s.X and s.Z > s.Y then axis, half = cf.ZVector, s.Z / 2 end
	return distToSegment(p, part.Position - axis * half, part.Position + axis * half)
end
function D.Grips(opts)
	local me = Players.LocalPlayer
	local char = me.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root or not me:GetAttribute("OnMachine") then out("SKIP", "GRIPS", "LocalPlayer", "not on a machine") return end
	local model, near = opts and opts.machine, math.huge
	if not model then
		for _, m in ipairs(CollectionService:GetTagged("Machine")) do
			if m:IsA("Model") and m:IsDescendantOf(Workspace) then
				local d = (m:GetPivot().Position - (root :: BasePart).Position).Magnitude
				if d < near then model, near = m, d end
			end
		end
	end
	local parts = model and gripParts(model) or {}
	if #parts == 0 then out("SKIP", "GRIPS", model and model.Name or "?", "no handles on this machine") return end
	local worst, t0 = { Left = 0, Right = 0 }, os.clock()
	repeat
		for side in pairs(worst) do
			local hand = (char :: Model):FindFirstChild(side .. "Hand")
			local best = math.huge
			for _, p in ipairs(parts) do if hand and p.Parent then best = math.min(best, axisDistance((hand :: BasePart).Position, p)) end end
			worst[side] = math.max(worst[side], best)
		end
		game:GetService("RunService").RenderStepped:Wait()
	until os.clock() - t0 > ((opts and opts.seconds) or 2)
	out(if math.max(worst.Left, worst.Right) <= GRIP_MAX then "PASS" else "FAIL", "GRIPS", model.Name,
		"worst fist to grip: left " .. r2(worst.Left) .. ", right " .. r2(worst.Right) .. " studs (max " .. GRIP_MAX .. ")")
end
-- PREPLAY (18 Dec "tutorial starts before Play is pressed"): before PLAY (MenuPlayed) on a menu join, no tutorial line and
-- no guide path are showing. Run right after join, before pressing PLAY.
function D.PrePlay(opts)
	local p = Players.LocalPlayer
	if p:GetAttribute("MenuPlayed") == true then out("SKIP", "PREPLAY", "LocalPlayer", "PLAY already pressed (run it at join)") return end
	local tut = p.PlayerGui:FindFirstChild("Tutorial")
	local line = tut and tut:FindFirstChild("CoachLine", true)
	local tutOn = tut ~= nil and tut.Enabled and line ~= nil and reallyVisible(line :: GuiObject)
	local cam = Workspace.CurrentCamera
	local path = cam and cam:FindFirstChild("GuidePath")
	local arrows = 0
	if path then for _, a in ipairs(path:GetChildren()) do if a.Name == "Arrow" and (a :: BasePart).Transparency < 0.99 then arrows += 1 end end end
	out(if not tutOn and arrows == 0 then "PASS" else "FAIL", "PREPLAY", "PlayerGui.Tutorial",
		"before PLAY: tutorial line " .. (if tutOn then "SHOWING" else "hidden") .. ", " .. arrows .. " guide arrows")
end
-- BOSSES (18 Dec "beaten bosses vanish / bosses not visible from afar"): every story boss is in workspace.NPCs and its body
-- is drawn on this client at any distance (NpcCullingClient never hides a boss)
function D.Bosses(opts)
	local Story = require(ReplicatedStorage.Shared.Config.Story)
	local npcs = Workspace:FindFirstChild("NPCs")
	local char = Players.LocalPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	for _, b in ipairs(Story.Bullies) do
		local m = npcs and npcs:FindFirstChild(b.id)
		if not m then out("FAIL", "BOSSES", "workspace.NPCs." .. b.id, "missing on this client") continue end
		local up = m:FindFirstChild("UpperTorso") or m:FindFirstChild("Torso")
		local dist = if root then math.floor((m:GetPivot().Position - root.Position).Magnitude) else -1
		out(if shown(up) then "PASS" else "FAIL", "BOSSES", m:GetFullName(),
			"body " .. (if shown(up) then "drawn" else "HIDDEN") .. " at " .. dist .. " studs")
		-- BOSSLABEL (18 Dec "even when i have growth spurt 1, it says locked but i press f and i can arm wrestle with him"):
		-- his ARM WRESTLE prompt says "Locked ..." exactly when the server's rule (Story.NeedMet) says no; run at GS0 and GS1
		local bp = m:FindFirstChild("BossPrompt", true)
		local d = require(ReplicatedStorage.Shared.ClientData).Get()
		if bp and bp:IsA("ProximityPrompt") and type(d) == "table" then
			local open = Story.Beaten(d, b.id) or Story.NeedMet(d, b)
			local saysLocked = string.sub(bp.ActionText, 1, 6) == "Locked"
			out(if saysLocked ~= open then "PASS" else "FAIL", "BOSSLABEL", bp:GetFullName(),
				"\"" .. bp.ActionText .. "\" while the server rule says " .. (if open then "OPEN" else "locked")
					.. " (GS " .. tostring(d.growthSpurts) .. ")")
		end
	end
end

------------------------------------------------------------------------
-- LIGHTING (16-17 Dec owner reports; run standing inside the main hall)
function D.Lighting(_opts)
	local Lighting = game:GetService("Lighting")
	local inside = Lighting:GetAttribute("GymInside")
	-- (23 Dec) the west wing has no GymInside, and that SKIP hid the dead lamps at the flat benches: use the building's footprint
	local rp = Players.LocalPlayer.Character and Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	if inside == nil and rp then
		local p = rp.Position
		if p.X > -176 and p.X < 156 and p.Z > -127 and p.Z < 19 and p.Y > -14 and p.Y < 36 then inside = "the west wing" end
	end
	if inside == nil then out("SKIP", "GYMLIGHTS", "Lighting", "not inside a gym (stand in the main hall)") return end
	local parts = { { "Gym", "StarterGym" }, { "ProGym" }, { "Town", "MembersGym" }, { "Town", "VipGym" } }
	for _, path in ipairs(parts) do
		local node = Workspace
		for _, n in ipairs(path) do node = node and node:FindFirstChild(n) end
		if not node then out("SKIP", "GYMLIGHTS", table.concat(path, "."), "not streamed in") continue end
		local total, on = 0, 0
		for _, d in ipairs(node:GetDescendants()) do
			if d:IsA("Light") and not d:GetAttribute("AccentCut17Dec") and not d:GetAttribute("MergedInto")
				and not (d.Parent and d.Parent.Parent and string.find(d.Parent.Parent.Name, "^FillLights")) then
				total += 1
				if d.Enabled and d.Range > 0 then on += 1 end -- (23 Dec: Range 0 = dead lamp, LightAreaClient)
			end
		end
		if total == 0 then out("SKIP", "GYMLIGHTS", node:GetFullName(), "no lamps") continue end
		out(if on / total >= 0.5 then "PASS" else "FAIL", "GYMLIGHTS", node:GetFullName(),
			on .. "/" .. total .. " lamps on while inside " .. tostring(inside) .. " (min 50%)")
	end
	local a = Lighting.Ambient
	local m = math.max(a.R, a.G, a.B)
	out(if m >= 0.85 then "PASS" else "FAIL", "FILL", "Lighting.Ambient",
		"fill " .. r2(m) .. " (min 0.85; was 0.69 on 16 Dec when far floors went dark), exposure " .. r2(Lighting.ExposureCompensation))
end

------------------------------------------------------------------------
-- OFFLINE (money v4231, 16 Dec: offline coins removed): no player-facing text says "offline" (PlayerGui + world signs)
function D.Offline(_opts)
	local hits = 0
	local function scan(root: Instance)
		for _, t in ipairs(root:GetDescendants()) do
			if (t:IsA("TextLabel") or t:IsA("TextButton") or t:IsA("TextBox")) and string.find(string.lower(t.Text), "offline", 1, true) then
				hits += 1
				out("FAIL", "OFFLINE", t:GetFullName(), "text: " .. string.sub(t.Text, 1, 60))
			end
		end
	end
	scan(Players.LocalPlayer.PlayerGui)
	scan(Workspace)
	if hits == 0 then out("PASS", "OFFLINE", "PlayerGui + Workspace", "no \"offline\" text") end
end

------------------------------------------------------------------------
-- REVEAL (19 Dec, money session's Play test: after a new Rare/Epic trainer's cutscene the TrainerRoll Flash stayed at
-- 0.05 and the screen washed out white; cause: GuiGuard's ease-in faded the reveal screen's frames TO their mid-flash value)
-- Run once a reveal's animation is over (its card is up, or it's closed). A screen effect that is still on is a FAIL:
--   * a Frame named Flash in an enabled screen that is not fully clear and not moving (sampled twice, 0.6 s apart)
--   * once TrainerRoll / AuraRollReveal are closed: no RollBlur / RollZoomBlur / Roll* effect left in Lighting
--   * no ColorCorrection or Blur differs from the base taken with D.RevealBase() (call it before the roll)
local revealBase = nil
local function effectState(e: Instance): string
	if e:IsA("BlurEffect") then return string.format("blur %s %.1f", tostring(e.Enabled), e.Size) end
	if e:IsA("ColorCorrectionEffect") then
		return string.format("cc %s b%.2f c%.2f s%.2f %s", tostring(e.Enabled), e.Brightness, e.Contrast, e.Saturation, e.TintColor:ToHex())
	end
	return nil
end
function D.RevealBase()
	revealBase = {}
	for _, e in ipairs(game:GetService("Lighting"):GetChildren()) do
		local s = effectState(e)
		if s then revealBase[e] = s end
	end
	return "base taken: " .. (function() local n = 0 for _ in pairs(revealBase) do n += 1 end return n end)() .. " effects"
end
function D.Reveal(_opts)
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	local Lighting = game:GetService("Lighting")
	local flashes = {}
	for _, gui in ipairs(playerGui:GetChildren()) do
		if gui:IsA("ScreenGui") and gui.Enabled then
			for _, f in ipairs(gui:GetDescendants()) do
				if f.Name == "Flash" and f:IsA("Frame") and shown(f) then table.insert(flashes, { f = f, a = f.BackgroundTransparency }) end
			end
		end
	end
	task.wait(0.6)
	local any = false
	for _, x in ipairs(flashes) do
		local b = x.f.BackgroundTransparency
		if b < 0.999 and math.abs(b - x.a) < 0.001 then
			any = true
			out("FAIL", "REVEAL", x.f:GetFullName(), "flash stuck at " .. r2(b) .. " (screen washed out; must end at 1)")
		end
	end
	if not any then out("PASS", "REVEAL", "Flash frames", #flashes .. " shown, none stuck under 1") end
	local open = false
	for _, name in ipairs({ "TrainerRoll", "AuraRollReveal" }) do
		local g = playerGui:FindFirstChild(name)
		if g and g:IsA("ScreenGui") and g.Enabled then open = true end
	end
	if open then
		out("SKIP", "REVEALFX", "Lighting", "a reveal is still open (close it, then run again)")
	else
		local left = {}
		for _, e in ipairs(Lighting:GetChildren()) do
			if string.sub(e.Name, 1, 4) == "Roll" then table.insert(left, e.Name) end
		end
		out(if #left == 0 then "PASS" else "FAIL", "REVEALFX", "Lighting",
			if #left == 0 then "no roll blur / effect left" else "left on after the reveal closed: " .. table.concat(left, ", "))
		if revealBase then
			local diff = {}
			for _, e in ipairs(Lighting:GetChildren()) do
				local s = effectState(e)
				if s and revealBase[e] ~= s and not (e:IsA("BlurEffect") and (not e.Enabled or e.Size == 0) and revealBase[e] == nil) then
					table.insert(diff, e.Name .. " (" .. s .. ", base " .. tostring(revealBase[e]) .. ")")
				end
			end
			out(if #diff == 0 then "PASS" else "FAIL", "REVEALBASE", "Lighting",
				if #diff == 0 then "colour correction and blur back to base" else table.concat(diff, "; "))
		else
			out("SKIP", "REVEALBASE", "Lighting", "no base: call D.RevealBase() before the roll")
		end
	end
end

------------------------------------------------------------------------
-- PREVIEW (19 Dec, money session v4515 Play: the limited-offer preview head has no face; the arms hold a flex pose while
-- the R15 hands stay low, so arm and hand come apart). Run with the Limited shop OPEN (LimitedShop.Open("NorthStar")):
-- judges workspace.LimitedPreviewBooth.PreviewBody; with the shop shut it judges the stand Mannequin the preview clones.
--   FACE     the head has a face (a Decal, a SurfaceAppearance or a face texture on a MeshPart head)
--   ARMPOSE  each hand sits on its wrist: the LowerArm's wrist point and the Hand's wrist point within 0.15 studs, and
--            every extra piece hung on an arm (a muscle shell) stays inside its arm part's box + 0.5 studs
------------------------------------------------------------------------
function D.Preview(opts)
	local booth = Workspace:FindFirstChild("LimitedPreviewBooth")
	local body = booth and booth:FindFirstChild("PreviewBody", true)
	if not body then
		local gym = Workspace:FindFirstChild("Gym")
		local st = gym and gym:FindFirstChild("NorthStarStand")
		body = st and st:FindFirstChild("Mannequin")
	end
	if not (body and body:IsA("Model")) then out("SKIP", "PREVIEW", "(none)", "no PreviewBody and no stand Mannequin") return end
	local path = body:GetFullName()
	local head = body:FindFirstChild("Head")
	if head and head:IsA("BasePart") then
		local face = head:FindFirstChildOfClass("Decal") or head:FindFirstChildOfClass("SurfaceAppearance")
		local tex = head:IsA("MeshPart") and head.TextureID ~= ""
		out(if face or tex then "PASS" else "FAIL", "FACE", head:GetFullName(), if face then (face.ClassName .. " " .. face.Name) elseif tex then "face texture" else "no Decal, SurfaceAppearance or texture")
	else
		out("FAIL", "FACE", path, "no Head")
	end
	for _, s in ipairs({ "Left", "Right" }) do
		local arm, hand = body:FindFirstChild(s .. "LowerArm"), body:FindFirstChild(s .. "Hand")
		local wrist = hand and hand:FindFirstChild(s .. "Wrist")
		if arm and hand and wrist and wrist:IsA("Motor6D") and wrist.Part0 == arm then
			local a = (arm.CFrame * wrist.C0 * wrist.Transform).Position
			local b = (hand.CFrame * wrist.C1).Position
			local gap = (a - b).Magnitude
			out(if gap <= 0.15 then "PASS" else "FAIL", "ARMPOSE", hand:GetFullName(), "hand off its wrist by " .. r2(gap))
		else
			out("FAIL", "ARMPOSE", path .. "." .. s .. "Hand", "no Wrist joint from the LowerArm")
		end
		for _, partName in ipairs({ s .. "UpperArm", s .. "LowerArm" }) do
			local p = body:FindFirstChild(partName)
			if p and p:IsA("BasePart") then
				for _, d in ipairs(body:GetDescendants()) do
					if d:IsA("BasePart") and d.Parent ~= body and d.Transparency < 0.99 and string.find(d.Name, partName, 1, true) then
						local rel = p.CFrame:PointToObjectSpace(d.Position)
						local h = p.Size / 2 + Vector3.one * 0.5
						local inside = math.abs(rel.X) <= h.X and math.abs(rel.Y) <= h.Y and math.abs(rel.Z) <= h.Z
						out(if inside then "PASS" else "FAIL", "ARMPOSE", d:GetFullName(), "shell centre " .. r2(rel.Magnitude) .. " from " .. partName)
					end
				end
			end
		end
	end
end

------------------------------------------------------------------------
-- (21 Dec, body-limbs) NPCSTAGE: every NPC with a look (MuscleG) wears its stage body. StageBodyClient's NPC loop died on a
-- "Script timeout" (v4536 Play) and every NPC stayed the plain stock body. PASS = the UpperTorso mesh is a BodyStagesR15 mesh
-- within one mesh tier of the stage its look asks for; SKIP = the look asks for a stage whose mesh is the stock one (<= GS2)
------------------------------------------------------------------------
local function npcHolders(): { Instance }
	local town = Workspace:FindFirstChild("Town")
	local list = { Workspace:FindFirstChild("NPCs"), Workspace:FindFirstChild("LocalTrainers"), Workspace:FindFirstChild("HallStatues"),
		town and town:FindFirstChild("Runway") and town.Runway:FindFirstChild("JudgesTable"), town and town:FindFirstChild("PumpShop") }
	local out_ = {}
	for _, f in pairs(list) do if f then table.insert(out_, f) end end
	return out_
end
local function wantStage(m: Model): number?
	local ok, MuscleRig = pcall(require, ReplicatedStorage.Shared.MuscleRig)
	local okC, Muscles = pcall(require, ReplicatedStorage.Shared.Config.Muscles)
	if not (ok and okC and Muscles.LookCurve) then return nil end
	local looks = MuscleRig.Decode(m:GetAttribute("MuscleG"))
	local sum, n = 0, 0
	for _, v in pairs(looks) do sum += math.clamp(v, 0, 1) n += 1 end
	if n == 0 then return nil end
	local pts = Muscles.LookCurve
	local look = math.clamp(sum / n, pts[1][2], pts[#pts][2])
	for i = 2, #pts do
		local a, b = pts[i - 1], pts[i]
		if look <= b[2] then return a[1] + (b[1] - a[1]) * (look - a[2]) / math.max(b[2] - a[2], 1e-6) end
	end
	return pts[#pts][1]
end
function D.NpcStage(_opts)
	local stages = meshStages()
	for _, f in ipairs(npcHolders()) do
		for _, m in ipairs(f:GetChildren()) do
			if not (m:IsA("Model") and m:GetAttribute("MuscleG") and m:FindFirstChildOfClass("Humanoid")) then continue end
			local ut = m:FindFirstChild("UpperTorso")
			if not (ut and ut:IsA("MeshPart")) then continue end
			local want = wantStage(m)
			if not want then out("SKIP", "NPCSTAGE", m:GetFullName(), "look unreadable") continue end
			local g = math.floor(want + 0.5)
			local got = stages[ut.MeshId]
			if got and math.abs(tierOf(got) - tierOf(g)) <= 1 then
				out("PASS", "NPCSTAGE", m:GetFullName(), "wants GS" .. g .. ", wears GS" .. got)
			elseif g <= 2 then
				out("SKIP", "NPCSTAGE", m:GetFullName(), "wants GS" .. g .. " (stock mesh)")
			else
				out("FAIL", "NPCSTAGE", m:GetFullName(), "wants GS" .. g .. ", wears " .. (if got then "GS" .. got else "the plain stock body") .. " (StageBodyClient did not dress it)")
			end
		end
	end
end

------------------------------------------------------------------------
-- (23 Dec, gui-modern) FIRSTVIEW: a new player's first view after PLAY sat inside the Incline Bench's plates. The line from
-- the camera to your head must be free of visible machine parts (shapes tested here: the plates have CanQuery off). Run it
-- about 5 s after PLAY, before you walk or turn the camera.
function D.FirstView()
	local player = game:GetService("Players").LocalPlayer
	local character = player and player.Character
	local head = character and character:FindFirstChild("Head")
	if not head or player:GetAttribute("MenuPlayed") ~= true then out("SKIP", "FIRSTVIEW", "Camera", "press PLAY first") return end
	local from = workspace.CurrentCamera.CFrame.Position
	local line = head.Position - from
	for _, model in ipairs(game:GetService("CollectionService"):GetTagged("Machine")) do
		if model:IsDescendantOf(workspace) and (model:GetPivot().Position - from).Magnitude < 40 then
			for _, part in ipairs(model:GetDescendants()) do
				if part:IsA("BasePart") and part.Transparency < 0.5 and part.LocalTransparencyModifier < 0.5 then
					local half = part.Size / 2 + Vector3.one * 0.1
					for t = 0, line.Magnitude - 2, 0.4 do
						local at = part.CFrame:PointToObjectSpace(from + line.Unit * t)
						if math.abs(at.X) < half.X and math.abs(at.Y) < half.Y and math.abs(at.Z) < half.Z then
							out("FAIL", "FIRSTVIEW", part:GetFullName(), "blocks your view " .. string.format("%.1f", t) .. " studs from the camera")
							return
						end
					end
				end
			end
		end
	end
	out("PASS", "FIRSTVIEW", "Camera", "nothing between the camera and you")
end

-- (23 Dec, verifier: a 715 LB record while Coach Dex talked showed nothing; Zazz's line drew over the banner) RECORD: every
-- record lights the plates within 1 s and gets its banner within 12 s, and the banner is never up together with a story
-- line. Watches opts.seconds (default 20) of real or fired RepResults; records under 20 s after a shown banner don't count, and a newer
-- record while one still waits for its banner takes its place: the banner must show the newest weight.
function D.Record(opts)
	local gui = Players.LocalPlayer.PlayerGui
	local banner = gui.MachineHud.Root.PersonalRecord
	local cap = gui:FindFirstChild("StoryCaption")
	local panel = cap and cap:FindFirstChild("Panel", true)
	local afford = gui:FindFirstChild("PumpShopAfford")
	local affordButton = afford and afford:FindFirstChild("Afford", true)
	local repLine = gui:FindFirstChild("TopLine", true)
	local records, lastShown, both, covered, lined, wasUp = {}, banner:GetAttribute("ShownAt") or -math.huge, 0, 0, 0, banner.Visible
	local lineSeen = false
	local c1 = ReplicatedStorage.Remotes.RepResult.OnClientEvent:Connect(function(r)
		if type(r) == "table" and r.pr and os.clock() - lastShown >= 20 then
			local last = records[#records]
			if last and not last.banner and os.clock() - last.t < 10 then last.text = tostring(r.pr) else table.insert(records, { t = os.clock(), text = tostring(r.pr) }) end
		end
	end)
	local c2 = Workspace.DescendantAdded:Connect(function(x)
		if x.Name == "HotRim" then for _, r in ipairs(records) do r.rim = r.rim or os.clock() - r.t end end
	end)
	local t0 = os.clock()
	while os.clock() - t0 < ((opts and opts.seconds) or 20) do
		if banner.Visible and not wasUp then
			lastShown = os.clock()
			local words = ""
			for _, x in ipairs(banner:GetDescendants()) do if x:IsA("TextLabel") then words ..= " " .. x.Text end end
			for _, r in ipairs(records) do
				if not r.banner then r.banner, r.right = os.clock() - r.t, words:find(r.text:match("[%d,%.]+") or r.text, 1, true) ~= nil end
			end
		end
		wasUp = banner.Visible
		local line = panel and panel.Visible and cap.Enabled
		lineSeen = lineSeen or line == true
		if banner.Visible and line then both += 1 end
		-- (a quarter second to step aside: one frame of both is not a fault)
		if banner.Visible and os.clock() - lastShown > 0.25 and affordButton and affordButton.Visible and afford.Enabled then covered += 1 end
		repLine = repLine or gui:FindFirstChild("TopLine", true) -- (built on the first tap)
		if banner.Visible and os.clock() - lastShown > 0.25 and repLine and repLine.Visible then lined += 1 end
		task.wait()
	end
	c1:Disconnect() c2:Disconnect()
	if #records == 0 then out("SKIP", "RECORD", "MachineHud", "no record seen") return end
	for _, r in ipairs(records) do
		out(if r.rim and r.rim <= 1 then "PASS" else "FAIL", "RECORD", r.text, if r.rim then string.format("plates lit after %.2f s", r.rim) else "the plates never lit")
		out(if r.banner and r.banner <= 12 then "PASS" else "FAIL", "RECORD", r.text, if r.banner then string.format("banner after %.1f s", r.banner) else "no banner")
		if r.banner then out(if r.right then "PASS" else "FAIL", "RECORD", r.text, if r.right then "the banner shows this weight" else "the banner shows another weight") end
	end
	if not lineSeen then out("SKIP", "RECORD", "story line", "no story line came up") else out(if both == 0 then "PASS" else "FAIL", "RECORD", "story line", both .. " frames with the banner and a story line both up") end
	out(if covered == 0 then "PASS" else "FAIL", "RECORD", "afford card", covered .. " frames with the You can afford card on the banner")
	out(if lined == 0 then "PASS" else "FAIL", "RECORD", "rep line", lined .. " frames with the REP line on the banner")
end

-- (23 Dec, rating of look E: "two things ask for the click at once") ONEPROMPT: the timing bar and the push meter are never on
-- screen together. Lift on a machine with the timing bar (or TestActiveReps) while this watches opts.seconds (default 12).
function D.OnePrompt(opts)
	local gui = Players.LocalPlayer.PlayerGui
	local bars, both, t0 = 0, 0, os.clock()
	while os.clock() - t0 < ((opts and opts.seconds) or 12) do
		local bar = gui:FindFirstChild("ActiveRep") and gui.ActiveRep:FindFirstChild("Track", true)
		local meter = gui:FindFirstChild("RepFeel") and gui.RepFeel:FindFirstChild("Meter")
		if bar and bar.Visible then
			bars += 1
			if meter and meter.Visible then both += 1 end
		end
		task.wait()
	end
	if bars == 0 then out("SKIP", "ONEPROMPT", "ActiveRep", "no timing bar seen: do some reps while it watches") return end
	out(if both == 0 then "PASS" else "FAIL", "ONEPROMPT", "ActiveRep + RepFeel", both .. " of " .. bars .. " frames with the timing bar and the push meter both asking for a click")
end
-- PHONETEXT: on a phone no word on screen is under 12 px (letters, not the line; a TestPhoneSize screen counts as that phone)
function D.PhoneText(opts)
	local screen = require(ReplicatedStorage.Shared.UI.Glow).Screen()
	local blow, small, seen = screen.scale / screen.unit, 0, 0
	for _, label in ipairs(Players.LocalPlayer.PlayerGui:GetDescendants()) do
		if not (label:IsA("TextLabel") or label:IsA("TextButton")) or label.Text == "" or label.TextTransparency > 0.9 or not label:FindFirstAncestorWhichIsA("ScreenGui") then continue end
		local up, shown, k = label, true, 1
		while up and shown and up ~= Players.LocalPlayer.PlayerGui do
			if up:IsA("GuiObject") and not up.Visible or up:IsA("LayerCollector") and not up.Enabled or up:IsA("CanvasGroup") and up.GroupTransparency > 0.9 then shown = false end
			local grow = up:FindFirstChildOfClass("UIScale")
			if grow then k *= grow.Scale end
			up = up.Parent
		end
		if not shown or label.TextBounds.Y <= 0 then continue end
		local _, lines = string.gsub(label.Text, "\n", "")
		-- (a TextScaled label's TextBounds are before its UIScales, a plain one's are after)
		local px = label.TextBounds.Y / (lines + 1) / 1.219 / blow * (if label.TextScaled then k else 1)
		seen += 1
		if px < 11.95 then
			small += 1
			out("FAIL", "PHONETEXT", label:GetFullName():gsub("^Players%.[^.]+%.PlayerGui%.", ""), string.format("\"%s\" is %.1f px", string.sub(label.Text, 1, 30), px))
		end
	end
	if small == 0 then out("PASS", "PHONETEXT", "screen", seen .. " words, none under 12 px") end
end

function D.Run(opts)
	opts = opts or {}
	lines, counts = {}, { PASS = 0, FAIL = 0, WARN = 0, SKIP = 0 }
	local groups = { bodies = D.Bodies, clothes = D.Clothes, prompts = D.Prompts, ui = D.UI, guide = D.Guide,
		headless = D.Headless, trainer = D.Trainer, chest = D.Chest, stamina = D.Stamina, preplay = D.PrePlay, firstview = D.FirstView, bosses = function(o) D.Bosses(o) local m = script.Parent:FindFirstChild("GymArcDoctorBosses") if m then require(m).Check(out, o) end end, lighting = D.Lighting,
		offline = D.Offline, reveal = D.Reveal, preview = D.Preview, npcstage = D.NpcStage, grips = D.Grips, machines = D.Machines, record = D.Record, oneprompt = D.OnePrompt, phonetext = D.PhoneText }
	-- (chest needs a snapshot first, stamina needs lifting, preplay needs the menu, reveal needs a roll, grips needs you on a machine: run those with only = {...})
	local order = opts.only or { "bodies", "npcstage", "headless", "clothes", "bosses", "trainer", "prompts", "ui", "guide", "lighting", "offline", "machines" }
	for _, g in ipairs(order) do
		local ok, err = pcall(groups[g], opts)
		if not ok then out("FAIL", string.upper(g), "(doctor)", "the check itself errored: " .. tostring(err)) end
	end
	-- (22 Dec) a server script error during the run is a FAIL here too (server half: GymArcDoctor.Watch())
	local srvErr = ReplicatedStorage:GetAttribute("DoctorServerErrors")
	if srvErr == nil then out("SKIP", "SERVERERR", "server console", "not watched: run GymArcDoctor.Watch() on the server")
	else out(if srvErr == 0 then "PASS" else "FAIL", "SERVERERR", "server console", srvErr .. " script errors " .. tostring(ReplicatedStorage:GetAttribute("DoctorServerErrorText") or "")) end
	local quiet = opts.failsOnly
	local shownLines = {}
	for _, l in ipairs(lines) do if not quiet or string.sub(l, 1, 4) ~= "PASS" then table.insert(shownLines, l) end end
	table.insert(shownLines, string.format("GymArcDoctorClient: %d PASS, %d FAIL, %d WARN, %d SKIP", counts.PASS, counts.FAIL, counts.WARN, counts.SKIP))
	local text = table.concat(shownLines, "\n")
	print(text)
	return text, counts
end
return D
