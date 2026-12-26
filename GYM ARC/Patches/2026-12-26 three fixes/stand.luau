-- 26 Dec, bug 3: workspace.Gym.NorthStarStand.Mannequin gets the body players wear now (BodyStagesV19.GS24), by StageBodyClient's own
-- sums for a player at Growth Spurt 24. Run in Edit. Nothing is uploaded: meshes that are in the place. Head, hair, face, clothes, attributes stay.
-- Undo: the Mannequin of v5061 in the version history.
local RS = game.ReplicatedStorage
local M = workspace.Gym.NorthStarStand.Mannequin
local V = RS.BodyStagesV19
local rig, rig0 = V.GS24, V.GS0
local HEIGHT = require(RS.Shared.Config.GrowthSpurts).GetHeight(24) / 60 -- what BodyHeightScale is at that size
local SHADE = "rbxasset://textures/ui/AvatarExperience/AvatarExperienceSkyboxDarkTheme.png" -- (StageBodyClient NEW_SET.shade, dark top)
local JOINTS = { { "Root", "HumanoidRootPart", "LowerTorso" }, { "Waist", "LowerTorso", "UpperTorso" }, { "Neck", "UpperTorso", "Head" },
	{ "LeftShoulder", "UpperTorso", "LeftUpperArm" }, { "LeftElbow", "LeftUpperArm", "LeftLowerArm" }, { "LeftWrist", "LeftLowerArm", "LeftHand" },
	{ "RightShoulder", "UpperTorso", "RightUpperArm" }, { "RightElbow", "RightUpperArm", "RightLowerArm" }, { "RightWrist", "RightLowerArm", "RightHand" },
	{ "LeftHip", "LowerTorso", "LeftUpperLeg" }, { "LeftKnee", "LeftUpperLeg", "LeftLowerLeg" }, { "LeftAnkle", "LeftLowerLeg", "LeftFoot" },
	{ "RightHip", "LowerTorso", "RightUpperLeg" }, { "RightKnee", "RightUpperLeg", "RightLowerLeg" }, { "RightAnkle", "RightLowerLeg", "RightFoot" } }
local function neckY(r) return (r.UpperTorso.CFrame * CFrame.new(r.Head.Neck.C0.Position)).Position.Y end
local soleY = rig.LeftFoot.Position.Y - rig.LeftFoot.Size.Y / 2
local s = neckY(rig0) * HEIGHT / (neckY(rig) - soleY) * rig:GetAttribute("BodyScale")
local root, head = M.HumanoidRootPart, M.Head
local floor = M.LeftFoot.Position.Y - M.LeftFoot.Size.Y / 2 -- the soles stay where they are
local skin = head.Color
for _, j in ipairs(JOINTS) do
	local p, src, motor = M[j[3]], rig[j[3]], M[j[3]][j[1]]
	local from = src[j[1]]
	if j[1] ~= "Neck" then
		p:ApplyMesh(src)
		p.Size = src.Size * s
		p.Material, p.MaterialVariant = Enum.Material.SmoothPlastic, "GA_SkinMatte"
		p:SetAttribute("StageBody", true)
		p:SetAttribute("NewBody", true)
		local shoulder = src:GetAttribute("ShoulderSize")
		p:SetAttribute("ShoulderSize", if shoulder then shoulder * s else nil)
		for _, a in ipairs(p:GetChildren()) do
			local b = a:IsA("Attachment") and src:FindFirstChild(a.Name)
			if b then a.Position = b.Position * s end
		end
		local arm = string.find(j[3], "Arm") or string.find(j[3], "Hand")
		if arm or j[3] == "UpperTorso" then
			for _, c in ipairs(p:GetChildren()) do if c:IsA("SurfaceAppearance") then c:Destroy() end end
		end
		if arm then
			local sa = Instance.new("SurfaceAppearance")
			sa.Name = "PlainSkin"
			sa.Parent = p
			p.Color = skin
			p:SetAttribute("ArmShade", true)
			p.TextureID = SHADE
		end
	end
	if j[1] == "Root" then motor.C0 = CFrame.new(0, floor - root.Position.Y + s * (rig.HumanoidRootPart.Position.Y - soleY), 0)
	else motor.C0 = CFrame.new(from.C0.Position * s) * from.C0.Rotation end
	if j[1] == "Neck" then motor.C1 = CFrame.new(from.C1.Position * (head.Size.Y / src.Size.Y)) -- (the head keeps its size, like a player's)
	else motor.C1 = CFrame.new(from.C1.Position * s) end
	p.CFrame = M[j[2]].CFrame * motor.C0 * motor.C1:Inverse()
end
local hair = M.MessyHair.Handle
local weld = head:FindFirstChild("HeadWeld", true) or hair:FindFirstChild("HeadWeld", true)
hair.CFrame = head.CFrame * weld.C0 * weld.C1:Inverse()
local low = math.min(M.LeftFoot.Position.Y - M.LeftFoot.Size.Y / 2, M.RightFoot.Position.Y - M.RightFoot.Size.Y / 2)
return string.format("s %.4f, height scale %.4f, soles %.3f (want %.3f), neck above soles %.3f, head top %.3f, tall %.2f studs", s, HEIGHT, low, floor,
	(M.UpperTorso.CFrame * M.Head.Neck.C0).Position.Y - low, head.Position.Y + head.Size.Y / 2, head.Position.Y + head.Size.Y / 2 - low)
