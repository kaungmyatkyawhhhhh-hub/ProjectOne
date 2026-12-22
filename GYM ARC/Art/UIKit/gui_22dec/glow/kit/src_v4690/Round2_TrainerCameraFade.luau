local function run()
-- TrainerCameraFade (10 Nov playtest: "Coach Sam stands between the camera and my character", also on the machine).
-- Your own trainer fades to see-through while he's between the camera and your character (TrainerFollowClient marks
-- your trainers with the OwnTrainer attribute), and comes back when he's out of the way. Cheap: 8 checks a second.
-- (4 Dec rework) the ONE fade for your trainer (TrainerFollowClient's own fade loop is gone). Every part goes through
-- Shared/SafeFade: while he is half see-through the inner skins under his clothes are hidden, so the clothes never vanish
-- (owner, 27 Oct). The muscle skin layer TrainerFollowClient hides stays hidden. The attribute HideOwn (tutorial, 1v1 court,
-- set by TrainerFollowClient) fades him to 1. Nothing while the main menu has him hidden (MenuClient).
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SafeFade = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("SafeFade"))
local UIBusOk, UIBus = pcall(require, ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("UIBus"))

local player = Players.LocalPlayer
-- (6 Dec, owner: "dont make the trainers completely disappear when its blocking camera, show like 30% with highlight")
-- a blocking trainer stays 30% visible with a thin gold outline (BlockOutline: no fill), stepped in / out over ~0.2 s;
-- he must be clear by HYST more studs before he comes back (no flicker at the edge)
local FADED = 0.7
local HYST = 1.5
local OUTLINE = Color3.fromHex("#FFD75A")
local OLD_FADED = 1 -- (3 Dec: 0.75 left a ghostly crowd with glowing outlines round the camera; 5 Dec founder playtest: 0.9 still left a big yellow see-through blob at spawn that reads as a glitch: hidden fully)
local NEAR = 7 -- (3 Dec) studs between the camera and a trainer's box
local faded = {} -- [model] = true

local function outlineOf(model: Model)
	local h = model:FindFirstChild("BlockOutline")
	if not h then
		h = Instance.new("Highlight")
		h.Name = "BlockOutline"
		h.FillTransparency = 1
		h.OutlineColor = OUTLINE
		h.OutlineTransparency = 0.25
		h.DepthMode = Enum.HighlightDepthMode.Occluded
		h.Enabled = false
		h.Parent = model
	end
	return h
