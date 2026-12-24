-- IconMenus.Poses (25 Dec, owner's yes): eight big colour cards on the right, YOU on the left. The camera turns to your real character (like the Body window);
-- a tap = you hit the pose at once, the window stays open. No ViewportFrame and no body picture. EmoteClient keeps the poses themselves (ctx).
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local M = require(script.Parent)
local Glow = require(script.Parent.Parent.Glow)
local C = M.Color
local Poses = {}
Poses.Look = { FrontDoubleBiceps = { C.Purple, "bolt" }, FrontLatSpread = { C.Blue, "wing" }, SideChest = { C.Red, "shield" }, AbsAndThigh = { C.Purple, "fire" },
	MostMuscular = { C.Orange, "star_fire" }, BackDoubleBiceps = { C.Green, "dumbbell_red" }, HighFive = { C.Blue, "heart" }, VictoryWave = { C.Red, "trophy" } }
local FROM = 400 -- the window's left edge on the 844 px stage: you stand left of it
local WAIT = 1.05 -- (the server takes one pose a second: a faster tap waits its turn, the last one counts)

------------------------------------------------------------------ the camera
local player = Players.LocalPlayer
local cam = nil -- { type, cframe, dir, size, conn }
local function rootOf(character: Model?): BasePart? return character and character:FindFirstChild("HumanoidRootPart") :: any end
-- how far the way from `from` to `to` is free. thick = a wide look that counts people too (to pick a side); else people do not count: they are out of the picture (clear)
local function free(character: Model, from: Vector3, to: Vector3, thick: boolean?): number
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local skip: { Instance } = { character }
	for _ = 1, 8 do
		params.FilterDescendantsInstances = skip
		local hit = if thick then workspace:Spherecast(from, 1.4, to - from, params) else workspace:Raycast(from, to - from, params)
		if not hit then return (to - from).Magnitude end
		local model = hit.Instance:FindFirstAncestorOfClass("Model")
		if not thick and model and model:FindFirstChildOfClass("Humanoid") then table.insert(skip, model)
		elseif hit.Instance.Transparency > 0.9 then table.insert(skip, hit.Instance)
		else return hit.Distance end
	end
	return (to - from).Magnitude
end
-- somebody between you and the camera (Coach Dex, a trainer, a friend) is not drawn on your screen while the window is open
local hidden: { [Instance]: number } = {}
local function clear(from: Vector3, to: Vector3, wide: number)
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { player.Character :: any }
	local seen = {}
	for _, part in ipairs(workspace:GetPartBoundsInBox(CFrame.lookAt((from + to) / 2, to), Vector3.new(wide, 9, (to - from).Magnitude + 2), params)) do
		local model = part:FindFirstAncestorOfClass("Model")
		while model and not model:FindFirstChildOfClass("Humanoid") do model = model:FindFirstAncestorOfClass("Model") end
		if model and not seen[model] then
			seen[model] = true
			for _, item in ipairs(model:GetDescendants()) do
				if item:IsA("BasePart") or item:IsA("Decal") then
					hidden[item] = hidden[item] or (item :: any).LocalTransparencyModifier;
					(item :: any).LocalTransparencyModifier = 1
				end
			end
		end
	end
end
local function unclear()
	for item, was in pairs(hidden) do (item :: any).LocalTransparencyModifier = was end
	table.clear(hidden)
end
-- where the camera stands: you fill the room left of the window (share = that room's part of the screen); while Coach Dex talks his box has the bottom of it
local function view(share: number): CFrame?
	local c = cam
	local root = rootOf(player.Character)
	local camera = workspace.CurrentCamera
	if not c or not root or not camera then return nil end
	local tall = math.tan(math.rad(camera.FieldOfView / 2))
	local wide = tall * camera.ViewportSize.X / math.max(camera.ViewportSize.Y, 1)
	local top, bottom = 0.14, if require(script.Parent.Parent.UIBus).TourRunning then 0.72 else 0.94
	local far = math.max(c.size.Y / (2 * tall * (bottom - top)), c.size.X * 1.55 / (2 * wide * share)) + c.size.Z / 2
	local target = root.Position + Vector3.new(0, c.size.Y * 0.03, 0)
	far = math.max(math.min(far, free(player.Character :: Model, target, target + c.dir * (far + 1)) - 0.6), 3)
	local at = CFrame.lookAt(target + c.dir * far, target)
	-- (turned a little to the right and up or down, so you stand in the middle of your room)
	return CFrame.lookAt(at.Position, target + at.RightVector * far * wide * (1 - share) + Vector3.yAxis * far * tall * ((top + bottom) - 1))
end
local function face()
	local root, humanoid = rootOf(player.Character), player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if not cam or not root or root.Anchored or not humanoid or humanoid.Sit then return end
	root.CFrame = CFrame.lookAt(root.Position, root.Position + cam.dir)
end
function Poses.Hide()
	local was = cam
	if not was then return end
	cam = nil
	was.conn:Disconnect()
	unclear()
	local camera = workspace.CurrentCamera
	if camera and camera.CameraType == Enum.CameraType.Scriptable then
		camera.CFrame = was.cframe
		camera.CameraType = was.type
	end
	-- (the pose goes on after the window: its name and "Move or jump to stop" come back)
	local name = player.PlayerGui:FindFirstChild("PoseName")
	local held = player.Character and player.Character:GetAttribute("Pose")
	if name and was.name and held and held ~= "" then name.Enabled = true end
end
-- share() = the part of the screen left of the window
function Poses.Show(modal, share: () -> number): boolean
	local camera, root = workspace.CurrentCamera, rootOf(player.Character)
	if cam then return true end
	if not camera or not root or player:GetAttribute("OnMachine") == true or camera.CameraType == Enum.CameraType.Scriptable then return false end
	local character = player.Character :: Model
	local flat = root.CFrame.LookVector * Vector3.new(1, 0, 1)
	flat = if flat.Magnitude > 0.1 then flat.Unit else Vector3.new(0, 0, -1)
	local size = character:GetExtentsSize()
	-- in front of you; a wall there = the side with the most room
	local best, room = flat, 0
	for _, turn in ipairs({ 0, 40, -40, 80, -80, 130, -130, 180 }) do
		local dir = CFrame.fromAxisAngle(Vector3.yAxis, math.rad(turn)) * flat
		local n = free(character, root.Position, root.Position + dir * (size.Y * 1.3 + 4), true)
		if n > room + 0.5 then best, room = dir, n end
	end
	local before = { type = camera.CameraType, cframe = camera.CFrame, dir = best, size = size, name = false }
	cam = before
	camera.CameraType = Enum.CameraType.Scriptable
	face()
	local from, began, still = camera.CFrame, os.clock(), Glow.Still()
	local lastPose, looked = "", 0
	before.conn = RunService.RenderStepped:Connect(function()
		if workspace.CurrentCamera ~= camera then return Poses.Hide() end
		-- (25 Dec: another scene gave the camera back while this window was open, and it stayed behind you for good) take it again
		if camera.CameraType ~= Enum.CameraType.Scriptable then camera.CameraType = Enum.CameraType.Scriptable end
		local backdrop = modal.gui:FindFirstChild("Backdrop")
		if backdrop then backdrop.BackgroundTransparency = 1 end
		local blur = game:GetService("Lighting"):FindFirstChild("ModalBlur")
		if blur then blur.Size = 0 end
		local name = player.PlayerGui:FindFirstChild("PoseName")
		if name and name.Enabled then name.Enabled, before.name = false, true end -- (the picked card says it)
		local pose = player.Character and player.Character:GetAttribute("Pose") or ""
		if pose ~= lastPose then
			lastPose = pose
			if pose ~= "" then face() end -- (PoseClient turned you along the camera's line; look into it)
		end
		local want = view(share())
		if not want then return end
		if os.clock() - looked > 0.2 then
			looked = os.clock()
			clear((rootOf(player.Character) :: BasePart).Position + best * 1.5, want.Position, size.X * 2.4)
		end
		local t = if still then 1 else math.clamp((os.clock() - began) / 0.45, 0, 1)
		camera.CFrame = if t >= 1 then want else from:Lerp(want, 1 - (1 - t) ^ 2)
	end)
	return true
end

------------------------------------------------------------------ the window
-- ctx: modal, list (Config/ShowOff.Emotes), use(id)
function Poses.Start(ctx)
	local api
	local faces, picked, sent, waiting, turn = {}, nil, 0, nil, 0
	local function pick(id: string?)
		picked = id
		for name, card in pairs(faces) do
			for _, part in ipairs({ "Ring", "halo" }) do
				local item = card:FindFirstChild(part)
				if item then item.Visible = name == id end
			end
		end
	end
	local function send(id: string)
		sent = os.clock()
		ctx.use(id)
	end
	local function hit(emote)
		api.click()
		pick(emote.id)
		turn += 1
		local mine = turn
		local left = sent + WAIT - os.clock()
		if left <= 0 then send(emote.id) else
			local first = waiting == nil
			waiting = emote.id
			if first then
				task.delay(left, function()
					local id = waiting
					waiting = nil
					if id and ctx.modal.isOpen() then send(id) end
				end)
			end
		end
		if emote.seconds then task.delay(emote.seconds + math.max(left, 0), function() if turn == mine then pick(nil) end end) end
	end
	api = M.Window(ctx.modal, { name = "Poses", title = "Poses", art = "screen", color = "Blue", from = FROM, flat = true,
		key = function() return "" end,
		opening = function()
			local function show() return Poses.Show(ctx.modal, function() return api.free or 0.48 end) end
			if show() then return true end
			if player:GetAttribute("OnMachine") == true then return false end
			-- (another scene still has the camera, or you are not here yet: take it as soon as it is free)
			task.spawn(function()
				repeat task.wait(0.1) until not ctx.modal.isOpen() or show()
			end)
			return true
		end,
		closed = function()
			table.clear(faces)
			picked, waiting = nil, nil
			Poses.Hide()
		end,
		draw = function(stage)
			table.clear(faces)
			for i, emote in ipairs(ctx.list) do
				local look = Poses.Look[emote.id] or { C.Blue, "star_blue" }
				local x, y = FROM + 10 + (i - 1) % 2 * 212, 64 + (i - 1) // 2 * 79
				local card = M.Card(stage, emote.id, x, y, 204, 73, look[1], false, function() hit(emote) end, { at = { 38, 36 }, picked = true })
				faces[emote.id] = card
				M.Icon(card, look[2], 6, 5, 62)
				-- (two lines: the last word stands under the others)
				local words = string.gsub(emote.name, " (%S+)$", "\n%1")
				M.Text(card, words, 17.5, 74, 0, 126, nil, Enum.TextXAlignment.Left, { TextWrapped = false, Size = UDim2.fromOffset(126, 73), Position = UDim2.fromOffset(74, 0), TextYAlignment = Enum.TextYAlignment.Center })
			end
			pick(picked)
			Glow.New("Frame", { Name = "DexSpot", Position = UDim2.fromOffset(0, 288), Size = UDim2.fromOffset(FROM - 6, 100) }, stage) -- (his box: under you, never over the cards or the title)
		end })
	-- the pose let go (you walked, or its time was up): no card is lit
	local function watch(character: Model)
		character:GetAttributeChangedSignal("Pose"):Connect(function()
			local pose = character:GetAttribute("Pose")
			if (pose == nil or pose == "") and picked and not (Poses.Timed and Poses.Timed[picked]) and os.clock() - sent > 0.5 then pick(nil) end
		end)
		local humanoid = character:WaitForChild("Humanoid", 20)
		if humanoid then humanoid.Died:Connect(function() if ctx.modal.isOpen() then ctx.modal.close() end end) end
	end
	Poses.Timed = {}
	for _, emote in ipairs(ctx.list) do if emote.seconds then Poses.Timed[emote.id] = true end end
	if player.Character then task.spawn(watch, player.Character) end
	player.CharacterAdded:Connect(function(character)
		Poses.Hide()
		if ctx.modal.isOpen() then ctx.modal.close() end
		watch(character)
	end)
	player:GetAttributeChangedSignal("OnMachine"):Connect(function() if player:GetAttribute("OnMachine") == true then Poses.Hide() end end)
	return api
end
return Poses
