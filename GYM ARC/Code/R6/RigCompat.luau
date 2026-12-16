-- RigCompat (ReplicatedStorage.Shared.RigCompat), 16 Dec 2026, R6 switch (owner: "ok lets do r6"), lifting's half.
-- The lifting code poses bodies with R15 joint keys (MachineClient setJoint: Root, Waist, R/LShoulder, R/LElbow, R/LHip,
-- R/LKnee, R/LAnkle, Neck) and looks up R15 parts by name. On an R6 body this module answers the same questions:
--   Part(character, r15Name)    the part that stands in (UpperTorso/LowerTorso -> Torso, RightLowerArm/RightHand -> Right Arm..)
--   Grip(character, side)       the hand's grip point (R15 RightGripAttachment on RightHand, R6 on Right Arm)
--   HeightScale(character)      R15 BodyHeightScale, R6 from the part sizes (stock R6 = 1)
--   ApplyR6(character, record)  turns the R15 pose (record[key] = Transform in R15 joint frames) into the 6 R6 motors:
--     Torso   = Root * Waist (the torso follows the chest, where the arms hang)
--     arm     = shoulder * half the elbow (one straight arm points between upper and lower arm)
--     leg     = Waist^-1 * hip * half the knee (legs stay where the hips were; the waist is in the torso now)
--     head    = Neck; ankles / wrists have no R6 joint
--   Each is moved into the R6 motor's own frame: T6 = rot(C0)^-1 * R * rot(C1) (R15 C0/C1 have no rotation, R6 ones do).
-- Works by the body's own Humanoid.RigType, so R15 keeps today's path untouched until the flip.
local RigCompat = {}

local R6_PART = {
	UpperTorso = "Torso", LowerTorso = "Torso",
	RightUpperArm = "Right Arm", RightLowerArm = "Right Arm", RightHand = "Right Arm",
	LeftUpperArm = "Left Arm", LeftLowerArm = "Left Arm", LeftHand = "Left Arm",
	RightUpperLeg = "Right Leg", RightLowerLeg = "Right Leg", RightFoot = "Right Leg",
	LeftUpperLeg = "Left Leg", LeftLowerLeg = "Left Leg", LeftFoot = "Left Leg",
}
RigCompat.R6Part = R6_PART

-- the game's chosen rig (Shared.Config.Rig: "R15" until the flip, then "R6"); for code that BUILDS a rig
local okRig, configRig = pcall(function() return require(script.Parent:WaitForChild("Config"):WaitForChild("Rig", 5)) end)
RigCompat.Rig = if okRig and (configRig == "R6" or configRig == "R15") then configRig else "R15"
function RigCompat.RigType(): Enum.HumanoidRigType
	return if RigCompat.Rig == "R6" then Enum.HumanoidRigType.R6 else Enum.HumanoidRigType.R15
end

function RigCompat.IsR6(character): boolean
	local h = character and character:FindFirstChildOfClass("Humanoid")
	return h ~= nil and h.RigType == Enum.HumanoidRigType.R6
end

function RigCompat.Part(character, r15Name: string): BasePart?
	if not character then return nil end
	local part = character:FindFirstChild(r15Name)
	if part then return part end
	local alt = R6_PART[r15Name]
	return alt and character:FindFirstChild(alt) or nil
end

-- the grip point of a hand ("Right" / "Left"): an Attachment (R15 hand or R6 arm), or nil
function RigCompat.Grip(character, side: string): Attachment?
	if not character then return nil end
	local name = side .. "GripAttachment"
	local hand = character:FindFirstChild(side .. "Hand") or character:FindFirstChild(side .. " Arm")
	local a = hand and hand:FindFirstChild(name)
	return if a and a:IsA("Attachment") then a else nil
end

-- the hand's world CFrame: the grip attachment, else the bottom of the arm
function RigCompat.HandCFrame(character, side: string): CFrame?
	local a = RigCompat.Grip(character, side)
	if a then return a.WorldCFrame end
	local arm = RigCompat.Part(character, side .. "Hand")
	if not arm then return nil end
	if arm.Name == side .. "Hand" then return arm.CFrame end
	return arm.CFrame * CFrame.new(0, -arm.Size.Y * 0.5, 0)
end

-- the foot's world CFrame (R6: the bottom of the leg)
function RigCompat.FootCFrame(character, side: string): CFrame?
	local foot = character and character:FindFirstChild(side .. "Foot")
	if foot then return foot.CFrame end
	local leg = character and character:FindFirstChild(side .. " Leg")
	return leg and leg.CFrame * CFrame.new(0, -leg.Size.Y * 0.5, 0) or nil
end

