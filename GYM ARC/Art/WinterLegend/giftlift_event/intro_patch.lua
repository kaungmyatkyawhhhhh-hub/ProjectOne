-- GIFT LIFT full event (10 Dec, owner approved; master list 164 + test findings 56/75/76). Inserted into MegaLiftClient
-- right before `local function changed()`.
-- (1) THE FLY-OVER INTRO: when a round opens (state "join"), ONCE a session, 6 s, letterboxed (Shared/VFX/Cine bars + warm
--     grade), 3 big two-word captions, tap anywhere to skip. Overstimulated-kid sim (Calc/giftlift_overstim_sim.py):
--     every round = 11 s overload / 30 min and 40% of 7-year-olds miss a key line; once a session + the countdown card
--     after it + 2-word captions + the HUD away at the burst = 0.4 s and 6%. Never in the tutorial or the quiet start,
--     never on a machine seat or already at the rig, never over another moment (UIBus.MomentFree; holds the gate itself
--     with UIBus.OwnMomentUntil so toasts and cards wait).
local CineOk, Cine = pcall(require, Shared.VFX.Cine)
local introDone, introOn = false, false
local CAPTIONS = { "GIANT GIFT!", "STAND HERE!", "TAP TOGETHER!" }
local function playIntro()
	if introDone or introOn or not CineOk then return end
	if UIBus.InTutorial() or (UIBus.InQuietStart and UIBus.InQuietStart()) then return end
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not hum or not root or hum.Sit or (root.Position - padPos()).Magnitude < 40 then return end
	local t0 = os.clock()
	while not UIBus.MomentFree("GiftLiftIntro") do
		if os.clock() - t0 > 4 or attr("LiftState") ~= "join" then return end -- (the round won't wait: skip it this time)
		task.wait(0.2)
	end
	UIBus.TakeMoment("GiftLiftIntro")
	introDone, introOn = true, true
	local LENGTH = 6
	UIBus.OwnMomentUntil = os.clock() + LENGTH + 0.5
	local camera = Workspace.CurrentCamera
	local oldType = camera.CameraType
	local present = rig:FindFirstChild("Present")
	local box = present and present:FindFirstChild("Box")
	local focus = if box then box.Position else padPos() + Vector3.new(0, 6, 0)
	local look = rig:GetPivot().LookVector * Vector3.new(1, 0, 1)
	look = if look.Magnitude > 0.1 then look.Unit else Vector3.new(0, 0, -1)
	local side = look:Cross(Vector3.yAxis)
	-- three shots, each a slow drift (from, to, what it looks at)
	local shots = {
		{ focus + look * 70 + Vector3.new(0, 42, 0), focus + look * 55 + Vector3.new(0, 32, 0), focus },               -- the yard from high
		{ padPos() + side * 22 + Vector3.new(0, 7, 0), padPos() + side * 17 + look * 6 + Vector3.new(0, 6, 0), padPos() + Vector3.new(0, 4, 0) }, -- the pad + its beam
		{ focus + look * 16 + side * 6 + Vector3.new(0, 3, 0), focus + look * 12 - side * 6 + Vector3.new(0, 5, 0), focus }, -- the present, close
	}
	local gui = New("ScreenGui", { Name = "GiftLiftIntro", DisplayOrder = 60, IgnoreGuiInset = true, ResetOnSpawn = false, Parent = playerGui })
	local scene = Cine.Open(gui, "warm")
	local caption = Kit.Text({ Name = "Caption", Text = "", Font = "Display", TextSize = 44, TextColor3 = GOLD, AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1 - Cine.Bar, -16), Size = UDim2.new(0.9, 0, 0, 54), ZIndex = 22, Parent = gui })
	Kit.Text({ Name = "Skip", Text = "TAP TO SKIP", Font = "Title", TextSize = 14, TextColor3 = Color3.fromHex("#C9C3CF"), AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -18, 1 - Cine.Bar / 2, 0), Size = UDim2.fromOffset(140, 18), TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 22, Parent = gui })
	local skipped = false
	local hit = New("TextButton", { Name = "TapToSkip", Text = "", BackgroundTransparency = 1, AutoButtonColor = false, Size = UDim2.fromScale(1, 1),
		ZIndex = 30, Parent = gui })
	hit.Activated:Connect(function() skipped = true end)
	camera.CameraType = Enum.CameraType.Scriptable
	local start = os.clock()
	local shown = 0
	while not skipped and os.clock() - start < LENGTH and player.Character == char do
		local t = os.clock() - start
		local i = math.min(3, math.floor(t / 2) + 1)
		local a = (t - (i - 1) * 2) / 2
		local shot = shots[i]
		local pos = shot[1]:Lerp(shot[2], a * a * (3 - 2 * a))
		camera.CFrame = CFrame.lookAt(pos, shot[3])
		camera.Focus = CFrame.new(shot[3])
		if i ~= shown then
			shown = i
			caption.Text = CAPTIONS[i]
			if not Theme.ReducedMotion() then
				caption.TextSize = 36
				TweenService:Create(caption, TweenInfo.new(0.25, Enum.EasingStyle.Back), { TextSize = 44 }):Play()
			end
		end
		RunService.RenderStepped:Wait()
	end
	caption.Text = ""
	camera.CameraType = if oldType == Enum.CameraType.Scriptable then Enum.CameraType.Custom else oldType
	scene:Close()
	gui:Destroy()
	introOn = false
	UIBus.OwnMomentUntil = os.clock()
end
