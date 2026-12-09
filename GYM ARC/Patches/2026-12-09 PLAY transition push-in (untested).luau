local SES=game:GetService("ScriptEditorService")
local scr=game.StarterPlayer.StarterPlayerScripts.MenuClient
local src=SES:GetEditorSource(scr)
if not game:GetService("ServerStorage"):FindFirstChild("MenuClient_Before9DecSwoop") then
	local b=Instance.new("StringValue") b.Name="MenuClient_Before9DecSwoop" b.Value=src b.Parent=game:GetService("ServerStorage")
end
local function rep(o,n) local a,b=string.find(src,o,1,true) assert(a, "missing: "..string.sub(o,1,60)) assert(not string.find(src,o,b+1,true),"twice: "..string.sub(o,1,60)) src=string.sub(src,1,a-1)..n..string.sub(src,b+1) end
rep([===[Fade = 0.4, HudFade = 0.35, Slide = 0.35, FlyDown = 0.65 } -- (30 Nov review: the swoop under 0.65 s, was 1)]===],
[===[Fade = 0.4, HudFade = 0.35, Slide = 0.35, FlyDown = 1.3, -- (30 Nov review: 0.65; 9 Dec live study B10: that read as a
	-- straight cut to a busy HUD, so a 1.3 s push-in from a wide view of the spawn, the HUD landing with it)
	WidePull = 14, WideRise = 5, HudAt = 0.7 } -- (studs back / up for the wide view; the HUD fades in at 70% of the push-in)]===])
rep([===[local function fadeInHud()
	RunService.Heartbeat:Wait()
	for _, screen in ipairs(playerGui:GetChildren()) do
		-- (2 Nov: it faded in the intro cutscene's black cover = a black screen) a screen marked NoHudFade is left alone
		if screen:IsA("ScreenGui") and screen.Enabled and not NOT_HUD[screen.Name] and not screen:GetAttribute("NoHudFade") then
			for _, piece in ipairs(screen:GetChildren()) do
				if piece:IsA("GuiObject") and piece.Visible then Theme.Fade(piece, true, TIMING.HudFade) end
			end
		end
	end
end]===],
[===[-- (9 Dec, B10) `after` s: the HUD stays hidden (faded out at once: Theme.Fade records each piece's real look) while the
-- camera pushes in, then fades in, so PLAY no longer cuts straight to a full HUD
local function fadeInHud(after: number?)
	RunService.Heartbeat:Wait()
	local pieces = {}
	for _, screen in ipairs(playerGui:GetChildren()) do
		-- (2 Nov: it faded in the intro cutscene's black cover = a black screen) a screen marked NoHudFade is left alone
		if screen:IsA("ScreenGui") and screen.Enabled and not NOT_HUD[screen.Name] and not screen:GetAttribute("NoHudFade") then
			for _, piece in ipairs(screen:GetChildren()) do
				if piece:IsA("GuiObject") and piece.Visible then table.insert(pieces, piece) end
			end
		end
	end
	if after and after > 0 then
		for _, piece in ipairs(pieces) do Theme.Fade(piece, false, 0) end
		task.wait(after)
	end
	for _, piece in ipairs(pieces) do
		if piece.Parent then Theme.Fade(piece, true, TIMING.HudFade) end
	end
end

-- (9 Dec, B10) the push-in's first pose: back along the line from your character through the behind view, and a little
-- up; stopped 1.5 studs short of anything solid (the gym's walls and ceiling), never closer than the behind view itself
local function wideOf(view: CFrame, focus: Vector3, character: Model): CFrame
	local out = view.Position - focus
	local want = view.Position + out.Unit * TIMING.WidePull + Vector3.new(0, TIMING.WideRise, 0)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character }
	local hit = Workspace:Raycast(focus, want - focus, params)
	local pos = want
	if hit then
		local reach = math.max((hit.Position - focus).Magnitude - 1.5, out.Magnitude)
		pos = focus + (want - focus).Unit * reach
	end
	return CFrame.lookAt(pos, focus)
end]===])
rep([===[	local behindView = nil
	if rootPart and rootPart:IsA("BasePart") then
		local height = character:GetExtentsSize().Y
		local behind = rootPart.CFrame * CFrame.new(0, height * 0.45, math.max(11, height * 1.9))
		behindView = CFrame.lookAt(behind.Position, rootPart.Position + Vector3.new(0, height * 0.25, 0))
	end]===],
[===[	local behindView, focus = nil, nil
	if rootPart and rootPart:IsA("BasePart") then
		local height = character:GetExtentsSize().Y
		local behind = rootPart.CFrame * CFrame.new(0, height * 0.45, math.max(11, height * 1.9))
		focus = rootPart.Position + Vector3.new(0, height * 0.25, 0)
		behindView = CFrame.lookAt(behind.Position, focus)
	end
	local swoop = MenuFlyover.Running() and behindView ~= nil]===])
rep([===[	if MenuFlyover.Running() and behindView then
		-- (prompt 60) the camera swoops down from the flyover to behind your character, then it's yours
		MenuFlyover.FlyTo(behindView, TIMING.FlyDown, handBack)]===],
[===[	if swoop and behindView and focus and character then
		-- (prompt 60) the camera swoops down from the flyover to behind your character, then it's yours
		-- (9 Dec, B10) the flyover shot is often outside and the spawn inside: the straight 0.65 s lerp went through the
		-- walls and read as a cut. Under the loading screen's fade the camera jumps to a wide view of the spawn, then
		-- pushes in to behind your character.
		MenuFlyover.Stop()
		camera.CameraType = Enum.CameraType.Scriptable
		camera.CFrame = wideOf(behindView, focus, character)
		MenuFlyover.FlyTo(behindView, TIMING.FlyDown, handBack)]===])
rep([===[	UIBus.MenuClosed:Fire()
	task.spawn(fadeInHud)]===],
[===[	UIBus.MenuClosed:Fire()
	task.spawn(fadeInHud, if swoop then TIMING.FlyDown * TIMING.HudAt else nil)]===])
local f,err=loadstring(src) if not f then return "COMPILE FAIL: "..tostring(err) end
SES:UpdateSourceAsync(scr,function() return src end) return "OK "..#src
