# Builds edits.json (multi_edit edits for ReplicatedStorage.Shared.UI.LimitedShop) and checks every old string is unique
import json, sys
E = []
def e(old, new): E.append({"old_string": old, "new_string": new})

# E1 keys: Escape always (the Roblox menu marks it processed), Backspace, gamepad B, and the Roblox menu opening
e("""	UserInputService.InputBegan:Connect(function(input, processed)
		if not open then return end
		if input.KeyCode == Enum.KeyCode.ButtonB or (input.KeyCode == Enum.KeyCode.Escape and not processed) then LimitedShop.Close() end
	end)
""", """	-- (10 Dec, URGENT "im stuck as this guy") an exit that always works: Esc (even when the Roblox menu took it), Backspace,
	-- gamepad B, and the Roblox menu opening all close the window AND give the camera back
	UserInputService.InputBegan:Connect(function(input, processed)
		if not open then return end
		local k = input.KeyCode
		if k == Enum.KeyCode.ButtonB or k == Enum.KeyCode.Escape or (k == Enum.KeyCode.Backspace and not processed) then LimitedShop.Close() end
	end)
	pcall(function()
		game:GetService("GuiService").MenuOpened:Connect(function() if open then LimitedShop.Close() end end)
	end)
""")

# E2 forward declare releaseStage next to stopStage
e("""---------------------------------------------------------------------------------------------------------------- stage
local function stopStage()
""", """---------------------------------------------------------------------------------------------------------------- stage
local releaseStage -- (10 Dec) stop the stage + give the camera / lighting back, whatever state the window is in (below)
local function stopStage()
""")

# E3 the camera hold lets go when the window is gone, hidden or the body is gone; an error lets go too
e("""	RunService:BindToRenderStep("LimitedShopCam", Enum.RenderPriority.Camera.Value + 2, function()
		local c = Workspace.CurrentCamera
		if not stage.camCF then return end
""", """	RunService:BindToRenderStep("LimitedShopCam", Enum.RenderPriority.Camera.Value + 2, function()
		local c = Workspace.CurrentCamera
		if not stage.camCF then return end
		-- (10 Dec, URGENT) never hold the camera without the window on screen and a body on the podium
		if not open or not (gui and gui.Enabled) or not (stage.body and stage.body.Parent) then
			stage.camCF = nil
			task.defer(function() if open then LimitedShop.Close() else releaseStage() end end)
			return
		end
""")

# E4 the pose loop: an error stops the pose only (the body stands still), never the exit
e("""	stage.conn = RunService.RenderStepped:Connect(function(dt)
		if not (stage.body and stage.body.Parent) then return end
		local calm = Theme.ReducedMotion()
""", """	local function poseStep(dt)
		if not (stage.body and stage.body.Parent) then return end
		local calm = Theme.ReducedMotion()
""")
e("""		if base then hrp.CFrame = base + Vector3.new(0, FLOAT_UP + FLOAT_AMP * math.sin(animT * 2 * math.pi / FLOAT_PERIOD), 0) end
		idlePose(joints, animT, kB)
	end)
end
""", """		if base then hrp.CFrame = base + Vector3.new(0, FLOAT_UP + FLOAT_AMP * math.sin(animT * 2 * math.pi / FLOAT_PERIOD), 0) end
		idlePose(joints, animT, kB)
	end
	stage.conn = RunService.RenderStepped:Connect(function(dt)
		local ok, err = pcall(poseStep, dt)
		if not ok then
			warn("[LimitedShop] pose: " .. tostring(err))
			if stage.conn then stage.conn:Disconnect() stage.conn = nil end
		end
	end)
end
""")

# E5 restoreCamera: with no saved camera, still never leave a Scriptable camera behind; releaseStage always works
e("""	local s = stage.cam
	if not s then return end
	cam.FieldOfView = s.fov
""", """	local s = stage.cam
	if not s then
		if cam.CameraType == Enum.CameraType.Scriptable then -- (10 Dec) nothing saved: back to the normal camera
			cam.CameraType = Enum.CameraType.Custom
			local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
			if h then cam.CameraSubject = h end
		end
		return
	end
	cam.FieldOfView = s.fov
""")
e("""	cam.CameraSubject = hum or s.subject
	stage.cam = nil
end
""", """	cam.CameraSubject = hum or s.subject
	stage.cam = nil
end
releaseStage = function()
	local okStop, errStop = pcall(stopStage)
	if not okStop then
		warn("[LimitedShop] stop: " .. tostring(errStop))
		stage.camCF = nil
		pcall(function() RunService:UnbindFromRenderStep("LimitedShopCam") end)
		if stage.conn then stage.conn:Disconnect() stage.conn = nil end
		if stage.body then pcall(stage.body.Destroy, stage.body) stage.body = nil end
	end
	local okCam, errCam = pcall(restoreCamera)
	if not okCam then
		warn("[LimitedShop] camera: " .. tostring(errCam))
		stage.cam = nil
		local cam = Workspace.CurrentCamera
		cam.CameraType = Enum.CameraType.Custom
		local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if h then cam.CameraSubject = h end
		player:SetAttribute("HideWorldSnow", nil)
	end
end
""")

# E6 paintPicked: a preview that fails closes the window (camera back) instead of leaving a held shot
e("""	-- the preview
	showOnStage(it)
end
""", """	-- the preview ((10 Dec, URGENT) any error = close the window, camera and lighting back)
	local okStage, errStage = pcall(showOnStage, it)
	if not okStage then
		warn("[LimitedShop] preview stage: " .. tostring(errStage))
		task.defer(LimitedShop.Close)
	end
end
""")

# E7 Open: a paint error closes it again
e("""	stage.forKey = nil
	paintAll()
""", """	stage.forKey = nil
	local okPaint, errPaint = pcall(paintAll)
	if not okPaint then
		warn("[LimitedShop] open: " .. tostring(errPaint))
		LimitedShop.Close()
		return false
	end
""")

# E8 Close: every step protected; closed already but a stage / camera hold left over = release it
e("""function LimitedShop.Close()
	if not open then return end
	open = false
	Kit.FreeScreen(modalHandle)
	stopStage()
	restoreCamera()
	if gui then gui.Enabled = false end
end
""", """function LimitedShop.Close()
	if not open then
		if stage.camCF or stage.body or stage.cam then releaseStage() end -- (10 Dec) a leftover hold is let go
		return
	end
	open = false
	pcall(Kit.FreeScreen, modalHandle)
	releaseStage()
	if gui then gui.Enabled = false end
end
""")

# E9 watchdog every second: window hidden by someone else = close; closed with a hold left = release
e("""		task.wait(1)
		if open then paintTiles() end
""", """		task.wait(1)
		if open and not (gui and gui.Enabled) then pcall(LimitedShop.Close) end -- (10 Dec) hidden from outside: close it
		if not open and (stage.camCF or stage.body) then pcall(releaseStage) end
		if open then pcall(paintTiles) end
""")

src = open(sys.argv[1], encoding="utf-8").read()
for i, x in enumerate(E, 1):
    n = src.count(x["old_string"])
    print("E%d matches %d" % (i, n))
    assert n == 1
    src = src.replace(x["old_string"], x["new_string"])
open(sys.argv[2], "w", encoding="utf-8").write(src)
json.dump(E, open("edits.json", "w", encoding="utf-8"), indent=1)
print("ok", len(E))