function RigCompat.HeightScale(character): number
	local h = character and character:FindFirstChildOfClass("Humanoid")
	if not h then return 1 end
	if h.RigType ~= Enum.HumanoidRigType.R6 then
		local v = h:FindFirstChild("BodyHeightScale")
		return v and v.Value or 1
	end
	local torso, leg = character:FindFirstChild("Torso"), character:FindFirstChild("Right Leg")
	return if torso and leg then (torso.Size.Y + leg.Size.Y) / 4 else 1
end

local I = CFrame.identity
local function rot(cf: CFrame): CFrame return cf - cf.Position end
local function half(cf: CFrame?): CFrame return if cf then I:Lerp(cf, 0.5) else I end

local function motor(parent: Instance?, name: string): Motor6D?
	local m = parent and parent:FindFirstChild(name)
	return if m and m:IsA("Motor6D") then m else nil
end
local function put(m: Motor6D?, r15: CFrame)
	if m then m.Transform = rot(m.C0):Inverse() * r15 * rot(m.C1) end
end

-- the R6 motors from the R15 pose record (keys as MachineClient's JOINTS); `key` = the joint just set (nil = all)
local AFFECTS = {
	Root = { torso = true, hips = true }, Waist = { torso = true, hips = true },
	RShoulder = { R = true }, RElbow = { R = true }, LShoulder = { L = true }, LElbow = { L = true },
	RHip = { RLeg = true }, RKnee = { RLeg = true }, LHip = { LLeg = true }, LKnee = { LLeg = true },
	Neck = { neck = true },
}
function RigCompat.ApplyR6(character, record, key: string?)
	if not character or not record then return end
	local torso = character:FindFirstChild("Torso")
	local root = character:FindFirstChild("HumanoidRootPart")
	local all = key == nil
	local a = (key and AFFECTS[key]) or {}
	local waist = rot(record.Waist or I)
	if all or a.torso then put(motor(root, "RootJoint"), (record.Root or I) * waist) end
	if all or a.neck then put(motor(torso, "Neck"), record.Neck or I) end
	if all or a.R then put(motor(torso, "Right Shoulder"), (record.RShoulder or I) * half(record.RElbow)) end
	if all or a.L then put(motor(torso, "Left Shoulder"), (record.LShoulder or I) * half(record.LElbow)) end
	if all or a.hips or a.RLeg then put(motor(torso, "Right Hip"), waist:Inverse() * (record.RHip or I) * half(record.RKnee)) end
	if all or a.hips or a.LLeg then put(motor(torso, "Left Hip"), waist:Inverse() * (record.LHip or I) * half(record.LKnee)) end
end

-- shoulders + neck only (held items while walking: the R6 walk owns the root and hips)
function RigCompat.ApplyR6Upper(character, record)
	if not character or not record then return end
	local torso = character:FindFirstChild("Torso")
	if record.Neck then put(motor(torso, "Neck"), record.Neck) end
	if record.RShoulder or record.RElbow then put(motor(torso, "Right Shoulder"), (record.RShoulder or I) * half(record.RElbow)) end
	if record.LShoulder or record.LElbow then put(motor(torso, "Left Shoulder"), (record.LShoulder or I) * half(record.LElbow)) end
end

-- R6 IK for one straight limb: turn it about its joint so it points at `target` (world), its front toward frame's look.
-- frame = the parent part this frame (bars.frames: the torso); side = "R" / "L"; kind = "Arm" / "Leg".
-- Returns the limb's turn relative to `frame` (the R15-style value setJoint takes for Shoulder / Hip), or nil.
function RigCompat.AimLimb(character, side: string, kind: string, frame: CFrame, target: Vector3): CFrame?
	local long = side == "R" and "Right" or "Left"
	local torso = character and character:FindFirstChild("Torso")
	local m = motor(torso, long .. (if kind == "Arm" then " Shoulder" else " Hip"))
	local limb = character and character:FindFirstChild(long .. " " .. kind)
	if not (m and limb) then return nil end
	-- the limb swings about the joint, not its own top: aim from its top, then re-aim from where that turn puts the top
	local topOffset = CFrame.new(0, limb.Size.Y * 0.5, 0)
	local turn = I
	for _ = 1, 4 do
		local t6 = rot(m.C0):Inverse() * turn * rot(m.C1)
		local top = frame:PointToWorldSpace((m.C0 * t6 * m.C1:Inverse() * topOffset).Position)
		local dir = target - top
		dir = if dir.Magnitude > 1e-4 then dir.Unit else -frame.UpVector
		local look = frame.LookVector
		local front = look - dir * look:Dot(dir)
		if front.Magnitude < 1e-3 then front = -frame.UpVector - dir * (-frame.UpVector):Dot(dir) end
		front = front.Unit
		local up = -dir
		turn = frame.Rotation:Inverse() * CFrame.fromMatrix(Vector3.zero, up:Cross(-front), up, -front)
	end
	return turn
end

return RigCompat
