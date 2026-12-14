--[[ GYM ARC body growth stages as R15 rigs (v10, Blender: sdf/build_stages_r15.py + blender_r15_bake.py).
	Each stage glb (Open Cloud Model) holds 14 textured MeshParts + Head + KitRef / KitRefX markers, built facing -Z
	with the feet at Y = 0. Paste this as ServerStorage.ClaudeTools.BodyR15Builder and BodyR15Data next to it, then:
	  local c = game.ServerStorage.ClaudeTools.BodyR15Builder:Clone(); c.Parent = game.ServerStorage.ClaudeTools -- needs a parent for script.Parent
	  local B = require(c); c:Destroy()
	  B.build(gs, insertedModel) -> ReplicatedStorage.BodyStagesR15["GS" .. gs] (Model: Humanoid R15, HumanoidRootPart,
	    15 parts, Motor6Ds + RigAttachments at the stage's joints, one SurfaceAppearance per textured part)
	The inserted model is destroyed afterwards. Nothing else in the game reads BodyStagesR15 yet.
]]
local B = {}
local DATA = require(script.Parent.BodyR15Data)
local SKIN = Color3.fromRGB(206, 121, 69)
local JOINTS = { -- name, part0, part1, joint key
	{ "Root", "HumanoidRootPart", "LowerTorso", "Root" },
	{ "Waist", "LowerTorso", "UpperTorso", "Waist" },
	{ "Neck", "UpperTorso", "Head", "Neck" },
	{ "LeftShoulder", "UpperTorso", "LeftUpperArm", "LeftShoulder" },
	{ "RightShoulder", "UpperTorso", "RightUpperArm", "RightShoulder" },
	{ "LeftElbow", "LeftUpperArm", "LeftLowerArm", "LeftElbow" },
	{ "RightElbow", "RightUpperArm", "RightLowerArm", "RightElbow" },
	{ "LeftWrist", "LeftLowerArm", "LeftHand", "LeftWrist" },
	{ "RightWrist", "RightLowerArm", "RightHand", "RightWrist" },
	{ "LeftHip", "LowerTorso", "LeftUpperLeg", "LeftHip" },
	{ "RightHip", "LowerTorso", "RightUpperLeg", "RightHip" },
	{ "LeftKnee", "LeftUpperLeg", "LeftLowerLeg", "LeftKnee" },
	{ "RightKnee", "RightUpperLeg", "RightLowerLeg", "RightKnee" },
	{ "LeftAnkle", "LeftLowerLeg", "LeftFoot", "LeftAnkle" },
	{ "RightAnkle", "RightLowerLeg", "RightFoot", "RightAnkle" },
}
local PARTS = { "Head", "UpperTorso", "LowerTorso", "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm",
	"LeftHand", "RightHand", "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg", "LeftFoot", "RightFoot" }

local function find(model, name)
	for _, d in model:GetDescendants() do
		if d:IsA("MeshPart") and (d.Name == name or d.Name:match("^" .. name .. "_")) then return d end
	end
end

function B.build(gs, inserted)
	local D = DATA[gs]; assert(D, "no data for stage " .. tostring(gs))
	local k0, kx = find(inserted, "KitRef"), find(inserted, "KitRefX")
	assert(k0 and kx, "KitRef markers missing")
	-- markers: Blender (0, 0, -30) / (-100, 0, -30); the glb importer turns 180 deg about Y = Roblox (0, -30, 0) / (100, -30, 0)
	local dx = kx.Position - k0.Position
	local th = math.atan2(-dx.Z, dx.X) -- 0 when the import kept the build frame
	local origin = CFrame.new(k0.Position) * CFrame.Angles(0, th, 0) * CFrame.new(0, 30, 0)
	local rig = Instance.new("Model"); rig.Name = "GS" .. gs
	local parts = {}
	for _, nm in PARTS do
		local p = find(inserted, nm); assert(p, nm .. " missing in stage " .. gs)
		p = p:Clone(); p.Name = nm
		for _, c in p:GetChildren() do c:Destroy() end
		local rel = origin:ToObjectSpace(p.CFrame)
		p.CFrame = rel; p.Anchored = false; p.CanCollide = false; p.Massless = false
		p.Material = Enum.Material.SmoothPlastic; p.CastShadow = true
		if nm == "Head" then
			p.Color = SKIN
		else
			p.Color = Color3.new(1, 1, 1)
			if D.color ~= 0 then
				local sa = Instance.new("SurfaceAppearance")
				sa.ColorMap = "rbxassetid://" .. D.color
				if D.normal ~= 0 then sa.NormalMap = "rbxassetid://" .. D.normal end
				sa.Parent = p
			end
		end
		p.Parent = rig; parts[nm] = p
	end
	local J = table.clone(D.joints)
	local lt = parts.LowerTorso
	local sc = D.height / 5.18
	local hrp = Instance.new("Part"); hrp.Name = "HumanoidRootPart"; hrp.Size = Vector3.new(2, 2, 1) * sc
	hrp.Transparency = 1; hrp.CanCollide = false; hrp.Anchored = true
	hrp.CFrame = CFrame.new(0, J.Waist.Y - 0.2 * sc, 0); hrp.Parent = rig; parts.HumanoidRootPart = hrp
	J.Root = hrp.Position
	for _, j in JOINTS do
		local name, p0, p1, key = j[1], parts[j[2]], parts[j[3]], j[4]
		local w = CFrame.new(J[key])
		local m = Instance.new("Motor6D"); m.Name = name; m.Part0 = p0; m.Part1 = p1
		m.C0 = p0.CFrame:ToObjectSpace(w); m.C1 = p1.CFrame:ToObjectSpace(w); m.Parent = p1
		local a0 = Instance.new("Attachment"); a0.Name = name .. "RigAttachment"; a0.CFrame = m.C0; a0.Parent = p0
		local a1 = Instance.new("Attachment"); a1.Name = name .. "RigAttachment"; a1.CFrame = m.C1; a1.Parent = p1
	end
	lt.Parent = rig
	local hum = Instance.new("Humanoid"); hum.RigType = Enum.HumanoidRigType.R15
	hum.HipHeight = hrp.Position.Y - hrp.Size.Y / 2
	hum.Parent = rig
	rig.PrimaryPart = hrp
	rig:SetAttribute("GrowthSpurt", gs); rig:SetAttribute("Height", D.height)
	local folder = game.ReplicatedStorage:FindFirstChild("BodyStagesR15")
	if not folder then folder = Instance.new("Folder"); folder.Name = "BodyStagesR15"; folder.Parent = game.ReplicatedStorage end
	local old = folder:FindFirstChild(rig.Name); if old then old:Destroy() end
	rig.Parent = folder
	inserted:Destroy()
	return rig
end

return B
