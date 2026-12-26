--[[ GymArcDoctorSpeed (GYM ARC, 26 Dec 2026, gym-arc-speed). Client add-on of GymArcDoctor: what a phone has to draw, spot by spot.
  Owner, 26 Dec: "I tested the game with a low end phone and it was laggy like 15 fps only"
  SPEED  triangles and draw calls per spot and script time per frame stay under the limits below, in phone mode at graphics level 2.
  Before Play, in Edit: workspace TestLowEnd = true, TestMobile = true, TestLodTier = 1 and settings().Rendering.QualityLevel =
  Enum.QualityLevel.Level02 (all back afterwards: nil, and the level it had). Then in Play, past the title, from the Client:
    return require(game.ReplicatedStorage.Tools.GymArcDoctorSpeed).Run()                 about 45 s
    return require(game.ReplicatedStorage.Tools.GymArcDoctorSpeed).Run({ off = true })   the repairs switched off: must FAIL
  A PC's numbers say nothing about a phone's fps: they only guard against drawing more again. The phone itself: ADMIN > Speed test. ]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local D = {}
-- { name, you stand here, the camera is here, and looks here, thousand triangles, draw calls }  (measured 26 Dec + about 15%)
D.Spots = {
	{ "street", Vector3.new(0, 3.5, 60), Vector3.new(0, 9, 60), Vector3.new(120, 6, 60), 450, 380 },
	{ "window", Vector3.new(0, 3.5, -30), Vector3.new(0, 7.5, -41), Vector3.new(0, 2.5, -24), 600, 690 },
	{ "hall long", Vector3.new(-60, 3.5, -20), Vector3.new(-60, 9, -20), Vector3.new(60, 4, -60), 1400, 720 },
	{ "benches", Vector3.new(-60, 3.5, 0), Vector3.new(-20, 8, -45), Vector3.new(0, 3, -80), 1250, 460 },
}
D.ScriptMs = 5
local SWITCHES = { "PhoneOff_Cull", "PhoneOff_Plates", "PhoneOff_Boards" }

function D.Run(opts: any?): string
	opts = opts or {}
	local player = Players.LocalPlayer
	if player:GetAttribute("PhoneWorld") ~= true then return "FAIL  SPEED  phone mode is not on (PhoneWorldClient is not running; see the top of this file)" end
	if player:GetAttribute("OnMachine") == true then return "FAIL  SPEED  get off the machine first" end
	local camera, character = workspace.CurrentCamera, player.Character
	local back, kind, lines, fails = character:GetPivot(), camera.CameraType, {}, 0
	local function out(ok: boolean, text: string)
		if not ok then fails += 1 end
		table.insert(lines, (if ok then "PASS" else "FAIL") .. "  SPEED  " .. text)
	end
	if opts.off then for _, name in SWITCHES do ReplicatedStorage:SetAttribute(name, true) end end
	local view: CFrame? = nil
	local ok, err = pcall(function()
		camera.CameraType = Enum.CameraType.Scriptable
		local beats = {}
		-- (other scripts turn the camera now and then: that alone read as 500k triangles more)
		RunService:BindToRenderStep("SpeedDoctor", Enum.RenderPriority.Last.Value + 10, function() if view then camera.CFrame = view end end)
		for _, s in D.Spots do
			character:PivotTo(CFrame.new(s[2]))
			view = CFrame.lookAt(s[3], s[4])
			task.wait(6) -- (the map streams in, far things go)
			local tris, draws, n = 0, 0, 60
			for _ = 1, n do
				RunService.Heartbeat:Wait()
				tris += Stats.SceneTriangleCount
				draws += Stats.SceneDrawcallCount
				table.insert(beats, Stats.HeartbeatTime * 1000)
			end
			tris, draws = tris / n / 1000, draws / n
			out(tris > 20 and tris <= s[5] and draws <= s[6], string.format("%s: %dk triangles, %d draw calls | want at most %dk and %d", s[1], tris, draws, s[5], s[6]))
		end
		table.sort(beats)
		local ms = beats[math.ceil(#beats / 2)]
		out(ms <= D.ScriptMs, string.format("scripts and physics: %.1f ms a frame on this PC | want at most %.1f", ms, D.ScriptMs))
	end)
	pcall(function() RunService:UnbindFromRenderStep("SpeedDoctor") end)
	if opts.off then for _, name in SWITCHES do ReplicatedStorage:SetAttribute(name, nil) end end
	camera.CameraType = if kind == Enum.CameraType.Scriptable then Enum.CameraType.Custom else kind
	if character.Parent then character:PivotTo(back) end
	if not ok then out(false, "broke off: " .. tostring(err)) end
	table.insert(lines, string.format("GymArcDoctorSpeed: %d PASS, %d FAIL", #lines - fails, fails))
	return table.concat(lines, "\n")
end
return D