end
local function setFade(model: Model, amount: number)
	outlineOf(model)
	for _, part in ipairs(model:GetDescendants()) do
		if part:IsA("BasePart") or part:IsA("Decal") then
			local layer = part.Name == "Skin" and part.Parent and part.Parent.Parent and part.Parent.Parent.Name == "MuscleMeshes"
			part.LocalTransparencyModifier = if layer then 1 else SafeFade.Value(part, amount)
		elseif part:IsA("BillboardGui") and part.Name == "TrainerBubble" then
			-- (6 Dec founder: at a GROW shot the hidden coach's "YOU GREW!" bubble hung alone in the air) his bubble hides with
			-- him; its box, not Enabled (TrainerFollowClient turns Enabled on and off for each line)
			for _, child in ipairs(part:GetChildren()) do
				if child:IsA("GuiObject") then child.Visible = amount <= 0 end
			end
		elseif part:IsA("Highlight") and part.Name == "BlockOutline" then
			part.Enabled = amount > 0 and amount < 1
		elseif part:IsA("Highlight") or part:IsA("SurfaceGui") then
			-- the aura outline: off while faded, back as it was after
			-- (6 Dec founder shift: a printed sheet (the clipboard's WORKOUT SurfaceGui) ignores LocalTransparencyModifier and
			-- lay alone in the air / on the sand where the hidden coach stood: it goes off with him too)
			if amount > 0 then
				if part:GetAttribute("FadeWasOn") == nil then part:SetAttribute("FadeWasOn", part.Enabled) end
				part.Enabled = false
			elseif part:GetAttribute("FadeWasOn") ~= nil then
				part.Enabled = part:GetAttribute("FadeWasOn")
				part:SetAttribute("FadeWasOn", nil)
			end
		end
	end
end

-- does the box of `model` sit on the line from the camera to the head (closer than the head)?
-- (26 Nov bug hunt: on the Flat Bench the coach covered the lying body but the head line passed 0.3 studs beside him,
-- so he never faded. Now checked against the head, the root and the point between them; any hit = fade.)
local function blocks(model: Model, eye: Vector3, head: Vector3, pad: number?): boolean
	local ok, cf, size = pcall(model.GetBoundingBox, model)
	if not ok then return false end
	local center = cf.Position
	local line = head - eye
	local length = line.Magnitude
	if length < 0.1 then return false end
	local dir = line / length
	local along = (center - eye):Dot(dir)
	if along <= 0 or along >= length - 0.5 then return false end
	local closest = eye + dir * along
	local radius = math.max(size.X, size.Z) * 0.5
	local offset = center - closest
	return math.abs(offset.Y) < size.Y * 0.5 + 0.5 + (pad or 0) and Vector3.new(offset.X, 0, offset.Z).Magnitude < radius + 0.6 + (pad or 0)
end

-- (5 Dec playtest: in the tutorial Coach Lou's muscle pieces were rebuilt after he was hidden, so his body showed, frozen
-- inside the squat rack) a part added to a faded / hidden trainer gets the same fade at once
local hooked = {} -- [model] = true
local function hook(model: Model)
	if hooked[model] then return end
	hooked[model] = true
	model.DescendantAdded:Connect(function(part)
		local state = faded[model]
		if not state or not (part:IsA("BasePart") or part:IsA("Decal")) then return end
		task.defer(function()
			if not part.Parent or not faded[model] then return end
			local layer = part.Name == "Skin" and part.Parent and part.Parent.Parent and part.Parent.Parent.Name == "MuscleMeshes"
			part.LocalTransparencyModifier = if layer or faded[model] == "hide" or faded[model] == "shot" then 1 else SafeFade.Value(part, FADED)
		end)
	end)
	model.AncestryChanged:Connect(function() if not model.Parent then hooked[model] = nil end end)
end

local menuWas = false
task.spawn(function()
	while true do
		task.wait(0.125)
		-- (4 Dec) not while the menu hides him; when it closes (MenuClient sets every part back to 0) he is faded again
		local menu = UIBusOk and UIBus.MenuOpen == true
		if menu ~= menuWas then
			menuWas = menu
			if not menu then
				for model in pairs(faded) do faded[model] = nil end
				local folder = Workspace:FindFirstChild("LocalTrainers")
				for _, model in ipairs(folder and folder:GetChildren() or {}) do
					if model:IsA("Model") and model:GetAttribute("OwnTrainer") == true then setFade(model, 0) end
				end
			end
		end
		local folder = (not menu) and Workspace:FindFirstChild("LocalTrainers")
		local camera = Workspace.CurrentCamera
		local character = player.Character
		local head = character and character:FindFirstChild("Head")
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if folder and camera and head and head:IsA("BasePart") then
			local eye = camera.CFrame.Position
			-- (7 Dec founder shift: in Benny's GS1 call-out shot Coach Lou stood on the camera -> you line, a 30% gold-outlined
			-- ghost over your whole body) in a story shot (StoryClient holds UIBus.StoryBusy + a Scriptable camera) a blocking
			-- trainer hides whole; the 30% + outline look stays for the normal camera (owner, 6 Dec)
			local shot = UIBusOk and UIBus.StoryBusy == true and camera.CameraType == Enum.CameraType.Scriptable
			-- (9 Dec, MOCK C, owner chose it: "Coach Lou follower hidden on a machine") while you lift, your trainer hides
			-- whole (the HideOwn path below) and comes back when you get off
			local machineHud = player:FindFirstChild("PlayerGui") and player.PlayerGui:FindFirstChild("MachineHud")
			local seatedNow = machineHud ~= nil and machineHud:IsA("LayerCollector") and machineHud.Enabled
			local targets = { head.Position }
			if root and root:IsA("BasePart") then
				table.insert(targets, root.Position)
				table.insert(targets, (root.Position + head.Position) * 0.5)
			end
			for _, model in ipairs(folder:GetChildren()) do
				if model:IsA("Model") and model:GetAttribute("OwnTrainer") == true then
					hook(model)
					-- (3 Dec, owner screenshot: six big trainers round the camera filled the screen without crossing the line
					-- to the player) any of your trainers whose box comes within NEAR studs of the camera fades too
					local block = false
					local okBox, bcf, bsize = pcall(model.GetBoundingBox, model)
					if okBox then
						local localEye = bcf:PointToObjectSpace(eye)
						local half = bsize * 0.5
						local gap = Vector3.new(math.max(math.abs(localEye.X) - half.X, 0), math.max(math.abs(localEye.Y) - half.Y, 0), math.max(math.abs(localEye.Z) - half.Z, 0)).Magnitude
						if gap < NEAR + (if faded[model] == true or faded[model] == "shot" then HYST else 0) then block = true end
					end
					for _, target in ipairs(targets) do
						if blocks(model, eye, target, if faded[model] == true or faded[model] == "shot" then 0.6 else 0) then block = true break end
					end
					block = false -- (16 Dec, owner: "remove the things / npcs becoming transparent or invisible when its blocking camera") no camera-blocking fade; HideOwn / lifting hide stay
					-- (3 Dec) re-applied when something else reset it (the menu shows your trainers again at PLAY)
					local sample = model:FindFirstChild("Head", true) or model:FindFirstChildWhichIsA("MeshPart", true)
					if model:GetAttribute("HideOwn") == true or seatedNow or (UIBusOk and UIBus.HeroShot == true) then -- (22 Dec: Physique's stage)
						-- (5 Dec) the muscle pieces too: MuscleClient can set them back when it rebuilds the body
						local muscles = model:FindFirstChild("MuscleMeshes")
						local piece = muscles and muscles:FindFirstChildWhichIsA("BasePart", true)
						if faded[model] ~= "hide" or (sample and sample.LocalTransparencyModifier < 0.99)
							or (piece and piece.Transparency < 1 and piece.LocalTransparencyModifier < 0.99) then
							faded[model] = "hide"
							setFade(model, 1)
						end
					elseif block and shot then
						if faded[model] ~= "shot" or (sample and sample.LocalTransparencyModifier < 0.99) then
							faded[model] = "shot"
							setFade(model, 1)
						end
					elseif block and (faded[model] ~= true or (sample and sample.LocalTransparencyModifier < FADED - 0.01)) then
						local was = faded[model]
						faded[model] = true
						if was ~= true then
							setFade(model, FADED * 0.5) -- (a short step in, not a pop)
							task.delay(0.1, function() if faded[model] == true then setFade(model, FADED) end end)
						else
							setFade(model, FADED)
						end
					elseif not block and faded[model] then
						faded[model] = nil
						setFade(model, FADED * 0.5)
						task.delay(0.1, function() if faded[model] == nil and model.Parent then setFade(model, 0) end end)
					end
				end
			end
			for model in pairs(faded) do
				if not model.Parent then faded[model] = nil end
			end
		end
	end
end)

end
run()
return true
