-- Every Edit step that built the staged GUI layout (_G.guiStage), in order, copied from the session. Steps after 17:36 UTC are the rejected IRON HOUSE skin.

--=== 2026-12-22T17:06:49.218Z ===
_G.guiStage=_G.guiStage or {t=1}
local o={}
local UI=game.ReplicatedStorage.Shared.UI local PS=game.StarterPlayer.StarterPlayerScripts
local function lines(s,a,b,w) o[#o+1]="=== "..s.Name local i=0 for l in (s.Source.."\n"):gmatch("(.-)\n") do i+=1 if i>=a and i<=b then o[#o+1]=i..": "..l:sub(1,w or 210) end end end
lines(PS.MachineSignsClient,740,808)
local C=require(game.ReplicatedStorage.Shared.Config.UI)
local k={} for n in C.Icon3D do k[#k+1]=n end table.sort(k) o[#o+1]="Icon3D: "..table.concat(k," ")
k={} for n in C.IconArt do k[#k+1]=n end table.sort(k) o[#o+1]="IconArt: "..table.concat(k," ")
local pat={"SoftGlow","glow_4dec","Change Weight","CHANGE WEIGHT","PlatesOpen","TopTiles","TopHome","TopSettings","TopDaily","TopPlayers","HeroShot","HideOwn","GoTrain","rightCollapsed","SetCollapsed"}
for _,s in game:GetDescendants() do local ok,is=pcall(function() return s:IsA("LuaSourceContainer") end) if ok and is and not s:GetFullName():find("ServerStorage.*Backup") then local i=0 for l in (s.Source.."\n"):gmatch("(.-)\n") do i+=1 local c=l:gsub("%-%-.*","") for _,p in pat do if c:find(p,1,true) then o[#o+1]=s.Name..":"..i..": "..c:gsub("^%s+",""):sub(1,190) break end end end end end
return table.concat(o,"\n"):sub(1,26000)

--=== 2026-12-22T17:06:50.512Z ===
return "persist="..tostring(_G.guiStage and _G.guiStage.t).."\n"..game.StarterPlayer.StarterPlayerScripts.TrainerCameraFade.Source:sub(1,6000)

--=== 2026-12-22T17:08:00.127Z ===
local PS=game.StarterPlayer.StarterPlayerScripts
_G.guiStage=_G.guiStage or {}
_G.guiStage.show=[==[
-- (10 Dec, MASTER step 2, owner: "Physique shows grey mannequins, not my avatar"; founder: no ViewportFrame in GYM ARC UI,
-- "laggy and no good lighting") the window shows YOUR REAL character: the camera moves so you stand inside the window's
-- stage. Everything comes back on close. Not while on a machine (the lift camera owns it) or in a cutscene.
-- (22 Dec, GUI redo) the whole body always fits the stage, on any screen: the camera is aimed so your middle lands on the
-- stage's middle, from the first angle that nothing stands in; your trainers step out (UIBus.HeroShot, TrainerCameraFade).
local showcase = nil
local ANGLES = { 25, -25, 8, 42, -42, 60, -60, 80, -80 }
local SHOT_FOV = 45
-- your body's size without held items and auras: the limbs, plus room for the hair
local function bodyBox(character: Model, root: BasePart): (Vector3, number, number)
	local low, high, wide = math.huge, -math.huge, 1
	for _, part in ipairs(character:GetChildren()) do
		if part:IsA("BasePart") and part ~= root then
			local p = root.CFrame:PointToObjectSpace(part.Position)
			local half = part.Size * 0.5
			low, high = math.min(low, p.Y - half.Y), math.max(high, p.Y + half.Y)
			wide = math.max(wide, math.abs(p.X) + half.X)
		end
	end
	if low > high then low, high = -3, 2 end
	high += (high - low) * 0.12
	return Vector3.new(0, (low + high) / 2, 0), high - low, wide * 2
end
local function startShowcase()
	if showcase then return end
	local camera = workspace.CurrentCamera
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not camera or not root or player:GetAttribute("OnMachine") == true or camera.CameraType == Enum.CameraType.Scriptable then return end
	local RunService = game:GetService("RunService")
	local facing = root.CFrame.LookVector * Vector3.new(1, 0, 1)
	facing = if facing.Magnitude > 0.1 then facing.Unit else Vector3.new(0, 0, -1)
	local middle, tall, wide = bodyBox(character, root)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character, workspace:FindFirstChild("LocalTrainers") }
	stage.Visible = true
	local backdrop = modal.gui:FindFirstChild("Backdrop") :: GuiObject
	-- the stage as shares of the screen
	local function stageRect(gui: GuiObject): (Vector2, Vector2)
		local screen = backdrop.AbsoluteSize
		return (gui.AbsolutePosition - backdrop.AbsolutePosition) / screen, gui.AbsoluteSize / screen
	end
	local dir, distance, fov = nil, 0, SHOT_FOV
	local function choose()
		local _, size = stageRect(stageView)
		local screen = backdrop.AbsoluteSize
		-- the height of the world the whole screen must show, so the body fills 88% of the stage and never more
		local need = math.max(tall / (size.Y * 0.88), wide / (size.X * 0.88) * screen.Y / screen.X)
		local want = need / (2 * math.tan(math.rad(SHOT_FOV) / 2))
		local target = root.Position + middle
		local best, bestFree = nil, 0
		for _, angle in ipairs(ANGLES) do
			local d = CFrame.fromAxisAngle(Vector3.yAxis, math.rad(angle)) * facing
			local side = d:Cross(Vector3.yAxis) * wide * 0.45
			local free = want
			for _, from in ipairs({ target, target + Vector3.yAxis * tall * 0.4, target - Vector3.yAxis * tall * 0.4, target + side, target - side }) do
				local hit = workspace:Raycast(from, d * (want + 1), params)
				if hit then free = math.min(free, math.max(hit.Distance - 0.8, 0)) end
			end
			if free > bestFree + 0.25 then best, bestFree = d, free end
			if free >= want then break end
		end
		dir = best or facing
		distance = math.max(bestFree, 4)
		fov = math.clamp(math.deg(2 * math.atan(need / (2 * distance))), 20, 85)
	end
	choose()
	local function view(): CFrame?
		local r = character.Parent and character:FindFirstChild("HumanoidRootPart")
		if not r then return nil end
		local target = r.Position + middle
		local pos, size = stageRect(stageView)
		local screen = backdrop.AbsoluteSize
		local t = math.tan(math.rad(fov) / 2)
		local ray = Vector3.new((2 * (pos.X + size.X / 2) - 1) * t * screen.X / screen.Y, (1 - 2 * (pos.Y + size.Y / 2)) * t, -1)
		return CFrame.lookAt(target + dir * distance, target) * CFrame.lookAt(Vector3.zero, ray):Inverse()
	end
	showcase = { type = camera.CameraType, cframe = camera.CFrame, fov = camera.FieldOfView, position = modal.group.Position }
	UIBus.HeroShot = true
	camera.CameraType = Enum.CameraType.Scriptable
	local from, fromFov, started = camera.CFrame, camera.FieldOfView, os.clock()
	local still = Theme.ReducedMotion and Theme.ReducedMotion()
	local shownAt = nil
	local function step()
		-- the stage and the panel together sit in the middle (a resize puts the panel back in the middle by itself)
		local place = UDim2.new(0.5, STAGE_W * Kit.PanelScale / 2, 0.5, modal.group.Position.Y.Offset)
		if modal.group.Position ~= place then modal.group.Position = place end
		local pos, size = stageRect(stage)
		local rects = { { 0, 0, 1, pos.Y }, { 0, pos.Y + size.Y, 1, 1 - pos.Y - size.Y }, { 0, pos.Y, pos.X, size.Y }, { pos.X + size.X, pos.Y, 1 - pos.X - size.X, size.Y } }
		for i, r in ipairs(rects) do
			shades[i].Position = UDim2.fromScale(r[1], r[2])
			shades[i].Size = UDim2.fromScale(math.max(r[3], 0), math.max(r[4], 0))
			shades[i].Visible = true
		end
		backdrop.BackgroundTransparency = 1
		local vignette = modal.root:FindFirstChild("Vignette")
		if vignette and vignette:IsA("CanvasGroup") then vignette.GroupTransparency = 1 end
		local blur = game:GetService("Lighting"):FindFirstChild("ModalBlur")
		if blur then blur.Size = 0 end
		-- (a new window size: a new distance)
		if shownAt ~= backdrop.AbsoluteSize then
			shownAt = backdrop.AbsoluteSize
			choose()
		end
		local cf = view()
		if not cf then return end
		local a = if still then 1 else math.clamp((os.clock() - started) / 0.4, 0, 1)
		a = 1 - (1 - a) ^ 2
		camera.CFrame = from:Lerp(cf, a)
		camera.FieldOfView = fromFov + (fov - fromFov) * a
	end
	step()
	RunService:BindToRenderStep("PhysiqueShot", Enum.RenderPriority.Camera.Value + 10, step)
end
local function stopShowcase()
	local s = showcase
	if not s then return end
	showcase = nil
	UIBus.HeroShot = false
	game:GetService("RunService"):UnbindFromRenderStep("PhysiqueShot")
	local camera = workspace.CurrentCamera
	if camera then
		camera.CameraType = if s.type == Enum.CameraType.Scriptable then Enum.CameraType.Custom else s.type
		camera.FieldOfView = s.fov
	end
	for _, shade in ipairs(shades) do shade.Visible = false end
	stage.Visible = false
	modal.group.Position = s.position
end
]==]
return #PS.StatsClient.Source, #_G.guiStage.show, PS.TrainerCameraFade.Source:sub(6000)

--=== 2026-12-22T17:08:27.497Z ===
_G.guiStage=_G.guiStage or {}
_G.guiStage.page=[==[
-- (22 Dec, GUI redo round 2, rated 8 against 4.5) left: a stage your real character stands in (startShowcase below), with
-- your height under it; right: the next Growth Spurt and its %, the six groups with a picture and their own %, WEAKEST
-- FIRST (that one glows), and one ember button that takes you to a machine for it. No grades, no grey figure.
local Loadline = require(Shared.UI.Loadline)
local TEAL = Color3.fromHex("#4FE3C4")
Theme.SetButtonStyle(modal.closeButton, "Quiet") -- (brief: ember = the picked tab and the one main action only)
local GROUP_ART = table.clone(require(Config.RunCards).Art.Types)
GROUP_ART.Shoulders = "SHOULDER_ART_ID" -- (the run card one shows a back; this one lights the two shoulders)
local goalBox = New("Frame", { Name = "Body", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 56), Parent = pages.Muscles })
local goalTitle = Kit.Title({ Name = "Title", Text = "", TextSize = 22, Upper = true, Position = UDim2.fromOffset(0, 0), Size = UDim2.new(1, -84, 0, 30),
	TextXAlignment = Enum.TextXAlignment.Left, Parent = goalBox })
Kit.Fit(goalTitle, 22, 16)
local goalPct = Kit.Number({ Name = "Pct", Text = "", TextSize = 26, TextColor3 = TEAL, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0),
	Size = UDim2.fromOffset(80, 30), TextXAlignment = Enum.TextXAlignment.Right, Parent = goalBox })
goalPct:SetAttribute("KeepColor", true)
-- (the first-open tour points at "Body.GrowthSpurt": Config/Guides)
local _, setGoalBar = Kit.Bar(TEAL, { Name = "GrowthSpurt", Position = UDim2.fromOffset(0, 33), Size = UDim2.new(1, 0, 0, 18), Parent = goalBox })

local grid = New("Frame", { Name = "Right", BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 62), Size = UDim2.new(1, 0, 1, -62 - 58), Parent = pages.Muscles }, {
	New("UIGridLayout", { CellSize = UDim2.new(0.5, -4, 1 / 3, -6), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
})
local goTrain -- (below)
local cards = {}
for index, spec in ipairs(CARDS) do
	local card = New("TextButton", { Name = spec.id, LayoutOrder = index, Text = "", AutoButtonColor = false, Parent = grid })
	Loadline.Skin(card, "card")
	local art = New("ImageLabel", { Name = "Art", BackgroundTransparency = 1, Image = GROUP_ART[spec.group], ScaleType = Enum.ScaleType.Crop, AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 5, 0.5, 0), Size = UDim2.new(1, -10, 1, -10), SizeConstraint = Enum.SizeConstraint.RelativeYY, Parent = card },
		{ New("UICorner", { CornerRadius = UDim.new(0, 3) }) })
	-- everything right of the picture (the picture is as wide as the card is tall)
	local info = New("Frame", { Name = "Info", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = card })
	local function fit()
		local share = card.AbsoluteSize.Y / math.max(card.AbsoluteSize.X, 1)
		Kit.Layout.Set(info, "Position", UDim2.new(share, 4, 0, 0))
		Kit.Layout.Set(info, "Size", UDim2.new(1 - share, -14, 1, 0))
	end
	card:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() Kit.Layout.Dirty(fit) end)
	Kit.Layout.Dirty(fit)
	local name = Kit.Title({ Name = "Label", Text = spec.id, TextSize = 17, Upper = true, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 0.55),
		Size = UDim2.new(1, -48, 0, 22), TextXAlignment = Enum.TextXAlignment.Left, Parent = info })
	Kit.Fit(name, 17, 13)
	local pct = Kit.Number({ Name = "Pct", Text = "", TextSize = 17, AnchorPoint = Vector2.new(1, 1), Position = UDim2.fromScale(1, 0.55),
		Size = UDim2.fromOffset(48, 22), TextXAlignment = Enum.TextXAlignment.Right, Parent = info })
	pct:SetAttribute("KeepColor", true)
	local _, setBar = Kit.Bar(TEAL, { Name = "Bar", Position = UDim2.new(0, 0, 0.6, 0), Size = UDim2.new(1, 0, 0, 12), Parent = info }, { outline = 1 })
	-- the one to train next: a teal edge (a slice image, soft) round the whole card
	local ring = New("UIStroke", { Name = "Next", Color = TEAL, Thickness = 2, Transparency = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = card })
	local glow = nil
	pcall(function() glow = Loadline.Depth(card, TEAL, 1, 0, 12, 1) end)
	card.Activated:Connect(function() if goTrain then goTrain(spec.group) end end)
	cards[spec.id] = { card = card, setBar = setBar, pct = pct, spec = spec, ring = ring, glow = glow }
end
-- the one main action: TAP TO GROW when a Growth Spurt is ready, else TRAIN <the weakest group>
local trainButton, trainLabel = Loadline.Button("Train", { Name = "Train", AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1),
	Size = UDim2.new(1, 0, 0, 50), Parent = pages.Muscles }, { kind = "primary", height = 50, textSize = 24 })
trainButton:SetAttribute("MainCTA", true)
local trainGroup, growReady = nil, false

-- the stage: a frame round the left of the screen where the camera puts you (only while the showcase runs)
local stage = New("Frame", { Name = "Stage", BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromOffset(0, 0), Size = UDim2.new(0, STAGE_W, 1, 0),
	Active = true, Visible = false, Parent = modal.group }, {
	New("UIStroke", { Color = Color3.fromHex("#49525B"), Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
})
local stageView = New("Frame", { Name = "View", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, -STAGE_FOOT), Parent = stage })
local stageFoot = New("Frame", { Name = "You", AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, STAGE_FOOT), Parent = stage })
Loadline.Skin(stageFoot, "panel")
local heightLabel = Kit.Number({ Name = "Height", Text = "", TextSize = 32, Position = UDim2.fromOffset(16, 0), Size = UDim2.new(0.5, -16, 1, 0),
	TextXAlignment = Enum.TextXAlignment.Left, Parent = stageFoot })
local spurtLabel = Kit.Title({ Name = "Spurt", Text = "", TextSize = 20, Upper = true, TextColor3 = TEAL, Position = UDim2.fromScale(0.5, 0), Size = UDim2.new(0.5, -16, 1, 0),
	TextXAlignment = Enum.TextXAlignment.Right, Parent = stageFoot })
spurtLabel:SetAttribute("KeepColor", true)
Kit.Fit(spurtLabel, 20, 14)
-- the room round the window goes dark; the stage stays clear (four shades, not a full backdrop: that dimmed you too)
local shades = {}
for i = 1, 4 do
	shades[i] = New("Frame", { Name = "Shade" .. i, BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.38, BorderSizePixel = 0, Visible = false, ZIndex = 0, Parent = modal.gui })
end
]==]
_G.guiStage.refresh=[==[
		local maxedWords = nil -- (at the last Growth Spurt: what comes next)
		if progress.maxed and not altersOn then
			local HallOfFame = require(Config.HallOfFame)
			local stars = HallOfFame.StarsOf(data)
			maxedWords = if HallOfFame.CanEnter(data) then "Next: the Hall of Fame" elseif stars > 0 then "Next: " .. HallOfFame.StarText(stars + 1) else nil
		end
		-- the six groups, WEAKEST FIRST, each with its own share of the next goal
		local order = {}
		for index, group in ipairs(Muscles.Groups) do
			local c = cards[group.id]
			local groupSum = 0
			for _, muscle in ipairs(group.muscles) do groupSum += math.clamp(looks[muscle.id] or 0, 0, 1) end
			local share = groupSum / math.max(#group.muscles, 1)
			if spurtGoal then
				share = math.clamp(Muscles.Shown(math.min(math.max(spurtGoal.groups[group.id] or 0, 0), spurtGoal.required)) / spurtNeed, 0, 1)
			end
			c.setBar(share)
			c.pct.Text = math.floor(share * 100) .. "%"
			table.insert(order, { c = c, share = share, group = group, index = index })
		end
		table.sort(order, function(a, b)
			if math.abs(a.share - b.share) > 1e-6 then return a.share < b.share end
			return a.index < b.index
		end)
		local ready = progress.ready and not progress.maxed
		local total = 0
		for i, entry in ipairs(order) do
			local nextUp = i == 1 and not ready and entry.share < 1
			entry.c.card.LayoutOrder = i
			entry.c.ring.Transparency = if nextUp then 0.1 else 1
			if entry.c.glow then entry.c.glow.Transparency = if nextUp then 0.45 else 1 end
			entry.c.pct.TextColor3 = if nextUp then TEAL else Theme.TextColor.Primary
			total += entry.share
		end
		-- (10 Dec, founder) ONE source for the big number: the same share as the HUD strip
		local share = if spurtGoal then GrowthSpurts.Share(spurtGoal, Muscles.Groups) else total / #Muscles.Groups
		goalTitle.Text = if ready then "Ready to grow!" elseif progress.maxed then (maxedWords or "Your full physique") else string.format("Grow to spurt %d", (data.growthSpurts or 0) + 1)
		goalPct.Text = math.floor(share * 100) .. "%"
		setGoalBar(share)
		growReady = ready
		trainGroup = order[1].group.id
		trainLabel.Text = if ready then "TAP TO GROW" else "TRAIN " .. string.upper(order[1].group.name)
		heightLabel.Text = GrowthSpurts.FormatHeight(GrowthSpurts.ShownHeight(data), true)
		spurtLabel.Text = "Spurt " .. (data.growthSpurts or 0)
]==]
return #_G.guiStage.page,#_G.guiStage.refresh

--=== 2026-12-22T17:08:40.928Z ===
local S=game.StarterPlayer.StarterPlayerScripts.StatsClient.Source
assert(#S==54354,"changed")
local L=string.split(S,"\n") local o={}
local function r(a,b) for i=a,b do o[#o+1]=L[i] end end
local function t(s) for _,l in string.split((s:gsub("^\n",""):gsub("\n$","")),"\n") do o[#o+1]=l end end
local G=_G.guiStage
r(1,3)
t([[-- (22 Dec 2026, GUI redo round 2) the Muscles tab is new: your real character on a stage at the left, the next Growth Spurt's
-- %, the six groups weakest first with a picture and a %, and ONE ember button (TRAIN <weakest> / TAP TO GROW). The grade
-- letters, the grey figure and the LABELS button are gone (STATS in the MORE menu shows the labels). Older notes:]])
r(4,43)
t([[local W, H = 520, 330 -- the panel (mockup px)
local STAGE_W, STAGE_FOOT = 310, 58 -- the stage at its left, and the strip with your height under it]])
r(48,55) r(69,84)
local m=L[85]:gsub("height = H,","height = H, maxHeight = 420, noTitleArt = true,") assert(m~=L[85]) o[#o+1]=m
r(86,98) t("-- the stats labels (the Stats tile in the MORE menu)") r(101,105) r(107,122)
t(G.page) t("") r(193,193) t("") r(270,450) r(452,489) t(G.refresh) r(595,646) t(G.show) r(724,764)
t([[trainButton.Activated:Connect(function()
	if growReady and not GrowthSpurts.IsMaxed(ClientData.Get().growthSpurts) then
		closeMuscles()
		require(Shared.VFX.GrowthFX).Play({ onGrow = function() Remotes.PlayerAction:FireServer("GrowthSpurt") end })
	elseif trainGroup then
		goTrain(trainGroup)
	end
end)
-- to a machine for this group (ProgressClient owns the way there: the same trip as "Train next" GO)
function goTrain(group: string)
	closeMuscles()
	if UIBus.GoTrain then UIBus.GoTrain(group) end
end]])
r(770,773) r(778,#L)
local s=table.concat(o,"\n")
s=s:gsub("local labelsButton\n","") s=s:gsub("local BodyFigure = require%(Shared.UI.BodyFigure%)\n","")
G.StatsClient=s
local f,e=loadstring(s)
-- globals check
local out={#s, tostring(f~=nil), tostring(e)}
for _,w in {"labelsButton","BodyFigure","buildButton","figure","gradeFor","PHYSIQUES","sizeLabel","goalCard","BODY_W","groupGrade","flashRow"} do local i=0 for l in (s.."\n"):gmatch("(.-)\n") do i+=1 local c=l:gsub("%-%-.*","") if c:find("%f[%w_]"..w.."%f[^%w_]") then out[#out+1]=w.." "..i..": "..c:sub(1,120) end end end
return table.concat(out,"\n")

--=== 2026-12-22T17:09:50.758Z ===
_G.guiStage.StatsClient=_G.guiStage.StatsClient:gsub("SHOULDER_ART_ID","rbxassetid://85123840279331")
local o={tostring(_G.guiStage.StatsClient:find("85123840279331")~=nil)}
local UI=game.ReplicatedStorage.Shared.UI local PS=game.StarterPlayer.StarterPlayerScripts
for _,root in {PS,UI} do for _,s in root:GetDescendants() do if s:IsA("LuaSourceContainer") then local i=0 for l in (s.Source.."\n"):gmatch("(.-)\n") do i+=1 local c=l:gsub("%-%-.*","") if c:find("TestInput") or c:find("function Layout%.") or c:find("function Kit%.Input") or c:find("AddTile") or (c:find("IsHidden") and s.Name~="SideMenu") then o[#o+1]=s.Name..":"..i..": "..c:gsub("^%s+",""):sub(1,170) end end end end end
o[#o+1]="=== TopBar" o[#o+1]=UI.TopBar.Source
return table.concat(o,"\n")

--=== 2026-12-22T17:11:08.843Z ===
local G=_G.guiStage local UI=game.ReplicatedStorage.Shared.UI
local log={}
G.rep=function(s,old,new,tag)
	local a,b=s:find(old,1,true) if not a then log[#log+1]="MISSING "..(tag or old:sub(1,60)) return s end
	if s:find(old,b+1,true) then log[#log+1]="TWICE "..(tag or old:sub(1,60)) return s end
	return s:sub(1,a-1)..new..s:sub(b+1)
end
-- replace from marker a up to (not including) marker b
G.span=function(s,a,b,new)
	local i=s:find(a,1,true) if not i then log[#log+1]="MISSING-A "..a:sub(1,60) return s end
	local j=s:find(b,i+1,true) if not j then log[#log+1]="MISSING-B "..b:sub(1,60) return s end
	return s:sub(1,i-1)..new..s:sub(j)
end
local rep,span=G.rep,G.span
local s=UI.MachineHud.Source
G.orig=G.orig or {} G.orig.MachineHud=s
-- 1 weight plate button
s=span(s,[[	hud.rackOpen, hud.rackLabel = Kit.Button("Flat", "Change Weight", {]],[[	hud.zoneLabel = tierText]],[==[
	-- (22 Dec, GUI redo round 2) the whole weight plate bottom-right ("315 LB | CHANGE", hud.readout below) is this one button
	hud.rackOpen = New("TextButton", { Name = "PlatesOpen", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 1),
		Visible = false, ZIndex = 5, Size = UDim2.fromOffset(200, 50), Parent = stack })
	hud.rackLabel = Kit.Title({ Name = "Text", Text = "CHANGE", TextSize = 17, TextColor3 = Color3.new(1, 1, 1), AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0), Size = UDim2.fromOffset(80, 24), TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 6, Parent = hud.rackOpen })
	hud.rackLabel:SetAttribute("KeepColor", true)
	Theme.BindPress(hud.rackOpen)
]==])
-- 2 readout
s=rep(s,[[Size = UDim2.fromOffset(240, MachineHud.ReadoutH), Parent = stack })]],[==[Size = UDim2.fromOffset(300, 126), Parent = stack })
		-- (22 Dec) a soft dark shade behind the big count (white words on a bright floor), and the plate the weight sits on
		New("ImageLabel", { Name = "Shade", BackgroundTransparency = 1, Image = UIConfig.SoftGlow, ImageColor3 = Color3.new(0, 0, 0), ImageTransparency = 0.3,
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 50, 0, 44), Size = UDim2.fromOffset(300, 170), ZIndex = 0, Parent = readout })
		local plate = frame({ Name = "WeightPlate", AnchorPoint = Vector2.new(1, 1), Position = UDim2.fromScale(1, 1), Size = UDim2.fromOffset(200, 50), Parent = readout })
		require(script.Parent.Loadline).HudPlate(plate, true)
		New("Frame", { Name = "Divider", BorderSizePixel = 0, BackgroundColor3 = Color3.fromHex("#59616A"), AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(1, -108, 0.5, 0), Size = UDim2.new(0, 1, 1, -22), ZIndex = 3, Parent = plate })]==],"readout size")
s=rep(s,[[		lbLine:GetPropertyChangedSignal("TextBounds"):Connect(function() if hud.placeReadout then hud.placeReadout() end end)]],[==[
		lbLine.Name, lbLine.Parent, lbLine.ZIndex = "Weight", plate, 3
		lbLine.AnchorPoint, lbLine.Position = Vector2.new(0, 0.5), UDim2.new(0, 16, 0.5, 0)
		lbLine.Size, lbLine.AutomaticSize = UDim2.fromOffset(0, 32), Enum.AutomaticSize.X
		repsLine.AnchorPoint, repsLine.Size, repsLine.TextSize, repsLine.ZIndex = Vector2.new(1, 0.5), UDim2.fromOffset(300, 74), 28, 3
		repsLine.TextYAlignment = Enum.TextYAlignment.Bottom
		repsLine:FindFirstChildOfClass("UIStroke").Thickness = 2.4
		local function again() if hud.placeReadout then Layout.Dirty(hud.placeReadout) end end
		lbLine:GetPropertyChangedSignal("AbsoluteSize"):Connect(again)
		hud.rackOpen:GetPropertyChangedSignal("Visible"):Connect(again)
		-- the coins this rep paid: a short "+12" over the word REPS (MachineHud's card loop below calls it)
		local cash = New("Frame", { Name = "Cash", BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 1), Size = UDim2.fromOffset(110, 24), Visible = false, ZIndex = 4, Parent = readout }, {
			New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right, VerticalAlignment = Enum.VerticalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4) }),
		})
		local cashText = New("TextLabel", { Name = "Text", LayoutOrder = 1, BackgroundTransparency = 1, FontFace = bold, TextSize = 20, TextColor3 = Color3.fromHex("#FFCA42"), Text = "",
			AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 24), ZIndex = 4, Parent = cash }, { New("UIStroke", { Color = Color3.fromHex("#141414"), Thickness = 1.8 }) })
		cashText:SetAttribute("KeepColor", true)
		local cashCoin = New("ImageLabel", { Name = "Coin", LayoutOrder = 2, BackgroundTransparency = 1, Image = (UIConfig.IconArt and UIConfig.IconArt.coin) or "", ScaleType = Enum.ScaleType.Fit,
			Size = UDim2.fromOffset(20, 20), ZIndex = 4, Parent = cash })
		local cashToken = 0
		function hud.cashPop(amount: number)
			cashToken += 1
			local token = cashToken
			local small = MachineHud.LayoutMode() == "phone"
			local y = if small then 48 + 36 else 50 + 40
			cashText.Text, cashText.TextTransparency, cashCoin.ImageTransparency = "+" .. Kit.Format(amount), 0, 0
			cashText:FindFirstChildOfClass("UIStroke").Transparency = 0
			cash.Position, cash.Visible = UDim2.new(1, -4, 1, -y), true
			if not (Theme.ReducedMotion and Theme.ReducedMotion()) then
				cash.Position = UDim2.new(1, -4, 1, -(y - 8))
				Theme.Tween(cash, { Position = UDim2.new(1, -4, 1, -y) }, 0.18)
			end
			task.delay(0.9, function()
				if token ~= cashToken then return end
				Theme.Tween(cashText, { TextTransparency = 1 }, 0.25)
				Theme.Tween(cashText:FindFirstChildOfClass("UIStroke"), { Transparency = 1 }, 0.25)
				Theme.Tween(cashCoin, { ImageTransparency = 1 }, 0.25)
				task.delay(0.26, function() if token == cashToken then cash.Visible = false end end)
			end)
		end]==],"lbLine hook")
s=rep(s,[[lbLine.Text = word .. shown .. " " .. hud.weightUnit.Text]],[[lbLine.Text = word .. shown .. ' <font size="17">' .. hud.weightUnit.Text .. "</font>"]])
s=rep(s,[[repsLine.Text = n .. (if n == 1 then " Rep" else " Reps")]],[[repsLine.Text = '<font size="' .. (if MachineHud.LayoutMode() == "phone" then 64 else 74) .. '">' .. n .. "</font>" .. (if n == 1 then " REP" else " REPS")]])
-- 3 STOP
s=span(s,[[	hud.exitButton = Kit.Button("Red", "Stop",]],[[	hud.exitButton.Visible = stopWanted()]],[==[
	-- (22 Dec, GUI redo round 2) STOP on every device, top-right, on the HUD's own plate (nothing else is up there while lifting)
	hud.exitButton = New("TextButton", { Name = "Exit", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -corner, 0, 12), Size = UDim2.fromOffset(100, 44), ZIndex = 5, Parent = stack })
	require(script.Parent.Loadline).HudPlate(hud.exitButton, true)
	Kit.Title({ Name = "Text", Text = "STOP", TextSize = 20, Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 6, Parent = hud.exitButton })
	Theme.BindPress(hud.exitButton)
	local function stopWanted(): boolean return true end
]==])
s=rep(s,[[		if stop.Parent ~= holder then stop.Parent = holder end
		stop.AnchorPoint = Vector2.new(1, 0.5)
]],[==[		if stop.Parent ~= holder then stop.Parent = holder end
		-- (10 px under the top of the screen, whatever inset this screen keeps)
		Layout.Set(stop, "Position", UDim2.new(1, -edge, 0, math.floor((10 - game:GetService("GuiService"):GetGuiInset().Y - root.AbsolutePosition.Y) / math.max(s, 0.01))))
]==],"stop place")
s=rep(s,[[			local stopW = if not auto.Visible then rowW elseif phone then 74 else MachineHud.StopWidth
			Layout.Set(stop, "Size", UDim2.fromOffset(stopW, if phone then MachineHud.AutoHeightPhone else MachineHud.AutoHeight))
			local cw = math.max(1, rowW - (if stop.Visible and auto.Visible then stopW + gap else 0))
]],[[			local cw = math.min(rowW, 160)
]],"cw")
s=rep(s,[[			Layout.Set(stop, "Position", UDim2.new(0, (hud.cardLeft or edge) + rowW, 1, -(hud.cardUnder + cardSize.Y + rowGap + h / 2)))
]],"")
s=rep(s,[[			Layout.Set(stop, "Position", UDim2.new(0, edge + w + gap + MachineHud.StopWidth, 1, -(bottom + MachineHud.AutoHeight / 2)))
]],"")
-- placeReadout
s=span(s,[[	function hud.placeReadout()
		if not placed then return end]],[[	local function apply()
		if not placed then return end]],[==[
	-- (22 Dec, GUI redo round 2) bottom-right: the rep count is the biggest thing on the screen, over one plate with the weight
	-- and CHANGE. With the plate list open both stand left of it (a phone hides the count then: the middle stays free).
	function hud.placeReadout()
		if not placed or not hud.readout then return end
		local inset = hud.plateReadoutInset
		local small = (MachineHud.LayoutMode()) == "phone"
		local right = placed.edge + (inset or 0)
		local plateH = if small then 48 else 50
		local readout = hud.readout
		Layout.Set(readout, "Position", UDim2.new(1, -right, 1, -placed.edge))
		local plate = readout:FindFirstChild("WeightPlate")
		local weightLine, reps = plate and plate:FindFirstChild("Weight"), readout:FindFirstChild("Reps")
		if not plate or not weightLine or not reps then return end
		local k = math.max(readout.AbsoluteSize.Y / math.max(readout.Size.Y.Offset, 1), 0.01)
		local change = hud.rackOpen.Visible
		local plateW = math.max(110, math.ceil(16 + weightLine.AbsoluteSize.X / k + (if change then 14 + 108 else 16)))
		Layout.Set(plate, "Size", UDim2.fromOffset(plateW, plateH))
		Layout.Set(plate:FindFirstChild("Divider"), "Visible", change)
		Layout.Set(hud.rackOpen, "Position", UDim2.new(1, -right, 1, -placed.edge))
		Layout.Set(hud.rackOpen, "Size", UDim2.fromOffset(plateW, plateH))
		Layout.Set(reps, "Position", UDim2.new(1, -4, 1, -(plateH + 32)))
		local count = not (inset and small)
		Layout.Set(reps, "Visible", count)
		Layout.Set(readout:FindFirstChild("Shade"), "Visible", count)
	end
]==])
G.log=log G.MachineHud=s
return table.concat(log,"\n").." len "..#s

--=== 2026-12-22T17:11:49.851Z ===
local G=_G.guiStage local UI=game.ReplicatedStorage.Shared.UI local PS=game.StarterPlayer.StarterPlayerScripts
local rep,span,log=G.rep,G.span,G.log
local s=G.MachineHud
s=rep(s,[[			New("UICorner", { CornerRadius = UDim.new(0, 10) }),
			New("UIStroke", { Color = Color3.fromHex("#050505"), Thickness = 1.5, Transparency = 0.2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
		})
		hud.liftCard = card]],[[		})
		require(script.Parent.Loadline).HudPlate(card, true) -- (22 Dec, GUI redo: the HUD's plate, STAMINA over PUMP)
		hud.liftCard = card]],"card skin")
s=rep(s,[[local caption = txt({ Name = "Caption", FontFace = bold, Text = "Stamina", TextSize = 13, TextColor3 = Color3.new(1, 1, 1), Position = UDim2.fromOffset(0, 4),
			Size = UDim2.new(1, 0, 0, 15), ZIndex = 3, Parent = card }, 1.2)]],[[local caption = txt({ Name = "Caption", FontFace = heavy, Text = "STAMINA", TextSize = 18, TextColor3 = Color3.new(1, 1, 1), Position = UDim2.fromOffset(40, 8),
			Size = UDim2.new(1, -150, 0, 24), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3, Parent = card }, 1.2)
		Kit.Fit(caption, 18, 11)]],"caption")
s=rep(s,[[			New("UICorner", { CornerRadius = UDim.new(1, 0) }),
			New("UIStroke", { Color = Color3.fromHex("#06222A"), Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
		})
		local CYAN = Color3.fromHex("#37877F")]],[[			New("UICorner", { CornerRadius = UDim.new(0, 3) }),
			New("UIStroke", { Color = Color3.fromHex("#090B0D"), Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
		})
		track.BackgroundColor3 = Color3.fromHex("#0F1215")
		local CYAN = Color3.fromHex("#4C9BF0") -- (22 Dec: stamina is blue, the Growth Spurt teal)]],"track")
s=rep(s,[[Size = UDim2.fromScale(1, 1), ZIndex = 3, Parent = track }, {
			New("UICorner", { CornerRadius = UDim.new(1, 0) }),
		})]],[[Size = UDim2.fromScale(1, 1), ZIndex = 3, Parent = track }, {
			New("UICorner", { CornerRadius = UDim.new(0, 3) }),
			New("UIGradient", { Rotation = 90, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)), ColorSequenceKeypoint.new(0.42, Color3.fromHex("#EEEEEE")),
				ColorSequenceKeypoint.new(0.46, Color3.fromHex("#C4C4C4")), ColorSequenceKeypoint.new(1, Color3.fromHex("#A8A8A8")) }) }),
		})]],"fill")
s=span(s,[[		local bolt = Pieces.Icon("zap", Color3.new(1, 1, 1), { Name = "Bolt",]],[[		New("ImageLabel", { Name = "Coin", BackgroundTransparency = 1,]],[==[
		local icons3D = UIConfig.Icon3D or {}
		New("ImageLabel", { Name = "Bolt", BackgroundTransparency = 1, Image = icons3D.zap or "", ScaleType = Enum.ScaleType.Fit, Position = UDim2.fromOffset(13, 9),
			Size = UDim2.fromOffset(22, 22), ZIndex = 5, Parent = card })
		local barText = txt({ Name = "Value", FontFace = heavy, Text = "", RichText = true, TextSize = 21, TextColor3 = Color3.new(1, 1, 1), AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -13, 0, 8), Size = UDim2.fromOffset(120, 24), TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 5, Parent = card }, 1.4)
		New("ImageLabel", { Name = "Flame", BackgroundTransparency = 1, Image = icons3D.flame or "", ScaleType = Enum.ScaleType.Fit, Position = UDim2.fromOffset(13, 64),
			Size = UDim2.fromOffset(22, 22), ZIndex = 5, Parent = card })
		local pumpWord = txt({ Name = "PumpWord", FontFace = heavy, Text = "PUMP", TextSize = 16, TextColor3 = Color3.new(1, 1, 1), Position = UDim2.fromOffset(40, 63),
			Size = UDim2.fromOffset(54, 24), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5, Parent = card }, 1.2)
		local pumpPct = txt({ Name = "PumpPct", FontFace = heavy, Text = "", TextSize = 16, TextColor3 = Color3.fromHex("#FFCA42"), AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -13, 0, 63), Size = UDim2.fromOffset(90, 24), TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 5, Parent = card }, 1.2)
		hud.pumpWord, hud.pumpPct = pumpWord, pumpPct
]==])
s=rep(s,[[caption.Text = if refilling and not endless then "Recovering  ·  Options" else "Stamina"]],[[caption.Text = if refilling and not endless then "RECOVERING..." else "STAMINA"]])
s=rep(s,[[(math.floor(now + 0.5) .. " / " .. math.floor(max + 0.5))]],[[(math.floor(now + 0.5) .. '<font size="14" color="#B9BFC7"> / ' .. math.floor(max + 0.5) .. "</font>")]])
s=rep(s,[[					FX.coins = c
				end]],[[					if FX.coins and c > FX.coins and hud.cashPop then hud.cashPop(c - FX.coins) end -- (22 Dec: what this rep paid)
					FX.coins = c
				end]],"cash call")
s=rep(s,[[		hud.pumpBadge.Parent = card
]],[[		hud.pumpBadge.Visible = false -- (22 Dec: the card's own PUMP row says it)
]],"badge")
s=span(s,[[		function hud.layoutLiftCard(phone: boolean)]],[[		panel.Visible = false
		panel:GetPropertyChangedSignal("Visible")]],[==[
		-- STAMINA: the bolt, the word, "82 / 108", a wide blue bar; under it PUMP: the flame, a gold bar, the %
		function hud.layoutLiftCard(phone: boolean)
			Layout.Set(track, "Position", UDim2.fromOffset(13, if phone then 35 else 36))
			Layout.Set(track, "Size", UDim2.new(1, -26, 0, if phone then 18 else 20))
			local rowY = if phone then 60 else 64
			Layout.Set(card:FindFirstChild("Flame"), "Position", UDim2.fromOffset(13, rowY + 1))
			Layout.Set(pumpWord, "Position", UDim2.fromOffset(40, rowY))
			Layout.Set(pumpPct, "Position", UDim2.new(1, -13, 0, rowY))
			local w = (hud.liftCardSize or MachineHud.LiftCardSize).X
			local left, room = 98, w - 98 - 64
			Layout.Set(hud.repPumpBar, "AnchorPoint", Vector2.new(0.5, 1))
			Layout.Set(hud.repPumpBar, "Position", UDim2.fromOffset(left + room / 2, rowY + 19))
			Layout.Set(hud.repPumpBar, "Size", UDim2.fromOffset(room, 14))
		end
]==])
s=span(s,[[			hud.setRepPumpBar(amount)
]],[[	-- every tap: REP pops a little]],[==[
			hud.setRepPumpBar(amount)
			local wave = if MachineHud.LayoutMode() == "phone" then 0 else 0.5 + 0.5 * math.sin(now * 7)
			local call = pumped or amount >= 0.999
			hud.repPumpBar.Visible = not call
			hud.pumpWord.Size = UDim2.fromOffset(if call then 170 else 54, 24)
			hud.pumpWord.TextColor3 = if call then Color3.fromHex("#FFCA42") else Color3.new(1, 1, 1)
			if pumped then
				hud.pumpWord.Text = "MAX PUMP!"
				hud.pumpPct.Text = tostring(require(script.Parent.Parent.Config.Gains).Pump.Multiplier) .. "x GAINS"
			elseif call then
				hud.pumpWord.Text = require(script.Parent.ActiveRep).TapWord() .. " TO PUMP!"
				hud.pumpPct.Text = ""
			else
				hud.pumpWord.Text = "PUMP"
				hud.pumpPct.Text = if amount > 0.001 then math.floor(amount * 100 + 0.5) .. "%" else ""
			end
			if call then
				Theme.SetGlow(hud.liftCard, Colors.Gold, 0.2 + 0.35 * wave, 12)
			elseif hud.pumpGlow then
				Theme.SetGlow(hud.liftCard, nil, nil, 12)
			end
			hud.pumpGlow = call
		end
	end

]==])
s=rep(s,[[		if not on then require(script.Parent.HudBottom).Dock(nil) end
]],[[		Players.LocalPlayer:SetAttribute("LiftHud", if on then true else nil) -- (22 Dec: the top bar and the boosts step aside: TopBar, ActiveBoostsClient)
		if not on then require(script.Parent.HudBottom).Dock(nil) end
]],"show attr")
local a=s:match("MachineHud%.PhoneLiftCardSize = [^\n]*") local b=s:match("MachineHud%.LiftCardSize = [^\n]*") log[#log+1]=tostring(a).." // "..tostring(b)
if a then s=rep(s,a,"MachineHud.PhoneLiftCardSize = Vector2.new(252, 94)") end
if b then s=rep(s,b,"MachineHud.LiftCardSize = Vector2.new(270, 98)") end
G.MachineHud=s
local f,e=loadstring(s) log[#log+1]="MachineHud "..tostring(f~=nil).." "..tostring(e)
-- ActiveRep
local r=UI.ActiveRep.Source G.orig.ActiveRep=r
r=rep(r,"local W, H = 190, 8 -- mockup px",[[-- (22 Dec, GUI redo round 2) a real gauge with its own words: CLICK / TAP / R2 ON GREEN, the green notch between two amber zones
local W, H = 270, 16 -- mockup px
local GREEN, AMBER = Color3.fromHex("#3FE08C"), Color3.fromHex("#F2A427")
function ActiveRep.TapWord(): string
	if RunService:IsStudio() and workspace:GetAttribute("TestInput") == "Touch" then return "TAP" end
	local input = game:GetService("UserInputService").PreferredInput
	return if input == Enum.PreferredInput.Touch then "TAP" elseif input == Enum.PreferredInput.Gamepad then "R2" else "CLICK"
end]])
r=rep(r,"UDim2.new(0.5, 0, 1, -96), UDim2.fromOffset(W, 34)","UDim2.new(0.5, 0, 1, -20), UDim2.fromOffset(W, 44)")
r=span(r,"		local hgt = root.AbsoluteSize.Y","		holder.Position = UDim2.new(0.5, 0, 1, -up)",[[		local up = 20 -- (22 Dec: the bottom middle is free on every screen now)
]])
r=rep(r,"C.Carbon, 0.15, 0","Color3.fromHex(\"#0F1215\"), 0.08, 0")
r=rep(r,"stroke.Color, stroke.Thickness, stroke.Transparency = C.Seam, 1, 0","stroke.Color, stroke.Thickness, stroke.Transparency = C.Seam, 1.5, 0")
r=rep(r,[["Good", 0, C.Ember, 0.55]],[["Good", 0, AMBER, 0]])
r=rep(r,[["Perfect", 0, C.Ember, 0]],[["Perfect", 0, GREEN, 0]])
r=rep(r,"UDim2.new(0, 3, 1, 6)","UDim2.new(0, 5, 1, 8)")
r=rep(r,"word.FontFace, word.TextSize, word.TextColor3, word.Text = Loadline.Fonts.Heading, 15, C.Chalk, \"\"","word.FontFace, word.TextSize, word.TextColor3, word.Text = Loadline.Fonts.Heading, 18, C.Chalk, \"\"")
r=rep(r,"UDim2.fromOffset(W, 20)","UDim2.fromOffset(W, 24)")
r=rep(r,"	word.TextTransparency = 1\n	word.Parent = holder\n",[[	word.TextTransparency = 1
	word.Parent = holder
	local ink = Instance.new("UIStroke")
	ink.Color, ink.Thickness, ink.Transparency = Color3.fromHex("#141414"), 1.8, 1
	ink.Parent = word
	word:GetPropertyChangedSignal("TextTransparency"):Connect(function() ink.Transparency = word.TextTransparency end)
	local cap = word:Clone()
	cap.Name, cap.TextTransparency, cap.Visible = "Caption", 0, false
	cap:FindFirstChildOfClass("UIStroke").Transparency = 0
	cap.Parent = holder
	track:GetPropertyChangedSignal("Visible"):Connect(function()
		if track.Visible then
			cap.Text = ActiveRep.TapWord() .. " ON GREEN"
			word.TextTransparency = 1
		end
		cap.Visible = track.Visible
	end)
]],"word")
G.ActiveRep=r f,e=loadstring(r) log[#log+1]="ActiveRep "..tostring(f~=nil).." "..tostring(e)
-- PlateRack
local p=UI.PlateRack.Source G.orig.PlateRack=p
p=rep(p,[[then "Change Speed" else "Change Weight" end
	-- (5 Dec, owner: "we have both]],[[then "SPEED" else "CHANGE" end
	-- (5 Dec, owner: "we have both]])
p=rep(p,[[then "Change Speed" else "Change Weight"
]],[[then "SPEED" else "CHANGE"
]])
p=rep(p,[[ctx.hud.rackLabel.Text = "Done"]],[[ctx.hud.rackLabel.Text = "DONE"]])
p=rep(p,[[	local tiles = pg and pg:FindFirstChild("TopTiles")
]],[[	-- (22 Dec, GUI redo) STOP stands in the top-right corner now
	local stop = ctx and ctx.hud.exitButton
	if stop and stop.Visible then top = math.max(top, (stop.AbsolutePosition.Y + stop.AbsoluteSize.Y - root.AbsolutePosition.Y) / units + 8) end
	local tiles = pg and pg:FindFirstChild("TopTiles")
]],"rack stop")
G.PlateRack=p f,e=loadstring(p) log[#log+1]="PlateRack "..tostring(f~=nil).." "..tostring(e)
local t=PS.TutorialClient.Source G.orig.TutorialClient=t
t=rep(t,[[return control("PlatesOpen"), "Change Weight" end]],[[return control("PlatesOpen"), "Tap CHANGE" end]])
t=rep(t,[["Heavier plates ready. Tap Change Weight."]],[["Heavier plates ready. Tap CHANGE."]])
G.TutorialClient=t f,e=loadstring(t) log[#log+1]="Tutorial "..tostring(f~=nil).." "..tostring(e)
local n=PS.NextGoalClient.Source G.orig.NextGoalClient=n
n=rep(n,[["Open Change Weight"]],[["Tap CHANGE for plates"]])
G.NextGoalClient=n
local c=PS.TrainerCameraFade.Source G.orig.TrainerCameraFade=c
c=rep(c,[[if model:GetAttribute("HideOwn") == true or seatedNow then]],[[if model:GetAttribute("HideOwn") == true or seatedNow or (UIBusOk and UIBus.HeroShot == true) then -- (22 Dec: Physique's stage)]])
G.TrainerCameraFade=c f,e=loadstring(c) log[#log+1]="Fade "..tostring(f~=nil).." "..tostring(e)
return table.concat(log,"\n")

--=== 2026-12-22T17:12:47.467Z ===
local G=_G.guiStage local n=#G.log
G.MachineHud=G.rep(G.MachineHud,"						FX.coins = c\n","						if FX.coins and c > FX.coins and hud.cashPop then hud.cashPop(c - FX.coins) end -- (22 Dec: what this rep paid)\n						FX.coins = c\n","cash call")
local o={"cash "..tostring(#G.log==n).." "..tostring(loadstring(G.MachineHud)~=nil)}
local UI=game.ReplicatedStorage.Shared.UI local PS=game.StarterPlayer.StarterPlayerScripts
local function lines(s,a,b,w) o[#o+1]="=== "..s.Name local i=0 for l in (s.Source.."\n"):gmatch("(.-)\n") do i+=1 if i>=a and i<=b then o[#o+1]=i..": "..l:sub(1,w or 260) end end end
lines(PS.ProgressClient,540,596) lines(PS.ProgressClient,858,880)
for _,root in {PS,game.ReplicatedStorage.Shared} do for _,s in root:GetDescendants() do if s:IsA("LuaSourceContainer") then local i=0 for l in (s.Source.."\n"):gmatch("(.-)\n") do i+=1 local c=l:gsub("%-%-.*","") if c:find("getIcon") or c:find("TopbarStandard") or c:find("function Advent%.") or c:find("TopDaily") or c:find("TopSettings") or c:find("TopBar%.Bottom") or c:find("CoinsPosition") or c:find("function Kit.CoinFly") or c:find('"Level"') or c:find("LiftReadout") or c:find("RightColumn%.Layout") or c:find("function Kit.UnderTopbar") or c:find("RightColumn%.Changed") then o[#o+1]=s.Name..":"..i..": "..c:gsub("^%s+",""):sub(1,190) end end end end end
lines(PS.TutorialClient,485,500) lines(PS.TutorialClient,560,580)
local adv=game.ReplicatedStorage.Shared.Config:FindFirstChild("Advent") if adv then local i=0 for l in (adv.Source.."\n"):gmatch("(.-)\n") do i+=1 if l:find("function") or l:find("Seconds") then o[#o+1]="Advent "..i..": "..l:sub(1,220) end end end
return table.concat(o,"\n")

--=== 2026-12-22T17:14:04.594Z ===
local G=_G.guiStage local UI=game.ReplicatedStorage.Shared.UI local PS=game.StarterPlayer.StarterPlayerScripts
local rep,span,log=G.rep,G.span,G.log table.clear(log)
local function fin(name,s) G[name]=s local f,e=loadstring(s) log[#log+1]=name.." "..tostring(f~=nil).." "..tostring(e) end
-- TOPBAR
local t=UI.TopBar.Source G.orig.TopBar=t
t=rep(t,[[Daily = { order = 3, text = "DAILY"]],[[Daily = { order = 3, aside = 0.5, menu = true, text = "DAILY"]])
t=rep(t,[[Settings = { order = 4, text = "SETTINGS"]],[[Settings = { order = 4, aside = 9, menu = true, text = "SETTINGS"]])
t=rep(t,[[tileRow.AnchorPoint, tileRow.Position = Vector2.new(1, 0), UDim2.new(1, -10, 0, 6)]],[[tileRow.AnchorPoint, tileRow.Position = Vector2.new(1, 0), UDim2.new(1, -10, 0, 8)]])
t=rep(t,[[		local base = math.clamp((GuiService.TopbarInset.Max.Y - 4) / (TILE + 2), 0.7, 1)
]],[[		-- (22 Dec, GUI redo round 2) as tall as the growth card it stands beside
		local base = math.max(62 * require(script.Parent.Kit).Scale() / TILE, 0.92)
]])
t=rep(t,[[	GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(fit)
	fit()]],[[	GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(fit)
	require(script.Parent.Kit).OnScale(fit)
	fit()]])
t=rep(t,[[	local on = not UIBus.MenuOpen and not geneticsOpen and not SideMenu.IsHidden(false)
]],[[	local me = game:GetService("Players").LocalPlayer
	-- (22 Dec, GUI redo round 2) lifting (MachineHud's LiftHud attribute): the whole top row steps aside, STOP stands there
	local on = not UIBus.MenuOpen and not geneticsOpen and not SideMenu.IsHidden(false) and me:GetAttribute("LiftHud") ~= true
	if TopBar.Currency then TopBar.Currency.Enabled = on and me:GetAttribute("WindowOpen") ~= true and me:GetAttribute("MusicOpen") ~= true end
]])
t=span(t,"local ROOM_GAP = 6","task.spawn(function() while true do task.wait(0.25) pcall(makeRoom) end end)",[==[
-- (22 Dec, GUI redo round 2, rated 7.5 against 5.5) ONE event tile stays up here, left of the growth card: the posing
-- show's countdown, else DAILY while its reward waits, else XMAS. HOME, TOP, PASS, SETTINGS and the waiting ones live in
-- MORE with the same dots (their menu copies).
local EVENTS = { "Show", "Daily", "Advent" }
local function makeRoom()
	if not (tileRow and tileGui and tileRow.Visible) then return end
	local function wants(t: GuiObject): boolean
		if UIBus.HudHidden ~= nil and UIBus.HudHidden[string.sub(t.Name, 4)] == true then return false end
		return t.Visible or t:GetAttribute("SteppedAside") == true
	end
	local pick = nil
	for _, id in ipairs(EVENTS) do
		local t = tileRow:FindFirstChild("Top" .. id)
		if not pick and t and wants(t) and (id ~= "Daily" or t:GetAttribute("Ready") == true) then pick = t end
	end
	for _, t in ipairs(tileRow:GetChildren()) do
		if t:IsA("GuiObject") then
			local aside = t ~= pick and wants(t)
			if (t:GetAttribute("SteppedAside") == true) ~= aside then
				t:SetAttribute("SteppedAside", aside or nil)
				local mirror = menuMirrors[t.Name]
				if mirror then mirror:SetShown(aside) end
				if t == pick then t.Visible = true end
			end
			if aside and t.Visible then t.Visible = false end
		end
	end
	-- left of the card in the right column (or of its fold tab), else at the edge
	local x = require(script.Parent.RightColumn).CardLeft()
	local screen = tileGui.AbsoluteSize.X
	local right = if x then math.max(10, screen - (x - tileGui.AbsolutePosition.X) + 10) else 10
	local position = UDim2.new(1, -math.floor(right + 0.5), 0, 8)
	if tileRow.Position ~= position then tileRow.Position = position end
	-- the money plate never runs under the tile: a narrow phone draws it a little smaller
	local fitLeft = TopBar.FitCurrency
	if fitLeft then fitLeft(if pick then tileRow.AbsolutePosition.X else (x or screen)) end
end
]==])
t=rep(t,[[	function api.SetDot(_, on) entry.dot = on == true;]],[[	function api.SetDot(_, on) entry.button:SetAttribute("Ready", on == true); entry.dot = on == true;]])
t=rep(t,[[	local coins = Icon.getIcon("Coins")
	local widget = coins and coins.widget
	if widget and widget.AbsoluteSize.X > 0 then
		return widget.AbsolutePosition + Vector2.new(22, widget.AbsoluteSize.Y / 2)
	end]],[[	local coin = TopBar.CoinPicture
	if coin and coin.AbsoluteSize.X > 0 then return coin.AbsolutePosition + coin.AbsoluteSize / 2 end]])
t=rep(t,"-- Screen px (from the top of the screen) just under the top bar.",[==[
-- (22 Dec, GUI redo round 2) the money plate: the coin and its count, a thin line, the dumbbell and the muscle EXP on one HUD
-- plate right of Roblox's own buttons (the two round pills and the height left). A tap on a half opens its window.
-- Its gui's name starts with "Topbar", so every "hide the HUD but keep the top bar" rule keeps it.
function TopBar.CurrencyPlate(onCoins: () -> (), onExp: () -> ())
	local GuiService = game:GetService("GuiService")
	local Theme, Kit, Loadline, Layout = require(script.Parent.Theme), require(script.Parent.Kit), require(script.Parent.Loadline), require(script.Parent.Layout)
	local New = Theme.New
	local H = 40
	local gui = New("ScreenGui", { Name = "TopbarCurrency", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 5, ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui") })
	local plate = New("Frame", { Name = "Plate", BackgroundTransparency = 1, Size = UDim2.fromOffset(200, H), Parent = gui })
	local scale = New("UIScale", { Parent = plate })
	Loadline.HudPlate(plate, true)
	local function words(name: string, color: Color3, size: number)
		local l = New("TextLabel", { Name = name, BackgroundTransparency = 1, Text = "", RichText = true, FontFace = require(script.Parent.UIFonts).Number, TextSize = size, TextColor3 = color,
			AnchorPoint = Vector2.new(0, 0.5), Size = UDim2.fromOffset(0, 26), AutomaticSize = Enum.AutomaticSize.X, ZIndex = 3, Parent = plate },
			{ New("UIStroke", { Color = Color3.fromHex("#080C14"), Thickness = 1.4 }) })
		l:SetAttribute("KeepColor", true)
		return l
	end
	local function picture(name: string, image: string)
		return New("ImageLabel", { Name = name, BackgroundTransparency = 1, Image = image, ScaleType = Enum.ScaleType.Fit, AnchorPoint = Vector2.new(0, 0.5), Size = UDim2.fromOffset(25, 25), ZIndex = 3, Parent = plate })
	end
	local coin, coins = picture("Coin", UIConfig.IconArt.coin), words("Coins", Color3.fromHex("#FFCA42"), 20)
	local bell, exp = picture("Dumbbell", UIConfig.Icon3D.dumbbell), words("Exp", Color3.new(1, 1, 1), 20)
	local line = New("Frame", { Name = "Divider", BorderSizePixel = 0, BackgroundColor3 = Color3.fromHex("#59616A"), AnchorPoint = Vector2.new(0, 0.5), Size = UDim2.new(0, 1, 1, -20), ZIndex = 3, Parent = plate })
	local function half(name: string, fn: () -> ())
		local b = New("TextButton", { Name = name, Text = "", AutoButtonColor = false, BackgroundTransparency = 1, ZIndex = 5, Parent = plate })
		b.Activated:Connect(function()
			pcall(function() require(script.Parent.Parent.Audio).PlayUI("Click") end)
			fn()
		end)
		return b
	end
	local coinsButton, expButton = half("CoinsButton", onCoins), half("ExpButton", onExp)
	local width, limit = 200, nil
	local function place()
		local base = math.clamp(Kit.Scale(), 0.85, 1.5)
		local left = GuiService.TopbarInset.Min.X + 6
		local s = if limit then math.clamp((limit - 8 - left) / width, 0.6 * base, base) else base
		Layout.Set(scale, "Scale", s)
		Layout.Set(plate, "Position", UDim2.fromOffset(left, math.max(8, math.floor((GuiService.TopbarInset.Max.Y - H * s) / 2))))
	end
	local function lay()
		local k = math.max(scale.Scale, 0.01)
		local x = 12
		for _, item in ipairs({ { coin, 25, 7 }, { coins, coins.AbsoluteSize.X / k, 12 }, { line, 1, 11 }, { bell, 25, 7 }, { exp, exp.AbsoluteSize.X / k, 14 } }) do
			Layout.Set(item[1], "Position", UDim2.new(0, math.floor(x), 0.5, 0))
			if item[1] == line then
				Layout.Set(coinsButton, "Size", UDim2.new(0, math.floor(x), 1, 0))
				Layout.Set(expButton, "Position", UDim2.fromOffset(math.floor(x), 0))
			end
			x += item[2] + item[3]
		end
		width = math.ceil(x)
		Layout.Set(plate, "Size", UDim2.fromOffset(width, H))
		Layout.Set(expButton, "Size", UDim2.new(1, -expButton.Position.X.Offset, 1, 0))
		place()
	end
	coins:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() Layout.Dirty(lay) end)
	exp:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() Layout.Dirty(lay) end)
	GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(place)
	Kit.OnScale(place)
	lay()
	TopBar.Currency, TopBar.CoinPicture = gui, coin
	function TopBar.FitCurrency(rightLimit: number)
		if limit ~= rightLimit then
			limit = rightLimit
			place()
		end
	end
	local me = game:GetService("Players").LocalPlayer
	for _, name in ipairs({ "WindowOpen", "LiftHud", "MusicOpen" }) do me:GetAttributeChangedSignal(name):Connect(refreshVisible) end
	refreshVisible()
	return {
		SetCoins = function(text: string) coins.Text = text end,
		SetExp = function(text: string) exp.Text = text .. '<font size="14" color="#B9BFC7"> EXP</font>' end,
	}
end

-- Screen px (from the top of the screen) just under the top bar.]==])
fin("TopBar",t)
-- TOPBARCLIENT
local c=PS.TopBarClient.Source G.orig.TopBarClient=c
c=span(c,[[local coins = TopBar.NewIcon("Coins", 1)]],[[local shownCoins = Instance.new("NumberValue")]],[[
-- (22 Dec, GUI redo round 2) coins + muscle EXP share one plate (TopBar.CurrencyPlate); the height is on Physique and HOME
local money = TopBar.CurrencyPlate(function() UIBus.OpenShop:Fire("Coins") end, function() UIBus.OpenStats:Fire("Muscles") end)
local coins = { setLabel = function(_, text) money.SetCoins(text) end }
]])
c=span(c,"local function windowCoins()","------------------------------------------------------------------------\n-- LVL","")
c=span(c,[[local level = TopBar.NewIcon("Level", 2)]],[[local shownLevel, shownSpurts = nil, 0]],"")
c=span(c,"	local inches = GrowthSpurts.LiveHeight(data)","	-- (owner, 1 Nov: \"remove the entire muscle level","")
c=span(c,"	level:setLabel(","	local average = Muscles.Lvl(data)","	money.SetExp(Muscles.FormatSmall(Muscles.ShownTotalExp(data)))\n")
fin("TopBarClient",c)
-- MUSIC
local m=PS.MusicPlayerClient.Source G.orig.MusicPlayerClient=m
m=rep(m,"main:setMenu({ back, play, nextIcon, station })",[[main:setMenu({ back, play, nextIcon, station })
-- (22 Dec, GUI redo round 2) the pill left the walking HUD: MUSIC in the MORE drawer opens the same player (it takes the money
-- plate's place while it is open), and the volume stays in Settings too
local playerOpen = false
main:setEnabled(false)]])
m=rep(m,"main:setEnabled(true) --","main:setEnabled(playerOpen) --")
m=rep(m,[[main:bindEvent("selected", function()
	showVolume()]],[[do
	local HudIcons = require(Shared.Config.HudIcons)
	HudIcons.Tiles.MoreMusic = HudIcons.Tiles.MoreMusic or { order = 28, label = "MUSIC", accent = Color3.fromHex("#B4BDCF"), image = G.sound }
	local tile = require(Shared.UI.SideMenu).Add("MoreMusic", "MUSIC")
	tile.Activated:Connect(function()
		playerOpen = true
		Players.LocalPlayer:SetAttribute("MusicOpen", true)
		main:setEnabled(true)
		refresh()
		task.defer(function() main:select() end)
	end)
end
main:bindEvent("selected", function()
	showVolume()]])
m=rep(m,[[main:bindEvent("deselected", function()
	volGui.Enabled = false
]],[[main:bindEvent("deselected", function()
	volGui.Enabled = false
	playerOpen = false
	main:setEnabled(false)
	Players.LocalPlayer:SetAttribute("MusicOpen", nil)
]])
fin("MusicPlayerClient",m)
-- RIGHT COLUMN
local r=UI.RightColumn.Source G.orig.RightColumn=r
r=rep(r,"local TOP = 52     -- under Roblox's top bar (set from Kit.UnderTopbar)","local TOP = 8      -- (22 Dec, GUI redo round 2: the growth card is in the top-right corner, the event tile left of it)")
r=rep(r,"		TOP = Kit.UnderTopbar(root)\n","")
r=rep(r,[[Layout.Set(tab, "Visible", eligibleCount > 0 and not boardOpen)]],[[Layout.Set(tab, "Visible", eligibleCount > 0 and not boardOpen and folded) -- (22 Dec: no "-" on the open card; a folded one still opens)]])
r=rep(r,"	for card, slot in pairs(cards) do slot.Visible = card == best end\n",[[	for card, slot in pairs(cards) do slot.Visible = card == best end
	if best then best:SetAttribute("Pager", #list > 1 or nil) end -- (the card keeps room for the ">" plate)
]])
r=rep(r,"-- folded and a card became ready: the red dot, one pulse",[[-- (22 Dec) screen px of the left edge of what shows here (the card, or the fold tab), nil when nothing does
function RightColumn.CardLeft(): number?
	if not column then return nil end
	local gui = column:FindFirstAncestorOfClass("ScreenGui")
	if not gui or not gui.Enabled or eligibleCount == 0 or boardOpen then return nil end
	if isFolded() then return tab.AbsolutePosition.X + tab.AbsoluteSize.X - TAB.X * Kit.Scale() - 4 end
	return column.AbsolutePosition.X - cardOverhang * Kit.Scale()
end

-- folded and a card became ready: the red dot, one pulse]])
fin("RightColumn",r)
-- SIDE MENU
local d=UI.SideMenu.Source G.orig.SideMenu=d
d=rep(d,"	local cols = 1\n","	local cols = if compact then 2 else 1 -- (22 Dec, GUI redo round 2: 2 x 2 on a phone, clear of the thumbstick)\n")
d=rep(d,"Size = UDim2.new(1, 4, 0, math.floor(size * shape.Label + 0.5))","Size = UDim2.new(1, -5, 0, math.floor(size * shape.Label + 0.5))")
fin("SideMenu",d)
return table.concat(log,"\n")

--=== 2026-12-22T17:14:33.543Z ===
local G=_G.guiStage local UI=game.ReplicatedStorage.Shared.UI local PS=game.StarterPlayer.StarterPlayerScripts
local rep,span,log=G.rep,G.span,G.log table.clear(log)
local function fin(name,s) G[name]=s local f,e=loadstring(s) log[#log+1]=name.." "..tostring(f~=nil).." "..tostring(e) end
-- PROGRESS
local p=PS.ProgressClient.Source G.orig.ProgressClient=p
p=span(p,[[	New("ImageLabel", { Name = "GrowIcon", BackgroundTransparency = 1, Image = icons["biceps-flexed"] ]],[[	-- (18 Dec, owner on a close-up: "the weights]],[[
	-- (22 Dec, GUI redo round 2) one big green arrow = grow; no arm, no divider
	New("ImageLabel", { Name = "GrowIcon", BackgroundTransparency = 1, Image = icons["arrow-big-up"], ScaleType = Enum.ScaleType.Fit,
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 30, 0, 31), Size = UDim2.fromOffset(42, 42), ZIndex = z, Parent = strip })
]])
if #log>0 then
 table.clear(log)
 p=span(p,[[	New("ImageLabel", { Name = "GrowIcon",]],[[	-- (18 Dec, owner on a close-up: "the weights]],[[
	-- (22 Dec, GUI redo round 2) one big green arrow = grow; no arm, no divider
	New("ImageLabel", { Name = "GrowIcon", BackgroundTransparency = 1, Image = icons["arrow-big-up"], ScaleType = Enum.ScaleType.Fit,
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 30, 0, 31), Size = UDim2.fromOffset(42, 42), ZIndex = z, Parent = strip })
]])
end
p=rep(p,[[	stripBarFrame.Position = UDim2.fromOffset(150, 34)
	stripBarFrame.Size = UDim2.new(1, -204, 0, 14)
end]],[[	-- (22 Dec) "SPURT 11" left, "89%" right, the barbell gauge under both; the needs line only while lifting or when ready
	Kit.Fit(stripTitle, 19, 12)
	stripPct.AnchorPoint, stripPct.TextXAlignment, stripPct.TextSize = Vector2.new(1, 0), Enum.TextXAlignment.Right, 25
	local function layoutStrip()
		local pad = if strip:GetAttribute("Pager") == true then 34 else 12
		stripTitle.Position, stripTitle.Size = UDim2.fromOffset(58, 7), UDim2.new(1, -(58 + 70 + pad), 0, 26)
		stripPct.Position, stripPct.Size = UDim2.new(1, -pad, 0, 6), UDim2.fromOffset(70, 28)
		caps.Position, caps.Size = UDim2.fromOffset(54, 44), UDim2.new(1, -(54 + pad), 0, 26)
		stripBarFrame.Position, stripBarFrame.Size = UDim2.fromOffset(76, 37), UDim2.new(1, -(76 + pad + 22), 0, 14)
		stripNeeds.Position, stripNeeds.Size = UDim2.fromOffset(58, 59), UDim2.new(1, -(58 + pad), 0, 14)
	end
	strip:GetAttributeChangedSignal("Pager"):Connect(layoutStrip)
	layoutStrip()
end]])
p=rep(p,[[	strip.Size = UDim2.fromOffset(268, if stripNeeds.Text ~= "" then 78 else 62)]],[[	stripNeeds.Visible = ready or hallReady or currentMachine ~= nil or not not UIBus.InTutorial() -- (22 Dec: walking, the card is title, % and gauge)
	strip.Size = UDim2.fromOffset(268, if stripNeeds.Visible and stripNeeds.Text ~= "" then 78 else 62)]])
p=rep(p,[[string.upper(nextName) else "GROWTH SPURT " .. (data.growthSpurts + 1))]],[[string.upper(nextName) else "SPURT " .. (data.growthSpurts + 1))]])
p=rep(p,[[local function openNeeds()
	local data = ClientData.Get()]],[[-- (22 Dec) Physique's TRAIN button: straight to the best machine for this group (the same trip as GO in "Train next")
function UIBus.GoTrain(group: string)
	local data = ClientData.Get()
	local machine = data and machinesFor(data, group)[1]
	if machine then goTo(machine) else UIBus.OpenStats:Fire("Muscles") end
end

local function openNeeds()
	local data = ClientData.Get()]])
fin("ProgressClient",p)
-- BOOSTS
local b=PS.ActiveBoostsClient.Source G.orig.ActiveBoostsClient=b
b=span(b,"local function badgeIcon(): number","local function readMultiplier(name: string): number",[==[
-- (22 Dec, GUI redo round 2) the boosts share ONE plate under the growth card: a picture and a number each ("2.25x", "2x LEGS")
local PER_ROW = 4
local function shortOf(label: string): string
	local num, rest = label:match("^(%S+)%s+(.+)$")
	if label == "infinite stamina" then return "∞" end
	local today = rest and rest:match("^(.-) today")
	return if today then num .. " " .. string.upper(today) else (num or label)
end
local function itemWidth(text: string): number
	return BADGE_H - 9 + 5 + math.ceil(TextService:GetTextSize(text, BADGE_TEXT, Enum.Font.GothamBlack, MEASURE_LIMIT).X) + 4
end
local function makeRow(row: {string}, right: number, y: number)
	local w = 10
	for _, label in ipairs(row) do w += itemWidth(shortOf(label)) + 10 end
	local plate = Theme.New("Frame", { Name = "Boosts", BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromOffset(right, y),
		Size = UDim2.fromOffset(w, BADGE_H), Parent = badgeHolder })
	Loadline.HudPlate(plate, true)
	local x, icon = 10, BADGE_H - 9
	for _, label in ipairs(row) do
		local words = shortOf(label)
		local iw = itemWidth(words)
		Theme.New("ImageLabel", { Name = "Icon", BackgroundTransparency = 1, Image = Icon3D[iconOf[label] or "sparkles"] or Icon3D.sparkles, ScaleType = Enum.ScaleType.Fit,
			AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, x, 0.5, 0), Size = UDim2.fromOffset(icon, icon), ZIndex = 3, Parent = plate })
		local t = Kit.Text({ Name = "Words", Text = words, Font = "Number", TextSize = BADGE_TEXT, TextColor3 = Color3.new(1, 1, 1), AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, x + icon + 5, 0.5, 0), Size = UDim2.new(0, iw - icon - 3, 1, 0), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3, Parent = plate })
		t:SetAttribute("KeepColor", true)
		x += iw + 10
	end
end

]==])
b=rep(b,[[player:GetAttribute("WindowOpen") ~= true
	gui.Enabled]],[[player:GetAttribute("WindowOpen") ~= true and player:GetAttribute("LiftHud") ~= true
	gui.Enabled]])
b=rep(b,"BADGE_H, BADGE_TEXT = if short then 28 else 32, if short then 12 else 14\n	local top = 64","BADGE_H, BADGE_TEXT = if short then 30 else 32, 16\n	local top = 8")
b=span(b,"	local maxBottom = rootH","	text.Text = table.concat(labels, SEPARATOR)",[[
	local layout = table.concat(labels, "|") .. ":" .. top .. ":" .. rightX .. ":" .. BADGE_H
	if layout == lastLayout then return end
	lastLayout = layout
	for _, old in ipairs(badgeHolder:GetChildren()) do old:Destroy() end
	for from = 1, #labels, PER_ROW do
		makeRow(table.move(labels, from, math.min(from + PER_ROW - 1, #labels), 1, {}), rightX, top + ((from - 1) // PER_ROW) * (BADGE_H + ROW_GAP))
	end
]])
fin("ActiveBoostsClient",b)
-- SIGNS
local g=PS.MachineSignsClient.Source G.orig.MachineSignsClient=g
g=rep(g,"if onScreen and (namePoint.Y < size.Y * 0.16 or namePoint.X < size.X * 0.2 or namePoint.X > size.X * 0.8) then nameOff = true end",[[if onScreen and (namePoint.Y < size.Y * 0.16 or namePoint.X < size.X * 0.2 or namePoint.X > size.X * 0.8) then nameOff = true end
				-- (22 Dec, rating: "PRO BICEP CURL" ran under the boost strip) the word's own width counts under the top-right cards
				local half = 3 * size.Y / (2 * math.tan(math.rad(cam.FieldOfView / 2)) * math.max(namePoint.Z, 1))
				if onScreen and namePoint.Y < size.Y * 0.27 and namePoint.X + half > size.X * 0.68 then nameOff = true end]])
g=rep(g,"	nameGui.Enabled = shown.alpha > 0 and not shownSimple and not nameOff",[[	-- (22 Dec) it fades behind the HUD, never pops
	shown.nameAlpha = approach(shown.nameAlpha or 1, if nameOff then 0 else 1, dt)
	nameGui.Enabled = shown.alpha > 0 and not shownSimple and shown.nameAlpha > 0
	if nameGui.Enabled then
		for _, word in ipairs(nameGui:GetDescendants()) do
			if word:IsA("TextLabel") then
				word.TextTransparency = 1 - shown.alpha * shown.nameAlpha
				local ink = word:FindFirstChildOfClass("UIStroke")
				if ink then ink.Transparency = 1 - shown.alpha * shown.nameAlpha * 0.8 end
			end
		end
	end]])
fin("MachineSignsClient",g)
-- ADVENT
local a=PS.AdventClient.Source G.orig.AdventClient=a
a=rep(a,[[local word = text == "TRADE!"]],[[local word = text == "TRADE!" or text == "OPEN!" or string.find(text, ":", 1, true) ~= nil]])
a=rep(a,[[	canes:setLabel(if have <= 0 then "0" elseif canTrade then "TRADE!" else Kit.Format(have))]],[[	-- (22 Dec, rating) a present to open says OPEN!, and the last hour before the next one counts down on the tile
	local waiting = Advent.ReadyCount(claimed) > 0
	local left = math.floor(tonumber(Advent.SecondsToNext()) or 0)
	canes:setLabel(if waiting then "OPEN!" elseif left > 0 and left <= 3600 then string.format("%d:%02d", left // 60, left % 60)
		elseif have <= 0 then "0" elseif canTrade then "TRADE!" else Kit.Format(have))]])
fin("AdventClient",a)
local o={} local i=0 for l in (a.."\n"):gmatch("(.-)\n") do i+=1 if l:find("paintTop") then o[#o+1]=i..": "..l:sub(1,120) end end
return table.concat(log,"\n").."\n"..table.concat(o,"\n")

--=== 2026-12-22T17:15:41.217Z ===
local G=_G.guiStage local o={}
local want={
TopBar={"refreshVisible","menuMirrors","tileRow","tileGui","UIConfig","SideMenu","UIBus","TILE","makeRoom"},
TopBarClient={"TopBar","money","coins","Muscles","UIBus","level","shownLevel","shownSpurts","windowCoins","inches","GrowthSpurts"},
MusicPlayerClient={"Shared","G","Players","main","refresh","volGui","showVolume","playerOpen"},
RightColumn={"isFolded","cardOverhang","TAB","tab","column","boardOpen","eligibleCount","Kit"},
SideMenu={"compact","cols"},
ProgressClient={"machinesFor","goTo","caps","stripNeeds","stripTitle","stripPct","stripBarFrame","icons","currentMachine","ready","hallReady"},
ActiveBoostsClient={"Loadline","TextService","MEASURE_LIMIT","ROW_GAP","BADGE_H","BADGE_TEXT","badgeHolder","Icon3D","iconOf","lastLayout","Theme","Kit","text","SEPARATOR","rightX","makeRow","rootH"},
MachineSignsClient={"cam","size","approach","shown","dt","nameOff"},
AdventClient={"Advent","claimed","canes","have","canTrade","Kit"},
MachineHud={"UIConfig","heavy","bold","txt","Theme","Kit","Layout","New","corner","stack","frame","stopWanted","Players","root","edge","rowW","cw","CYAN","track","caption","barText","pumped","amount","now","Colors","placed","hud","card","fill","apply"},
ActiveRep={"RunService","Loadline","C","holder","track","word","root","GREEN","AMBER"},
PlateRack={"ctx","units","top","root"},
StatsClient={"UIBus","Theme","Kit","Loadline","New","Muscles","ClientData"},
}
for name,list in want do local src=G[name] if not src then o[#o+1]=name.." NO SRC" else
 local L=src:split("\n")
 for _,v in list do local def,use
  for i,l in L do local c=l:gsub("%-%-.*","") c=c:gsub('"[^"]*"','""')
   if not def then
     local lhs=c:match("local%s+([^=]+)") or c:match("function%s*[%w_%.:]*(%b())") or ""
     local all=" "..lhs.." " for f in c:gmatch("function%s*[%w_%.:]*(%b())") do all..=f end for f in c:gmatch("local function ([%w_]+)") do all..=" "..f.." " end
     for f in c:gmatch("for%s+(.-)%s+in") do all..=" "..f.." " end
     if all:find("[^%w_]"..v.."[^%w_]") then def=i end
   end
   if not use and (" "..c.." "):find("[^%w_%.:]"..v.."[^%w_]") then use=i end
  end
  if not def or (use and use<def) then o[#o+1]=name.." "..v.." def "..tostring(def).." use "..tostring(use)..(use and (" | "..L[use]:sub(1,130)) or "") end
 end end end
-- widgets removed: leftovers
for _,n in {"TopBarClient","ActiveBoostsClient","MachineHud"} do local i=0 for l in (G[n].."\n"):gmatch("(.-)\n") do i+=1 local c=l:gsub("%-%-.*","") if (n=="TopBarClient" and (c:find("[^%w]coins[^%w]") or c:find("level[^%w]") or c:find("inches") or c:find("average"))) or (n=="ActiveBoostsClient" and (c:find("badgeIcon") or c:find("makeBadge") or c:find("[^%w]text%."))) or (n=="MachineHud" and (c:find("exitIcon") or c:find("divider") or c:find("PlatesArt"))) then o[#o+1]=n..":"..i..": "..l:sub(1,150) end end end
return table.concat(o,"\n")

--=== 2026-12-22T17:31:18.046Z ===
local G=_G.guiStage if not G then return "STAGE LOST" end local o={}
local UI=game.ReplicatedStorage.Shared.UI local PS=game.StarterPlayer.StarterPlayerScripts
for n,src in G.orig do local s=UI:FindFirstChild(n) or PS:FindFirstChild(n) o[#o+1]=n.." same="..tostring(s.Source==src).." "..s.ClassName.." kids="..#s:GetChildren().." parentrefs="..select(2,src:gsub("script%.Parent","")).." scriptrefs="..select(2,src:gsub("[^%w_%.]script[%.:]","")) end
o[#o+1]="StatsClient orig "..tostring(G.orig.StatsClient~=nil).." live "..#PS.StatsClient.Source.." new "..#G.StatsClient
-- anyone finding these scripts by name
for _,root in {game.ServerScriptService,PS,game.ReplicatedStorage.Shared,game.ReplicatedFirst} do for _,s in root:GetDescendants() do if s:IsA("LuaSourceContainer") then local i=0 for l in (s.Source.."\n"):gmatch("(.-)\n") do i+=1 local c=l:gsub("%-%-.*","") if c:find('"StatsClient"') or c:find('"TopBarClient"') or c:find('"ProgressClient"') or c:find('"ActiveBoostsClient"') or c:find('"MusicPlayerClient"') or c:find("%.StatsClient") or c:find("%.ProgressClient") then o[#o+1]=s.Name..":"..i..": "..c:sub(1,140) end end end end end
return table.concat(o,"\n")

--=== 2026-12-22T17:32:38.569Z ===
local G=_G.guiStage local o={}
local function show(name,a,b,w) o[#o+1]="=== "..name local i=0 for l in (G[name].."\n"):gmatch("(.-)\n") do i+=1 if i>=a and i<=b then o[#o+1]=i..": "..l:sub(1,w or 330) end end end
local function at(name,pat) local i=0 for l in (G[name].."\n"):gmatch("(.-)\n") do i+=1 if l:find(pat,1,true) then return i end end return 0 end
show("SideMenu",1,430,230)
return #o.." "..table.concat(o,"\n")

--=== 2026-12-22T17:35:54.923Z ===
local G=_G.guiStage
G.src=G.src or {}
G.src.IronHouse=[==[
-- IRON HOUSE (23 Dec 2026): the one shared kit of the new GUI look. The gym object IS the control: menu buttons are
-- competition plates, progress is plates on a barbell, labels are athletic tape, windows are a coach's clipboard.
-- Rules and pictures: vault GYM ARC/Progress/2026-12-23 GUI direction - IRON HOUSE.md. Art: Art/UIKit/gui_22dec/ironhouse/kit.
-- OFF until the owner says yes: Enabled = false. In Studio the Workspace attribute TestIronHouse = true turns it on.
-- With it off nothing here is used and the old look runs unchanged.
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local IronHouse = {}
IronHouse.Enabled = false
IronHouse.On = IronHouse.Enabled or (RunService:IsStudio() and workspace:GetAttribute("TestIronHouse") == true)

IronHouse.Colors = {
	Red = Color3.fromHex("#C8323A"), Blue = Color3.fromHex("#2F6FC4"), Yellow = Color3.fromHex("#E0A92C"), Green = Color3.fromHex("#2F9A5C"),
	Tape = Color3.fromHex("#ECE6D6"), Ember = Color3.fromHex("#F17852"), Paper = Color3.fromHex("#F4EEDD"), Ink = Color3.fromHex("#17181A"),
	Chalk = Color3.fromHex("#F6F3EA"), Gold = Color3.fromHex("#FFD35A"),
}
local C = IronHouse.Colors
IronHouse.Marker = Font.fromEnum(Enum.Font.PermanentMarker)
IronHouse.Number = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Heavy)
IronHouse.Body = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold)

-- id, drawn size in kit px, the shadow's room round it, and the 9-slice edges { left, top, right, bottom } in kit px. The
-- pictures are 2 px per kit px. (made by kit/make_art.py: change it there, never by hand here)
local ART = {
	tape1 = { 108159528789243, 256, 48, 6, { 34, 20, 34, 20 } }, tape2 = { 74610169602246, 256, 48, 6, { 34, 20, 34, 20 } },
	tape3 = { 130192500145079, 256, 48, 6, { 34, 20, 34, 20 } },
	plate_red = { 72582648013783, 128, 128, 6 }, plate_blue = { 126469702886294, 128, 128, 6 }, plate_yellow = { 111929235094338, 128, 128, 6 },
	plate_green = { 92347282473738, 128, 128, 6 },
	shaft = { 109791508007162, 64, 16, 2, { 8, 6, 8, 6 } }, collar = { 106707132592530, 16, 48, 2, { 6, 8, 6, 8 } },
	disc = { 124064991161714, 32, 80, 2, { 12, 12, 12, 12 } }, ghost = { 83318074473678, 32, 80, 2 },
	shaker_back = { 117311792581086, 93, 150, 6 }, shaker_water = { 137212894309251, 93, 150, 6 }, shaker_wave = { 88426619308367, 80, 12, 0 },
	shaker_front = { 123073780856269, 93, 150, 6 },
	tally1 = { 89184775446677, 16, 72, 3 }, tally2 = { 130580178687037, 16, 72, 3 }, tally_cross = { 103936846205000, 92, 56, 3 },
	dashes = { 86596932636671, 256, 8, 3 }, puff = { 114650164794855, 96, 96, 0 }, ruler = { 108590194824538, 60, 600, 6 },
	board = { 140423356148743, 160, 160, 20, { 40, 40, 40, 40 } }, paper = { 102384251152157, 160, 160, 8, { 20, 20, 20, 20 } },
	lines = { 83722607586124, 64, 34, 0 }, clip = { 94831765208111, 160, 62, 6 }, photo = { 107323393894927, 96, 96, 10, { 16, 16, 16, 16 } },
	cross = { 133555260628104, 60, 60, 2 }, circle = { 108895385221808, 200, 190, 4 }, dot = { 123869257757759, 44, 44, 2 }, peg = { 87920290082296, 20, 68, 2 },
}
function IronHouse.Id(name: string): string return "rbxassetid://" .. ART[name][1] end

local function make(class: string, props: { [string]: any }, kids: { Instance }?): any
	local o = Instance.new(class)
	local parent = props.Parent
	for key, value in pairs(props) do if key ~= "Parent" then (o :: any)[key] = value end end
	for _, kid in ipairs(kids or {}) do kid.Parent = o end
	o.Parent = parent
	return o
end
local function reduced(): boolean
	local ok, on = pcall(function() return require(script.Parent.Theme).ReducedMotion() end)
	return ok and on == true
end
local function tween(o: Instance, seconds: number, goal: { [string]: any }, style: Enum.EasingStyle?)
	if reduced() then
		for key, value in pairs(goal) do (o :: any)[key] = value end
		return
	end
	TweenService:Create(o, TweenInfo.new(seconds, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), goal):Play()
end

-- One picture that fills `host` (its shadow reaches past it). k = how big the art is drawn (1 = kit px); props win.
function IronHouse.Piece(name: string, host: Instance?, props: { [string]: any }?, k: number?): ImageLabel
	local art, scale = ART[name], k or 1
	local pad = art[4]
	local o = make("ImageLabel", { Name = name, BackgroundTransparency = 1, Image = "rbxassetid://" .. art[1], AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5) })
	if art[5] then
		local s = art[5]
		o.ScaleType = Enum.ScaleType.Slice
		o.SliceCenter = Rect.new((pad + s[1]) * 2, (pad + s[2]) * 2, (pad + art[2] - s[3]) * 2, (pad + art[3] - s[4]) * 2)
		o.SliceScale = scale / 2
		o.Size = UDim2.new(1, 2 * pad * scale, 1, 2 * pad * scale)
	else
		o.Size = UDim2.fromScale(1 + 2 * pad / art[2], 1 + 2 * pad / art[3])
	end
	o:SetAttribute("KeepColor", true)
	for key, value in pairs(props or {}) do (o :: any)[key] = value end
	o.Parent = host
	return o
end

-- Marker words with every number in Montserrat ("NEXT: SPURT 11"); the label needs RichText (IronHouse.Word has it)
function IronHouse.Mix(text: string): string
	text = string.gsub(text, "&", "&amp;")
	text = string.gsub(text, "<", "&lt;")
	local out = string.gsub(text, "[%+%-x%$]?%d[%d%.,:'\"/]*[KMBT%%]?", function(number)
		return '<font family="rbxasset://fonts/families/Montserrat.json" weight="900">' .. number .. "</font>"
	end)
	return out
end

-- live text in the marker (numbers in Montserrat). chalk = on the world: a dark edge round it
function IronHouse.Word(props: { [string]: any }, chalk: boolean?): TextLabel
	local text = props.Text or ""
	props.Text = nil
	local o = make("TextLabel", { BackgroundTransparency = 1, RichText = true, FontFace = IronHouse.Marker, TextSize = 18, TextColor3 = if chalk then C.Chalk else C.Ink, Text = "" })
	for _, keep in ipairs({ "KeepColor", "KeepFont", "KeepStroke" }) do o:SetAttribute(keep, true) end
	local parent = props.Parent
	props.Parent = nil
	for key, value in pairs(props) do (o :: any)[key] = value end
	o.Text = IronHouse.Mix(text)
	if chalk then make("UIStroke", { Color = Color3.fromHex("#0B0C0D"), Thickness = math.max(1.6, o.TextSize * 0.075), Transparency = 0.1, Parent = o }) end
	o.Parent = parent
	return o
end
function IronHouse.Figure(props: { [string]: any }, chalk: boolean?): TextLabel
	props.FontFace = props.FontFace or IronHouse.Number
	return IronHouse.Word(props, chalk)
end

-- A strip of athletic tape behind `frame` (a button, a label's frame). seed picks one of three tears; tilt at most 3 degrees.
function IronHouse.Tape(frame: GuiObject, color: Color3?, seed: number?, tilt: number?): ImageLabel
	frame.BackgroundTransparency = 1
	frame.Rotation = math.clamp(tilt or 0, -3, 3)
	local art = IronHouse.Piece("tape" .. ((seed or 1) - 1) % 3 + 1, frame, { Name = "Tape", ImageColor3 = color or C.Tape, ZIndex = 0 })
	local function fit()
		local h = if frame.Size.Y.Scale == 0 then frame.Size.Y.Offset else frame.AbsoluteSize.Y
		local k = math.max(h, 8) / 48
		local size = UDim2.new(1, 12 * k, 1, 12 * k)
		if art.Size ~= size then art.Size, art.SliceScale = size, k / 2 end
	end
	frame:GetPropertyChangedSignal("Size"):Connect(fit)
	if frame.Size.Y.Scale ~= 0 then frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() task.defer(fit) end) end
	fit()
	return art
end

-- press: the object drops 3 px and comes back (the click sound stays the caller's)
function IronHouse.Press(button: GuiButton, moving: GuiObject?)
	local thing = moving or button
	local home: UDim2? = nil
	local function up()
		if home then
			tween(thing, 0.12, { Position = home }, Enum.EasingStyle.Back)
			home = nil
		end
	end
	button.InputBegan:Connect(function(input)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch and input.KeyCode ~= Enum.KeyCode.ButtonA then return end
		if home then return end
		home = thing.Position
		tween(thing, 0.05, { Position = thing.Position + UDim2.fromOffset(0, 3) })
	end)
	button.InputEnded:Connect(up)
	button.MouseLeave:Connect(up)
end

-- A tape button. opts: color, ink, textSize, seed, tilt. Returns the button and its label.
function IronHouse.TapeButton(text: string, props: { [string]: any }, opts: { [string]: any }?): (TextButton, TextLabel)
	local o = opts or {}
	local color = o.color or C.Tape
	local button = make("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromOffset(120, 40) })
	local parent = props.Parent
	props.Parent = nil
	for key, value in pairs(props) do (button :: any)[key] = value end
	local art = IronHouse.Tape(button, color, o.seed, o.tilt)
	local word = IronHouse.Word({ Name = "Text", Text = text, TextSize = o.textSize or 20, TextColor3 = o.ink or (if color == C.Tape then C.Ink else Color3.new(1, 1, 1)),
		Size = UDim2.fromScale(1, 1), ZIndex = 2, Parent = button })
	if color ~= C.Tape then make("UIStroke", { Color = Color3.new(0, 0, 0), Thickness = 1.2, Transparency = 0.55, Parent = word }) end
	button.MouseEnter:Connect(function() tween(art, 0.1, { ImageColor3 = color:Lerp(Color3.new(1, 1, 1), 0.16) }) end)
	button.MouseLeave:Connect(function() tween(art, 0.1, { ImageColor3 = color }) end)
	IronHouse.Press(button)
	button.Parent = parent
	return button, word
end

-- the chalk cloud of the main action
function IronHouse.Puff(host: GuiObject)
	if reduced() then return end
	for _, side in ipairs({ 0.12, 0.88 }) do
		local cloud = IronHouse.Piece("puff", host, { Name = "Puff", Position = UDim2.fromScale(side, 0.6), Size = UDim2.fromScale(0.7, 0.7), SizeConstraint = Enum.SizeConstraint.RelativeYY,
			ImageTransparency = 0.25, ZIndex = 6 })
		tween(cloud, 0.45, { Size = UDim2.fromScale(2, 2), ImageTransparency = 1 })
		task.delay(0.5, function() cloud:Destroy() end)
	end
end

-- Progress = plates loaded on a barbell, big ones first (red, blue, yellow, green, white); missing ones are chalk outlines,
-- and the next one fills from the bottom so small steps show too. opts.paper = on a paper card (quiet missing plates).
-- Returns the frame and set(share 0..1) -> plates still to go.
local LOAD = { C.Red, C.Red, C.Blue, C.Blue, C.Yellow, C.Yellow, C.Green, C.Green, C.Tape, C.Tape }
function IronHouse.Barbell(props: { [string]: any }, opts: { [string]: any }?): (Frame, (number) -> number)
	local paper = opts ~= nil and opts.paper == true
	local bar = make("Frame", { Name = "Barbell", BackgroundTransparency = 1, Size = UDim2.fromOffset(240, 44) })
	local parent = props.Parent
	props.Parent = nil
	for key, value in pairs(props) do (bar :: any)[key] = value end
	local h = math.max(bar.Size.Y.Offset, 12)
	IronHouse.Piece("shaft", bar, { Size = UDim2.new(1, 0, 0.17, 0), SliceScale = h / 180, ZIndex = 1 })
	IronHouse.Piece("collar", bar, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0.07, 0.5), Size = UDim2.fromScale(0.035, 0.52), SliceScale = h / 240, ZIndex = 2 })
	local slots = {}
	local pitch = 0.084
	for i = 1, 10 do
		local tall = 1 - 0.045 * (i - 1)
		local slot = make("Frame", { Name = "Plate" .. i, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0.12 + (i - 1) * pitch, 0.5),
			Size = UDim2.fromScale(pitch * 0.93, tall), ZIndex = 3, Parent = bar })
		local empty
		if paper then
			empty = make("Frame", { Name = "Empty", BackgroundColor3 = Color3.fromHex("#CFC8B6"), BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(0.86, 0.78), ZIndex = 3, Parent = slot }, { make("UICorner", { CornerRadius = UDim.new(0, 2) }) })
			empty:SetAttribute("KeepColor", true)
		else
			empty = IronHouse.Piece("ghost", slot, { Name = "Empty", ZIndex = 3 })
		end
		local window = make("Frame", { Name = "Window", BackgroundTransparency = 1, ClipsDescendants = true, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.fromScale(1, 0),
			ZIndex = 4, Parent = slot })
		local disc = IronHouse.Piece("disc", window, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 1), ImageColor3 = LOAD[i], SliceScale = math.clamp(h / 110, 0.14, 0.5), ZIndex = 4 })
		slots[i] = { empty = empty, window = window, disc = disc, share = -1 }
	end
	local before = nil
	local function set(share: number): number
		share = math.clamp(share, 0, 1)
		local loaded = math.floor(share * 10 + 1e-4)
		for i, slot in ipairs(slots) do
			local part = math.clamp(share * 10 - (i - 1), 0, 1)
			if part > 0.999 then part = 1 elseif part < 0.08 then part = 0 end
			if slot.share ~= part then
				slot.share = part
				slot.window.Size = UDim2.fromScale(1, part)
				slot.window.Visible = part > 0
				slot.disc.Size = UDim2.fromScale(1, if part > 0 then 1 / part else 1)
				slot.disc.ImageTransparency = if part < 1 then 0.25 else 0
				slot.empty.Visible = part < 1
			end
		end
		-- a plate slides on from the free end and the bar dips
		if before and loaded > before and not reduced() then
			local slot = slots[loaded]
			local host = slot.window.Parent :: Frame
			local home = UDim2.fromScale(0.12 + (loaded - 1) * pitch, 0.5)
			host.Position = UDim2.fromScale(1, 0.5)
			TweenService:Create(host, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = home }):Play()
			task.delay(0.28, function()
				bar.Rotation = 1.6
				TweenService:Create(bar, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Rotation = 0 }):Play()
			end)
		end
		before = loaded
		return 10 - loaded
	end
	set(0)
	before = nil
	bar.Parent = parent
	return bar, set
end

-- The shaker bottle that empties (stamina). Returns the frame and set(share 0..1).
function IronHouse.Shaker(props: { [string]: any }): (Frame, (number) -> ())
	local bottle = make("Frame", { Name = "Shaker", BackgroundTransparency = 1, Size = UDim2.fromOffset(62, 100) })
	local parent = props.Parent
	props.Parent = nil
	for key, value in pairs(props) do (bottle :: any)[key] = value end
	IronHouse.Piece("shaker_back", bottle, { ZIndex = 1 })
	-- the water stands between 26% (full) and 97% (empty) of the bottle
	local window = make("Frame", { Name = "Water", BackgroundTransparency = 1, ClipsDescendants = true, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 0.97), Size = UDim2.fromScale(1, 0.7), ZIndex = 2, Parent = bottle })
	local water = IronHouse.Piece("shaker_water", window, { AnchorPoint = Vector2.new(0.5, 1), ZIndex = 2 })
	local wave = IronHouse.Piece("shaker_wave", bottle, { AnchorPoint = Vector2.new(0.5, 0.6), ZIndex = 3 })
	IronHouse.Piece("shaker_front", bottle, { ZIndex = 4 })
	local shown = -1
	local function set(share: number)
		share = math.clamp(share, 0, 1)
		if math.abs(share - shown) < 0.004 then return end
		shown = share
		local tall = 0.71 * share
		window.Size = UDim2.fromScale(1, math.max(tall, 0.001))
		window.Visible = share > 0.01
		local artTall = 1 + 12 / 150
		water.Size = UDim2.fromScale(1 + 12 / 93, artTall / math.max(tall, 0.001))
		water.Position = UDim2.fromScale(0.5, 1 + (0.03 + 6 / 150) / math.max(tall, 0.001))
		wave.Visible = share > 0.03
		wave.Position = UDim2.fromScale(0.5, 0.97 - tall)
		wave.Size = UDim2.fromScale((36 + 12 * share - 1.5) / 62, 0.05)
	end
	set(1)
	bottle.Parent = parent
	return bottle, set
end

-- Chalk tally marks: groups of five, the fifth crosses the group. set(count) draws the current group.
function IronHouse.Tally(props: { [string]: any }): (Frame, (number) -> ())
	local host = make("Frame", { Name = "Tally", BackgroundTransparency = 1, Size = UDim2.fromOffset(86, 76) })
	local parent = props.Parent
	props.Parent = nil
	for key, value in pairs(props) do (host :: any)[key] = value end
	local strokes = {}
	for i = 1, 4 do
		strokes[i] = IronHouse.Piece("tally" .. (i - 1) % 2 + 1, host, { Position = UDim2.fromScale(0.15 + (i - 1) * 0.2, if i % 2 == 0 then 0.53 else 0.49), Size = UDim2.fromScale(0.2, 0.96), ZIndex = 2 })
	end
	strokes[5] = IronHouse.Piece("tally_cross", host, { Position = UDim2.fromScale(0.45, 0.5), Size = UDim2.fromScale(1.12, 0.78), ZIndex = 3 })
	local last = 0
	local function set(count: number)
		local lit = if count <= 0 then 0 else (count - 1) % 5 + 1
		for i, stroke in ipairs(strokes) do
			stroke.ImageColor3 = C.Chalk
			stroke.ImageTransparency = if i <= lit then 0 else 0.8
		end
		if count > last and lit > 0 and not reduced() then
			local stroke = strokes[lit]
			stroke.ImageTransparency = 0.8
			tween(stroke, 0.14, { ImageTransparency = 0 })
		end
		last = count
	end
	set(0)
	host.Parent = parent
	return host, set
end

-- The coach's clipboard behind `panel`: wood, paper with ruled lines, the metal clip. Returns the paper frame.
function IronHouse.Clipboard(panel: GuiObject, k: number?): Frame
	local s = k or 1
	panel.BackgroundTransparency = 1
	IronHouse.Piece("board", panel, { ZIndex = 0 }, s)
	local paper = make("Frame", { Name = "Paper", BackgroundTransparency = 1, Position = UDim2.fromOffset(12 * s, 22 * s), Size = UDim2.new(1, -24 * s, 1, -34 * s), ZIndex = 0, Parent = panel })
	IronHouse.Piece("paper", paper, { ZIndex = 0 }, s)
	IronHouse.Piece("lines", paper, { ScaleType = Enum.ScaleType.Tile, TileSize = UDim2.fromOffset(64, 34), Size = UDim2.new(1, 0, 1, -30), Position = UDim2.new(0.5, 0, 0.5, 14), ZIndex = 0 })
	local clip = make("Frame", { Name = "Clip", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, -16 * s), Size = UDim2.fromOffset(130 * s, 50 * s), ZIndex = 5, Parent = panel })
	IronHouse.Piece("clip", clip, { ZIndex = 5 })
	return paper
end

-- a white disc with a red "!" (something waits here)
function IronHouse.Dot(props: { [string]: any }): Frame
	local dot = make("Frame", { Name = "Dot", BackgroundTransparency = 1, Size = UDim2.fromOffset(20, 20), Rotation = 8 })
	local parent = props.Parent
	props.Parent = nil
	for key, value in pairs(props) do (dot :: any)[key] = value end
	IronHouse.Piece("dot", dot, { ZIndex = dot.ZIndex })
	dot.Parent = parent
	return dot
end

-- the marker X over an existing close button (its own words and plate go)
function IronHouse.MarkerClose(button: GuiButton)
	for _, d in ipairs(button:GetDescendants()) do
		if d:IsA("ImageLabel") then d.ImageTransparency = 1 elseif d:IsA("UIStroke") then d.Enabled = false
		elseif d:IsA("TextLabel") then d.TextTransparency = 1 elseif d:IsA("Frame") then d.BackgroundTransparency = 1 end
	end
	button.BackgroundTransparency = 1
	IronHouse.Piece("cross", button, { Name = "MarkerX", ZIndex = button.ZIndex + 3, SizeConstraint = Enum.SizeConstraint.RelativeYY, Size = UDim2.fromScale(1, 1) })
end

-- every picture, loaded before it is first shown
function IronHouse.Preload()
	task.spawn(function()
		local list = {}
		for name in pairs(ART) do table.insert(list, make("ImageLabel", { Image = IronHouse.Id(name) })) end
		pcall(function() game:GetService("ContentProvider"):PreloadAsync(list) end)
		for _, o in ipairs(list) do o:Destroy() end
	end)
end
if IronHouse.On and RunService:IsClient() then IronHouse.Preload() end

return IronHouse
]==]
local o={} local f,e=loadstring(G.src.IronHouse) o[1]="kit "..tostring(f~=nil).." "..tostring(e)
local function show(name,a,b,w) o[#o+1]="=== "..name local i=0 for l in (G[name].."\n"):gmatch("(.-)\n") do i+=1 if i>=a and i<=b then o[#o+1]=i..": "..l:sub(1,w or 260) end end end
local function at(name,pat) local i=0 for l in (G[name].."\n"):gmatch("(.-)\n") do i+=1 if l:find(pat,1,true) then return i end end return 0 end
show("ActiveRep",1,200)
show("ProgressClient",597,672)
show("ProgressClient",at("ProgressClient","strip.Size = UDim2.fromOffset(268")-45,at("ProgressClient","strip.Size = UDim2.fromOffset(268")+3)
local t=at("TopBar","function TopBar.NewTile") if t==0 then t=at("TopBar","PILLS") end o[#o+1]="PILLS at "..t
show("TopBar",t,t+150,220)
return table.concat(o,"\n")

--=== 2026-12-22T17:36:01.318Z ===
local G=_G.guiStage local o={}
local function show(name,a,b,w) o[#o+1]="=== "..name local i=0 for l in (G[name].."\n"):gmatch("(.-)\n") do i+=1 if i>=a and i<=b then o[#o+1]=i..": "..l:sub(1,w or 230) end end end
local function at(name,pat,n) local i=0 for l in (G[name].."\n"):gmatch("(.-)\n") do i+=1 if l:find(pat,1,true) then return i end end return 0 end
local i=0 for l in (G.MachineHud.."\n"):gmatch("(.-)\n") do i+=1 local c=l:gsub("%-%-.*","") if c:find("autoButton") or c:find("autoLabel") or c:find("hud%.auto") or c:find("AutoHeight") or c:find("AutoRow") then o[#o+1]=i..": "..l:sub(1,200) end end
local p=at("MachineHud","if stop.Parent ~= holder then") show("MachineHud",p-45,p+62)
local c=at("MachineHud",'Name = "LiftCard"') if c==0 then c=at("MachineHud","hud.liftCard = card") end show("MachineHud",c-14,c+215)
return table.concat(o,"\n")

--=== 2026-12-22T17:37:06.993Z ===
local G=_G.guiStage local o={} local UI=game.ReplicatedStorage.Shared.UI
local function show(src,name,a,b,w) o[#o+1]="=== "..name local i=0 for l in (src.."\n"):gmatch("(.-)\n") do i+=1 if i>=a and i<=b then o[#o+1]=i..": "..l:sub(1,w or 210) end end end
local function at(src,pat) local i=0 for l in (src.."\n"):gmatch("(.-)\n") do i+=1 if l:find(pat,1,true) then return i end end return 0 end
local function grep(src,name,pats,w) local i=0 for l in (src.."\n"):gmatch("(.-)\n") do i+=1 local c=l:gsub("%-%-.*","") for _,p in pats do if c:find(p) then o[#o+1]=name..i..": "..l:sub(1,w or 190) break end end end end
local M=G.MachineHud
show(M,"MH",440,480) show(M,"MH",795,812) show(M,"MH",1160,1200)
grep(M,"MH ",{"lbLine","repsLine%.","repsLine,"},230)
local K=UI.Kit.Source local m=at(K,"function Kit.Modal(") show(K,"Kit",m,m+215,190)
local Gd=game.ReplicatedStorage.Shared.Config.Guides.Source show(Gd,"Guides",262,282)
for _,s in game.StarterPlayer.StarterPlayerScripts:GetDescendants() do if s:IsA("LuaSourceContainer") then grep(s.Source,s.Name.." ",{"autoButton","autoLabel","AutoButton","GrowthSpurt%f[%W].-Body","%.Pct%f[%W]"},170) end end
grep(G.ProgressClient,"PC ",{"stripPct","stripTitle","setStripBar","stripOutline","setStripArt","stripBarFrame"},200)
return table.concat(o,"\n")

--=== 2026-12-22T17:38:25.236Z ===
local G=_G.guiStage local rep,span,log=G.rep,G.span,G.log table.clear(log)
G.ih=G.ih or {}
local function fin(name,s) G.ih[name]=s local f,e=loadstring(s) log[#log+1]=name.." "..tostring(f~=nil).." "..tostring(e) end
-- kit additions
local K=G.src.IronHouse
if not K:find("IronHouse.AutoMix",1,true) then
K=rep(K,"-- live text in the marker (numbers in Montserrat).",[==[
-- other scripts write plain text into a marker label: its numbers still come out in Montserrat
function IronHouse.AutoMix(label: TextLabel)
	local function run()
		local text = label.Text
		if string.find(text, "%d") and not string.find(text, "<font", 1, true) then label.Text = IronHouse.Mix(text) end
	end
	label:GetPropertyChangedSignal("Text"):Connect(run)
	run()
end
-- a tape as wide as its word: between `least` and `most` kit px; a longer word gets smaller instead
function IronHouse.FitTape(frame: GuiObject, label: TextLabel, least: number, most: number, size: number, room: number?)
	local function run()
		local k = math.max(frame.AbsoluteSize.Y / math.max(frame.Size.Y.Offset, 1), 0.01)
		local want = label.TextBounds.X / k * size / math.max(label.TextSize, 1) + (room or 16)
		local width = math.floor(math.clamp(want, least, most) + 0.5)
		local text = if want > most then math.max(9, math.floor(size * (most - (room or 16)) / math.max(want - (room or 16), 1))) else size
		if label.TextSize ~= text then label.TextSize = text end
		if frame.Size.X.Offset ~= width then frame.Size = UDim2.fromOffset(width, frame.Size.Y.Offset) end
	end
	label:GetPropertyChangedSignal("TextBounds"):Connect(function() task.defer(run) end)
	task.defer(run)
end

-- live text in the marker (numbers in Montserrat).]==])
G.src.IronHouse=K end
log[#log+1]="kit "..tostring(loadstring(K)~=nil)
-- SIDE MENU
local d=G.SideMenu
d=rep(d,"local New, Colors = Theme.New, Theme.Colors\n","local New, Colors = Theme.New, Theme.Colors\nlocal IronHouse = require(script.Parent.IronHouse)\nlocal IH = IronHouse.Colors\n")
d=rep(d,"SideMenu.TileSize = 60 ","SideMenu.TileSize = 72 ")
d=rep(d,"SideMenu.Gap = 5\n","SideMenu.Gap = 11\n")
d=rep(d,"{ Store = true, Inventory = true, Muscles = true }","{ Store = 1, Muscles = 2, Inventory = 3 }")
d=rep(d,"	table.sort(column, byOrder)\n","	table.sort(column, function(a, b) return SideMenu.ColumnIds[a.id] < SideMenu.ColumnIds[b.id] end)\n")
d=rep(d,"	local colGap = gap + 6\n","	local colGap = gap + 9\n")
d=rep(d,"Icon = 0.7, IconTop = 0.03,","Icon = 0.62, IconTop = 0.09,")
d=rep(d,"local function makeTile(id, labelText, iconFactory, cfg, parent)\n",[==[
-- (23 Dec, IRON HOUSE) each tile is a competition plate with its picture on the hub and its word on a strip of tape
local PLATE = { Store = "red", Muscles = "yellow", Inventory = "blue", Menu = "green", TopAdvent = "red", TopDaily = "blue", TopShow = "yellow", TopXPass = "green" }
local PLATES = { "red", "blue", "yellow", "green" }
local tileCount = 0
local function makeTile(id, labelText, iconFactory, cfg, parent)
	tileCount += 1
	local seed = tileCount
]==])
d=span(d,[[	local radius = math.floor(size * shape.Corner + 0.5)]],[[	local shade = New("Frame", { Name = "LockShade"]],[==[
	local radius = math.floor(size / 2)
	local button = New("TextButton", { Name = id, Text = "", AutoButtonColor = false, BackgroundTransparency = 1,
		Size = UDim2.fromOffset(size, size), Parent = parent })
	local face = New("Frame", { Name = "Face", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 2, Parent = button })
	IronHouse.Piece("plate_" .. (PLATE[id] or PLATES[(cfg.order or seed) // 1 % 4 + 1]), face, { Name = "Plate", ZIndex = 2 })
	IronHouse.Press(button, face)
]==])
d=rep(d,"local iconTop = math.floor(size * shape.IconTop + 0.5)","local iconTop = math.floor(size * 0.09 + 0.5)")
d=rep(d,"local iconSize = math.floor(size * shape.Icon)","local iconSize = math.floor(size * 0.62)")
d=span(d,[[	local label = New("TextLabel", { Name = "Label",]],"	-- (owner, 30 Nov: \"vfx art + animations",[==[
	local tapeH = math.floor(size * 0.33)
	local tape = New("Frame", { Name = "TapeLabel", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, math.floor(size * 0.04)), Size = UDim2.fromOffset(math.floor(size * 0.94), tapeH),
		ZIndex = 6, Parent = content })
	local tapeArt = IronHouse.Tape(tape, IH.Tape, seed, ({ -3, 2, -1.5, 3 })[seed % 4 + 1])
	local label = IronHouse.Word({ Name = "Label", Text = string.upper(cfg.label or labelText), TextSize = math.floor(size * 0.245), Size = UDim2.fromScale(1, 1), ZIndex = 7, Parent = tape })
	label:SetAttribute("AllowSmall", true)
	IronHouse.AutoMix(label)
	IronHouse.FitTape(tape, label, size * 0.88, size * 1.2, math.floor(size * 0.245), 14)
]==])
d=rep(d,"if showing and not Theme.ReducedMotion() then","if false then -- (IRON HOUSE: matte, and at most one idle movement on the screen)")
d=span(d,[[	local newTag = New("Frame", { Name = "NewTag",]],[[	local badgeScale = New("UIScale", { Parent = badge })]],[==[
	local newTag = New("Frame", { Name = "NewTag", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 4, 0, -2), Size = UDim2.fromOffset(math.floor(size * 0.56), math.floor(size * 0.27)), Visible = false, ZIndex = 8, Parent = face })
	IronHouse.Tape(newTag, IH.Yellow, 2, 3)
	IronHouse.Word({ Name = "Word", Text = "NEW", TextSize = math.floor(size * 0.2), Size = UDim2.fromScale(1, 1), ZIndex = 9, Parent = newTag })
	local badge = IronHouse.Dot({ Name = "Badge", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.9, 0.12), Size = UDim2.fromOffset(math.floor(size * 0.33), math.floor(size * 0.33)), Visible = false, ZIndex = 8, Parent = face })
]==])
d=rep(d,"face = face, border = border,","face = face,")
d=span(d,"		Theme.Tween(face, { BackgroundColor3 = (lit or entry.hover)","		Theme.Tween(grow, {","		Theme.Tween(tapeArt, { ImageColor3 = if lit then IH.Gold else IH.Tape }, 0.12)\n")
d=rep(d,"label.TextColor3 = if entry.locked then LOCK_GREY else WHITE","label.TextColor3 = if entry.locked then LOCK_GREY else IH.Ink")
do local i=0 for l in (d.."\n"):gmatch("(.-)\n") do i+=1 local c=l:gsub("%-%-.*","") if i>395 and (c:find("label%.") or c:find("entry%.border") or c:find("entry%.face") or c:find("[^%w]border[^%w]")) then log[#log+1]="SM "..i..": "..l:sub(1,170) end end end
fin("SideMenu",d)
-- TOP BAR
local t=G.TopBar
t=rep(t,"local TILE = 48\n","local TILE = 60\n")
t=rep(t,"	Loadline.HudPlate(plate, true)\n",[==[
	-- (23 Dec, IRON HOUSE) two strips of tape: the money on white, the muscle EXP on blue
	local IronHouse = require(script.Parent.IronHouse)
	local whiteTape = New("Frame", { Name = "CoinsTape", Size = UDim2.fromOffset(120, H), ZIndex = 1, Parent = plate })
	local blueTape = New("Frame", { Name = "ExpTape", Position = UDim2.fromOffset(110, 4), Size = UDim2.fromOffset(90, H - 4), ZIndex = 0, Parent = plate })
	IronHouse.Tape(whiteTape, IronHouse.Colors.Tape, 1, -1.2)
	IronHouse.Tape(blueTape, IronHouse.Colors.Blue, 2, 1)
]==])
t=rep(t,[[			{ New("UIStroke", { Color = Color3.fromHex("#080C14"), Thickness = 1.4 }) })
		l:SetAttribute("KeepColor", true)]],[[			{ New("UIStroke", { Color = Color3.fromHex("#080C14"), Thickness = 1.2, Transparency = if color == IronHouse.Colors.Ink then 1 else 0.55 }) })
		l:SetAttribute("KeepColor", true)
		l:SetAttribute("KeepFont", true)
		l:SetAttribute("KeepStroke", true)]])
t=rep(t,[[FontFace = require(script.Parent.UIFonts).Number, TextSize = size, TextColor3 = color,
			AnchorPoint = Vector2.new(0, 0.5)]],[[FontFace = IronHouse.Number, TextSize = size, TextColor3 = color,
			AnchorPoint = Vector2.new(0, 0.5)]])
t=rep(t,[[words("Coins", Color3.fromHex("#FFCA42"), 20)]],[[words("Coins", IronHouse.Colors.Ink, 23)]])
t=rep(t,[[words("Exp", Color3.new(1, 1, 1), 20)]],[[words("Exp", Color3.new(1, 1, 1), 19)
	bell.Visible = false]])
t=rep(t,[[BackgroundColor3 = Color3.fromHex("#59616A"), AnchorPoint = Vector2.new(0, 0.5), Size = UDim2.new(0, 1, 1, -20), ZIndex = 3, Parent = plate })
	local function half]],[[BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 0.5), Size = UDim2.new(0, 1, 1, -20), ZIndex = 3, Parent = plate })
	local function half]])
t=rep(t,"{ coin, 25, 7 }, { coins, coins.AbsoluteSize.X / k, 12 }, { line, 1, 11 }, { bell, 25, 7 }, { exp, exp.AbsoluteSize.X / k, 14 }","{ coin, 25, 6 }, { coins, coins.AbsoluteSize.X / k, 14 }, { line, 1, 9 }, { exp, exp.AbsoluteSize.X / k, 16 }")
t=rep(t,[[				Layout.Set(expButton, "Position", UDim2.fromOffset(math.floor(x), 0))
]],[[				Layout.Set(expButton, "Position", UDim2.fromOffset(math.floor(x), 0))
				Layout.Set(whiteTape, "Size", UDim2.fromOffset(math.floor(x), H))
				Layout.Set(blueTape, "Position", UDim2.fromOffset(math.floor(x) - 7, 4))
]])
t=rep(t,[[		Layout.Set(expButton, "Size", UDim2.new(1, -expButton.Position.X.Offset, 1, 0))
]],[[		Layout.Set(expButton, "Size", UDim2.new(1, -expButton.Position.X.Offset, 1, 0))
		Layout.Set(blueTape, "Size", UDim2.fromOffset(width - blueTape.Position.X.Offset, H - 4))
]])
t=rep(t,[['<font size="14" color="#B9BFC7"> EXP</font>']],[['<font family="rbxasset://fonts/families/PermanentMarker.json" weight="400"> EXP</font>']])
fin("TopBar",t)
-- BOOSTS
local b=G.ActiveBoostsClient
b=rep(b,"local PER_ROW = 4\n","local PER_ROW = 3 -- (23 Dec, IRON HOUSE: a strip of tape each)\nlocal IronHouse = require(Shared.UI.IronHouse)\n")
b=span(b,"local function makeRow(row: {string}, right: number, y: number)","\nlocal function readMultiplier(name: string): number",[==[
local function makeRow(row: {string}, right: number, y: number)
	local x, icon = 0, BADGE_H - 8
	for i = #row, 1, -1 do
		local label = row[i]
		local words = shortOf(label)
		local today = string.find(words, "%a%a") ~= nil
		local w = itemWidth(words) + 18
		local strip = Theme.New("Frame", { Name = "Boosts", AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromOffset(right - x, y), Size = UDim2.fromOffset(w, BADGE_H), Parent = badgeHolder })
		IronHouse.Tape(strip, if today then IronHouse.Colors.Ember else IronHouse.Colors.Tape, i + y, ({ -1.5, 1.2, -1 })[i % 3 + 1])
		Theme.New("ImageLabel", { Name = "Icon", BackgroundTransparency = 1, Image = Icon3D[iconOf[label] or "sparkles"] or Icon3D.sparkles, ScaleType = Enum.ScaleType.Fit,
			AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 9, 0.5, 0), Size = UDim2.fromOffset(icon, icon), ZIndex = 3, Parent = strip })
		IronHouse.Word({ Name = "Words", Text = words, TextSize = BADGE_TEXT, TextColor3 = if today then Color3.new(1, 1, 1) else IronHouse.Colors.Ink,
			Position = UDim2.fromOffset(9 + icon + 3, 0), Size = UDim2.new(1, -(icon + 18), 1, 0), ZIndex = 3, Parent = strip })
		x += w + 3
	end
end
]==])
b=rep(b,"	Loadline.HudPlate(plate, true)\n","	Loadline.HudPlate(plate, true)\n","x")
fin("ActiveBoostsClient",b)
G.ih.TopBarClient=G.TopBarClient G.ih.MusicPlayerClient=G.MusicPlayerClient G.ih.RightColumn=G.RightColumn
return table.concat(log,"\n")

--=== 2026-12-22T17:39:22.016Z ===
local G=_G.guiStage local rep,span,log=G.rep,G.span,G.log table.clear(log)
local function fin(name,s) G.ih[name]=s local f,e=loadstring(s) log[#log+1]=name.." "..tostring(f~=nil).." "..tostring(e) end
-- GROWTH: plates on a barbell
local p=G.ProgressClient
p=rep(p,[[local strip = Theme.Button("Quiet", { Name = "Strip",]],[[local IronHouse = require(Shared.UI.IronHouse)
local strip = New("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Name = "Strip",]])
p=rep(p,[[Size = UDim2.fromOffset(RightColumn.Width, RightColumn.QuestCardHeight()), Visible = false }, {})]],[[Size = UDim2.fromOffset(RightColumn.Width, RightColumn.QuestCardHeight()), Visible = false })]])
p=rep(p,"Theme.SetChrome(strip)\n","")
p=rep(p,"local stripOutline = outliner(strip, 14)","local function stripOutline() end -- (23 Dec, IRON HOUSE: no card, chalk words and a barbell on the world)")
p=rep(p,"local function setStripBar(f: number) setStripBarRaw(if f > 0 then math.max(f, 0.07) else 0) end",[==[
local stripBell, setStripBell = IronHouse.Barbell({ Name = "Barbell", Position = UDim2.fromOffset(0, 29), Size = UDim2.new(1, 0, 0, 36), ZIndex = 20, Parent = strip })
local stripToGo = IronHouse.Word({ Name = "ToGo", TextSize = 18, TextColor3 = IronHouse.Colors.Gold, AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.fromOffset(150, 26),
	TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 20, Parent = strip }, true)
local function setStripBar(f: number)
	local left = setStripBell(f)
	stripToGo.Text = if left <= 0 then "RACK'S FULL!" else IronHouse.Mix(left .. (if left == 1 then " PLATE TO GO" else " PLATES TO GO"))
end]==])
p=span(p,"	-- (22 Dec, GUI redo round 2) one big green arrow = grow; no arm, no divider","	-- (18 Dec, owner on a close-up:","")
p=span(p,"	Kit.Fit(stripTitle, 19, 12)\n","	strip:GetAttributeChangedSignal(\"Pager\"):Connect(layoutStrip)",[==[
	caps.Visible, stripBarFrame.Visible, stripPct.Visible = false, false, false
	for _, label in ipairs({ stripTitle, stripNeeds }) do
		for _, d in ipairs(label:GetChildren()) do if d:IsA("UIStroke") then d:Destroy() end end
		for _, keep in ipairs({ "KeepFont", "KeepColor", "KeepStroke" }) do label:SetAttribute(keep, true) end
		label.RichText, label.FontFace = true, IronHouse.Marker
		New("UIStroke", { Color = Color3.fromHex("#0B0C0D"), Thickness = 1.7, Transparency = 0.1, Parent = label })
		IronHouse.AutoMix(label)
	end
	stripTitle.TextSize, stripNeeds.TextSize = 21, 15
	local function layoutStrip()
		local pad = if strip:GetAttribute("Pager") == true then 26 else 0
		stripTitle.Position, stripTitle.Size = UDim2.fromOffset(2, 0), UDim2.new(1, -(150 + pad), 0, 26)
		stripToGo.Position = UDim2.new(1, -pad, 0, 0)
		stripBell.Size = UDim2.new(1, -pad, 0, 36)
		stripNeeds.Position, stripNeeds.Size = UDim2.fromOffset(2, 66), UDim2.new(1, -pad, 0, 18)
	end
]==])
p=rep(p,"	Theme.SetButtonStyle(strip, \"Quiet\")\n","")
p=rep(p,"	setStripArt(stripTheme) --","	stripArtLayer.Visible = false --")
p=rep(p,"stripNeeds.Text ~= \"\" then 78 else 62)","stripNeeds.Text ~= \"\" then 86 else 66)")
p=rep(p,"	stripTitle.TextColor3 = if ready or hallReady then stripColor else Colors.Text\n","	stripTitle.TextColor3 = if ready or hallReady then IronHouse.Colors.Gold else IronHouse.Colors.Chalk\n	stripNeeds.TextColor3 = IronHouse.Colors.Chalk\n")
fin("ProgressClient",p)
-- LIFTING HUD
local m=G.MachineHud
m=rep(m,"	-- (22 Dec, GUI redo round 2) the whole weight plate bottom-right","	local IronHouse = require(script.Parent.IronHouse)\n	local IH = IronHouse.Colors\n	-- (22 Dec, GUI redo round 2) the whole weight plate bottom-right")
m=span(m,"	hud.rackLabel = Kit.Title({ Name = \"Text\", Text = \"CHANGE\"","	Theme.BindPress(hud.rackOpen)",[==[
	hud.changeTape = New("Frame", { Name = "ChangeTape", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.fromScale(1, 0.5), Size = UDim2.new(0, 112, 0, 42), ZIndex = 5, Parent = hud.rackOpen })
	IronHouse.Tape(hud.changeTape, IH.Blue, 2, 1.6)
	hud.rackLabel = IronHouse.Word({ Name = "Text", Text = "CHANGE", TextSize = 20, TextColor3 = Color3.new(1, 1, 1), Size = UDim2.fromScale(1, 1), ZIndex = 6, Parent = hud.changeTape })
	New("UIStroke", { Color = Color3.new(0, 0, 0), Thickness = 1.2, Transparency = 0.5, Parent = hud.rackLabel })
]==])
m=rep(m,"		require(script.Parent.Loadline).HudPlate(plate, true)\n		New(\"Frame\", { Name = \"Divider\", BorderSizePixel = 0, BackgroundColor3 = Color3.fromHex(\"#59616A\"),","		local weightTape = frame({ Name = \"WeightTape\", Size = UDim2.new(1, 0, 1, 0), ZIndex = 1, Parent = plate })\n		IronHouse.Tape(weightTape, IH.Tape, 3, -1.2)\n		New(\"Frame\", { Name = \"Divider\", BackgroundTransparency = 1, BorderSizePixel = 0,")
m=rep(m,"		repsLine.TextYAlignment = Enum.TextYAlignment.Bottom\n",[==[
		repsLine.TextYAlignment = Enum.TextYAlignment.Bottom
		for _, l in ipairs({ repsLine, lbLine }) do
			l.FontFace = IronHouse.Number
			l:SetAttribute("KeepFont", true)
			l:SetAttribute("KeepStroke", true)
		end
		do -- the weight is ink on tape: its light states come out as ink, a warning as marker red
			local busy = false
			local function inkIt()
				if busy then return end
				local c = lbLine.TextColor3
				local want = if c.R > 0.75 and c.G < 0.55 then IH.Red else IH.Ink
				if c ~= want then busy = true lbLine.TextColor3 = want busy = false end
				local edge = lbLine:FindFirstChildOfClass("UIStroke")
				if edge then edge.Transparency = 1 end
			end
			lbLine:GetPropertyChangedSignal("TextColor3"):Connect(inkIt)
			inkIt()
		end
		local tally
		tally, hud.setTally = IronHouse.Tally({ Name = "Tally", AnchorPoint = Vector2.new(1, 0.5), Size = UDim2.fromOffset(72, 62), ZIndex = 3, Parent = readout })
		repsLine:GetPropertyChangedSignal("TextBounds"):Connect(function() if hud.placeReadout then Layout.Dirty(hud.placeReadout) end end)
]==])
m=rep(m,[["</font>" .. (if n == 1 then " REP" else " REPS")]],[['</font><font family="rbxasset://fonts/families/PermanentMarker.json" weight="400">' .. (if n == 1 then " REP" else " REPS") .. "</font>"
			if hud.setTally then hud.setTally(n) end]])
m=rep(m,[[		Layout.Set(plate:FindFirstChild("Divider"), "Visible", change)
]],[[		Layout.Set(plate:FindFirstChild("WeightTape"), "Size", UDim2.new(1, if change then -104 else 0, 1, 0))
		local tally = readout:FindFirstChild("Tally")
		if tally then
			Layout.Set(tally, "Position", UDim2.new(1, -4 - math.ceil(reps.TextBounds.X / k) - 14, 1, -(plateH + 36)))
			Layout.Set(tally, "Visible", not (inset and small))
		end
]])
m=rep(m,"	require(script.Parent.Loadline).HudPlate(hud.exitButton, true)\n	Kit.Title({ Name = \"Text\", Text = \"STOP\", TextSize = 20, Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 6, Parent = hud.exitButton })","	IronHouse.Tape(hud.exitButton, IH.Red, 1, 1.8)\n	New(\"UIStroke\", { Color = Color3.new(0, 0, 0), Thickness = 1.2, Transparency = 0.5, Parent = IronHouse.Word({ Name = \"Text\", Text = \"STOP\", TextSize = 23, TextColor3 = Color3.new(1, 1, 1), Size = UDim2.fromScale(1, 1), ZIndex = 6, Parent = hud.exitButton }) })")
-- stamina = a shaker, pump = an arm
m=rep(m,"		require(script.Parent.Loadline).HudPlate(card, true) -- (22 Dec, GUI redo: the HUD's plate, STAMINA over PUMP)\n",[==[
		card.BackgroundTransparency = 1
		-- (23 Dec, IRON HOUSE) stamina is a shaker bottle that empties, the pump an arm that swells
		local shaker, setShaker = IronHouse.Shaker({ Name = "Shaker", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0), Size = UDim2.fromOffset(60, 97), ZIndex = 2, Parent = card })
		hud.arm = New("ImageLabel", { Name = "Arm", BackgroundTransparency = 1, Image = (UIConfig.Icon3D and UIConfig.Icon3D["biceps-flexed"]) or "", ScaleType = Enum.ScaleType.Fit, AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(1, -52, 1, -22), Size = UDim2.fromOffset(62, 62), ZIndex = 2, Parent = card })
		hud.pumpTape = New("Frame", { Name = "PumpTape", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(1, -52, 1, 0), Size = UDim2.fromOffset(96, 28), ZIndex = 3, Parent = card })
		IronHouse.Tape(hud.pumpTape, IH.Ember, 3, -2)
]==])
m=rep(m,[[Name = "Caption", FontFace = heavy, Text = "STAMINA", TextSize = 18, TextColor3 = Color3.new(1, 1, 1), Position = UDim2.fromOffset(40, 8),
			Size = UDim2.new(1, -150, 0, 24)]],[[Name = "Caption", FontFace = IronHouse.Marker, Text = "STAMINA", TextSize = 18, TextColor3 = IH.Chalk, Position = UDim2.new(0, 68, 1, -26),
			Size = UDim2.fromOffset(100, 24)]])
m=rep(m,"		Kit.Fit(caption, 18, 11)\n","		caption:SetAttribute(\"KeepFont\", true)\n		Kit.Fit(caption, 18, 15)\n")
m=rep(m,"		New(\"ImageLabel\", { Name = \"Bolt\", BackgroundTransparency = 1,","		track.Visible = false\n		New(\"ImageLabel\", { Name = \"Bolt\", Visible = false, BackgroundTransparency = 1,")
m=rep(m,[[Text = "", RichText = true, TextSize = 21, TextColor3 = Color3.new(1, 1, 1), AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -13, 0, 8), Size = UDim2.fromOffset(120, 24), TextXAlignment = Enum.TextXAlignment.Right,]],[[Text = "", RichText = true, TextSize = 36, TextColor3 = IH.Chalk, AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 68, 1, -24), Size = UDim2.fromOffset(100, 36), TextXAlignment = Enum.TextXAlignment.Left,]])
m=rep(m,"New(\"ImageLabel\", { Name = \"Flame\", BackgroundTransparency = 1,","New(\"ImageLabel\", { Name = \"Flame\", Visible = false, BackgroundTransparency = 1,")
m=span(m,"		local pumpWord = txt({ Name = \"PumpWord\"","		hud.pumpWord, hud.pumpPct = pumpWord, pumpPct",[==[
		local pumpWord = IronHouse.Word({ Name = "PumpWord", Text = "PUMP", TextSize = 18, TextColor3 = Color3.new(1, 1, 1), Size = UDim2.fromScale(1, 1), ZIndex = 5, Parent = hud.pumpTape })
		New("UIStroke", { Color = Color3.new(0, 0, 0), Thickness = 1.2, Transparency = 0.5, Parent = pumpWord })
		IronHouse.AutoMix(pumpWord)
		IronHouse.FitTape(hud.pumpTape, pumpWord, 82, 136, 18, 18)
		local pumpPct = nil
]==])
m=rep(m,"						fill.Visible = now > 0.5\n","						fill.Visible = now > 0.5\n						setShaker(if endless then 1 else now / max)\n")
m=rep(m,"						FX.low = low\n","						FX.low = low\n						barText.TextColor3 = if low then Color3.fromHex(\"#FF6B5E\") elseif endless then IH.Gold else IH.Chalk\n")
m=rep(m,[[(math.floor(now + 0.5) .. '<font size="14" color="#B9BFC7"> / ' .. math.floor(max + 0.5) .. "</font>")]],[[tostring(math.floor(now + 0.5))]])
m=span(m,"			Layout.Set(track, \"Position\", UDim2.fromOffset(13, if phone","		panel.Visible = false\n		panel:GetPropertyChangedSignal",[==[
			hud.repPumpBar.Visible = false
		end
]==])
m=span(m,"			local wave = if MachineHud.LayoutMode() == \"phone\" then 0 else 0.5","	-- every tap: REP pops a little",[==[
			local call = pumped or amount >= 0.999
			local wave = if call and not (Theme.ReducedMotion and Theme.ReducedMotion()) then 0.5 + 0.5 * math.sin(now * 7) else 0
			hud.repPumpBar.Visible = false
			hud.pumpWord.Text = if pumped then "MAX PUMP!" elseif call then require(script.Parent.ActiveRep).TapWord() .. " TO PUMP!"
				elseif amount > 0.001 then "PUMP " .. math.floor(amount * 100 + 0.5) .. "%" else "PUMP"
			local px = math.floor(44 + 22 * amount + 6 * wave + 0.5)
			if hud.arm.Size.X.Offset ~= px then hud.arm.Size = UDim2.fromOffset(px, px) end
		end
		-- AUTO REP on tape: the real button (its pass, lock and on / off logic, MachineClient) stays right under it, unseen
		local autoTape = New("Frame", { Name = "AutoTape", AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(150, 36), Visible = false, ZIndex = 6, Parent = hud.repButton.Parent })
		local autoArt = IronHouse.Tape(autoTape, IH.Tape, 2, -2)
		local autoWord = IronHouse.Word({ Name = "Text", Text = "AUTO REP", TextSize = 20, Size = UDim2.fromScale(1, 1), ZIndex = 7, Parent = autoTape })
		local autoLock = New("ImageLabel", { Name = "Lock", BackgroundTransparency = 1, Image = (UIConfig.Glyphs and UIConfig.Glyphs.lock) or UIConfig.Icons["lock"], ImageColor3 = IH.Red, ScaleType = Enum.ScaleType.Fit,
			AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.5, 0), Size = UDim2.fromOffset(20, 20), Visible = false, ZIndex = 7, Parent = autoTape })
		hud.autoTape = autoTape
		local baseAuto = hud.setAuto
		function hud.setAuto(mode: string)
			baseAuto(mode)
			local locked = mode == "off" or mode == "locked"
			autoTape.Visible = hud.autoButton.Visible
			autoWord.Text = if mode == "on" then "AUTO: ON" else "AUTO REP"
			autoWord.TextColor3 = if mode == "on" then Color3.new(1, 1, 1) else IH.Ink
			autoArt.ImageColor3 = if mode == "on" then IH.Green else IH.Tape
			autoLock.Visible = locked
			autoWord.Position, autoWord.Size = UDim2.fromOffset(if locked then 26 else 0, 0), UDim2.new(1, if locked then -30 else 0, 1, 0)
		end
		hud.autoButton:GetPropertyChangedSignal("Visible"):Connect(function() autoTape.Visible = hud.autoButton.Visible end)
	end

]==])
m=rep(m,"		if auto.Parent ~= holder then auto.Parent = holder end\n",[==[
		if not hud.autoGhost then
			hud.autoGhost = New("CanvasGroup", { Name = "AutoGhost", BackgroundTransparency = 1, GroupTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 5, Parent = holder })
		end
		if auto.Parent ~= hud.autoGhost then auto.Parent = hud.autoGhost end
]==])
m=rep(m,"			Layout.Set(auto, \"Position\", UDim2.new(0, (hud.cardLeft or edge) + cw / 2, 1, -(hud.cardUnder + cardSize.Y + rowGap + h / 2)))\n",[==[
			Layout.Set(auto, "Position", UDim2.new(0, (hud.cardLeft or edge) + cw / 2, 1, -(hud.cardUnder + cardSize.Y + rowGap + h / 2)))
			if hud.autoTape then Layout.Set(hud.autoTape, "Position", UDim2.new(0, (hud.cardLeft or edge) + 76, 1, -(hud.cardUnder + cardSize.Y + rowGap + h / 2))) end
]==])
fin("MachineHud",m)
-- TIMING BAR
local r=G.ActiveRep
r=rep(r,"local function build()\n","local IronHouse = require(Shared.UI.IronHouse)\nlocal function build()\n")
r=rep(r,"local W, H = 270, 16 -- mockup px","local W, H = 290, 24 -- mockup px (23 Dec, IRON HOUSE: a barbell; the peg slides over amber = good, green tape = perfect)")
r=rep(r,"UDim2.fromOffset(W, 44)","UDim2.fromOffset(W, 54)")
r=rep(r,"	track.Parent = holder\n","	track.BackgroundTransparency = 1\n	track.Parent = holder\n	IronHouse.Piece(\"shaft\", track, { Size = UDim2.new(1, 0, 0, 13), SliceScale = 0.4, ZIndex = 1 })\n")
r=rep(r,"stroke.Color, stroke.Thickness, stroke.Transparency = C.Seam, 1.5, 0","stroke.Color, stroke.Thickness, stroke.Transparency, stroke.Enabled = C.Seam, 1.5, 0, false")
r=rep(r,"	zone.Parent = track\n","	zone.BackgroundColor3, zone.ZIndex = IronHouse.Colors.Yellow, 2\n	zone.Parent = track\n	do\n		local edge = Instance.new(\"UIStroke\")\n		edge.Color, edge.Thickness, edge.Parent = IronHouse.Colors.Ink, 1.6, zone\n	end\n")
r=rep(r,"	sweet.Parent = track\n","	sweet.BackgroundColor3, sweet.ZIndex = IronHouse.Colors.Green, 3\n	sweet.Parent = track\n	IronHouse.Tape(sweet, IronHouse.Colors.Green, 1)\n	sweet.BackgroundTransparency = 0\n")
r=rep(r,"	tick.Parent = track\n","	tick.BackgroundTransparency, tick.Size, tick.ZIndex = 1, UDim2.new(0, 12, 1, 16), 4\n	tick.Parent = track\n	IronHouse.Piece(\"peg\", tick, { ZIndex = 4 })\n")
r=rep(r,"Loadline.Fonts.Heading, 18, C.Chalk, \"\"","IronHouse.Marker, 20, IronHouse.Colors.Chalk, \"\"\n	word.RichText = true\n	IronHouse.AutoMix(word)")
r=rep(r,"UDim2.new(0.5, 0, 1, -(H + 4))","UDim2.new(0.5, 0, 1, -(H + 8))")
fin("ActiveRep",r)
return table.concat(log,"\n")

--=== 2026-12-22T17:40:05.531Z ===
local G=_G.guiStage local rep,span,log=G.rep,G.span,G.log table.clear(log)
local function fin(name,s) G.ih[name]=s local f,e=loadstring(s) log[#log+1]=name.." "..tostring(f~=nil).." "..tostring(e) end
local s=G.StatsClient
s=rep(s,"local W, H = 520, 330 ","local W, H = 540, 330 ")
s=rep(s,"local STAGE_W, STAGE_FOOT = 310, 58 ","local STAGE_W, STAGE_FOOT = 320, 0 ")
s=rep(s,"maxHeight = 420,","maxHeight = 450,")
s=span(s,"-- (22 Dec, GUI redo round 2, rated 8 against 4.5) left:","-- the stage: a frame round the left of the screen",[==[
-- (23 Dec, IRON HOUSE) the window is the coach's clipboard: six taped photos, weakest first (a red marker ring round it), each
-- group's progress as plates on a small barbell, the coach's note and ONE strip of ember tape that takes you to a machine.
-- Left of it your real character stands in front of a height chart (startShowcase below).
local Loadline = require(Shared.UI.Loadline)
local IronHouse = require(Shared.UI.IronHouse)
local IH = IronHouse.Colors
do -- the clipboard takes the window's place: the kit's plate, header and tabs step back, the X becomes a marker X
	local panel = modal.panel
	local keep = { Body = true, [modal.closeButton.Name] = true }
	for _, child in ipairs(panel:GetChildren()) do
		if child:IsA("GuiObject") and not keep[child.Name] then child.Visible = false
		elseif child:IsA("UIStroke") then child.Enabled = false
		elseif child:IsA("UIGradient") then child.Enabled = false
		elseif child:IsA("Folder") then child:Destroy() end
	end
	local function clear() if panel.BackgroundTransparency ~= 1 then panel.BackgroundTransparency = 1 end end
	panel:GetPropertyChangedSignal("BackgroundTransparency"):Connect(clear)
	clear()
	IronHouse.Clipboard(panel)
	IronHouse.MarkerClose(modal.closeButton)
	modal.closeButton.Position = UDim2.new(1, -20, 0, 30)
	modal.body.Position, modal.body.Size = UDim2.fromOffset(28, 72), UDim2.new(1, -56, 1, -72 - 24)
	IronHouse.Word({ Name = "Heading", Text = "MY BODY", TextSize = 34, Position = UDim2.fromOffset(30, 32), Size = UDim2.fromOffset(190, 38), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3, Parent = panel })
end
local tabTapes = {}
for i, spec in ipairs({ { "Muscles", "BODY" }, { "Glow", "GLOW" }, { "Lifts", "LIFTS" } }) do
	local button = IronHouse.TapeButton(spec[2], { Name = "Tape" .. spec[1], AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -84 - (3 - i) * 80, 0, 34), Size = UDim2.fromOffset(80, 34), ZIndex = 4, Parent = modal.panel },
		{ textSize = 18, seed = i, tilt = ({ -1.5, 1.2, -1 })[i] })
	button.Activated:Connect(function() UIBus.OpenStats:Fire(spec[1]) end)
	tabTapes[spec[1]] = button
end
local function paintTabs()
	for id, button in pairs(tabTapes) do
		button.Tape.ImageColor3 = if pages[id] and pages[id].Visible then IH.Yellow else IH.Tape
		button.ZIndex = if pages[id] and pages[id].Visible then 5 else 4
	end
end
for id, page in pairs(pages) do
	page:GetPropertyChangedSignal("Visible"):Connect(function() task.defer(paintTabs) end)
	-- (the other two tabs keep their dark cards for now: they lie on a slate, so their light words stay readable)
	if id ~= "Muscles" then
		New("Frame", { Name = "Slate", BackgroundColor3 = Color3.fromHex("#22262A"), BorderSizePixel = 0, Position = UDim2.fromOffset(-8, -6), Size = UDim2.new(1, 16, 1, 12), ZIndex = 0, Parent = page })
	end
end
local GROUP_ART = table.clone(require(Config.RunCards).Art.Types)
GROUP_ART.Shoulders = "rbxassetid://85123840279331" -- (the run card one shows a back; this one lights the two shoulders)
local goalBox = New("Frame", { Name = "Body", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 28), Parent = pages.Muscles })
local goalTitle = IronHouse.Word({ Name = "Title", TextSize = 18, Size = UDim2.new(0.36, 0, 1, 0), TextXAlignment = Enum.TextXAlignment.Left, Parent = goalBox })
IronHouse.AutoMix(goalTitle)
local goalPct = IronHouse.Figure({ Name = "Pct", TextSize = 18, AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.new(0.14, 0, 1, 0), TextXAlignment = Enum.TextXAlignment.Right, Parent = goalBox })
-- (the first-open tour points at "Body.GrowthSpurt": Config/Guides)
local _, setGoalBar = IronHouse.Barbell({ Name = "GrowthSpurt", Position = UDim2.new(0.36, 0, 0, 2), Size = UDim2.new(0.5, 0, 0, 24), Parent = goalBox }, { paper = true })

local grid = New("Frame", { Name = "Right", BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 32), Size = UDim2.new(1, 0, 1, -32 - 54), Parent = pages.Muscles }, {
	New("UIGridLayout", { CellSize = UDim2.new(1 / 3, -8, 0.5, -5), CellPadding = UDim2.fromOffset(12, 10), SortOrder = Enum.SortOrder.LayoutOrder }),
})
local goTrain -- (below)
local cards = {}
local TILT = { -1.6, 1.2, -0.9, 1.5, -1.2, 0.9 }
for index, spec in ipairs(CARDS) do
	local card = New("TextButton", { Name = spec.id, LayoutOrder = index, Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Parent = grid })
	local photo = New("Frame", { Name = "Photo", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Rotation = TILT[index] or 0, Parent = card })
	IronHouse.Piece("photo", photo, { ZIndex = 0 })
	New("ImageLabel", { Name = "Art", BackgroundColor3 = Color3.fromHex("#111214"), BorderSizePixel = 0, Image = GROUP_ART[spec.group], ScaleType = Enum.ScaleType.Crop, Position = UDim2.fromOffset(5, 5),
		Size = UDim2.new(1, -10, 1, -47), ZIndex = 1, Parent = photo })
	local name = IronHouse.Word({ Name = "Label", TextSize = 17, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 8, 1, -20), Size = UDim2.new(1, -16, 0, 22),
		TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 2, Text = string.upper(spec.id), Parent = photo })
	Kit.Fit(name, 17, 13)
	local pct = IronHouse.Figure({ Name = "Pct", TextSize = 16, AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -8, 1, -20), Size = UDim2.fromOffset(50, 22), TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 2, Parent = photo })
	local _, setBar = IronHouse.Barbell({ Name = "Bar", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -4), Size = UDim2.new(1, -14, 0, 17), ZIndex = 2, Parent = photo }, { paper = true })
	-- the one to train next: the coach's red marker ring
	local ring = IronHouse.Piece("circle", photo, { Name = "Next", Size = UDim2.new(1, 22, 1, 18), Visible = false, ZIndex = 6 })
	IronHouse.Press(card, photo)
	card.Activated:Connect(function() if goTrain then goTrain(spec.group) end end)
	cards[spec.id] = { card = card, setBar = setBar, pct = pct, spec = spec, ring = ring }
end
-- the coach's note, and the one main action: TAP TO GROW when a Growth Spurt is ready, else TRAIN <the weakest group>
local note = IronHouse.Word({ Name = "Note", TextSize = 19, TextColor3 = IH.Red, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(0.34, 0, 0, 46), TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left, Rotation = -2.5, Parent = pages.Muscles })
local trainButton, trainLabel = IronHouse.TapeButton("TRAIN", { Name = "Train", AnchorPoint = Vector2.new(1, 1), Position = UDim2.fromScale(1, 1), Size = UDim2.new(0.64, 0, 0, 48), Parent = pages.Muscles },
	{ color = IH.Ember, textSize = 28, seed = 2, tilt = -1 })
trainButton.Activated:Connect(function() IronHouse.Puff(trainButton) end)
local trainGroup, growReady = nil, false

]==])
s=rep(s,[[Active = true, Visible = false, Parent = modal.group }, {
	New("UIStroke", { Color = Color3.fromHex("#49525B"), Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
})]],[[Active = true, Visible = false, Parent = modal.group })]])
s=span(s,"local stageFoot = New(\"Frame\", { Name = \"You\"","-- the room round the window goes dark",[==[
-- the height chart on the wall: its foot at your feet, a chalk line at the top of your head, your height on tape
local chart = New("Frame", { Name = "Chart", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0.02, 0.95), Size = UDim2.new(0, 42, 0.93, 0), ZIndex = 2, Parent = stageView })
IronHouse.Piece("ruler", chart, { ZIndex = 2 })
local headLine = New("Frame", { Name = "HeadLine", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0.02, 0.1), Size = UDim2.new(0.8, 0, 0, 8), ZIndex = 3, Parent = stageView })
IronHouse.Piece("dashes", headLine, { ZIndex = 3 })
local heightTape = New("Frame", { Name = "HeightTape", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 34, 0, -2), Size = UDim2.fromOffset(110, 36), ZIndex = 4, Parent = headLine })
IronHouse.Tape(heightTape, IH.Tape, 3, -2.5)
local heightLabel = IronHouse.Figure({ Name = "Height", TextSize = 24, Size = UDim2.fromScale(1, 1), ZIndex = 5, Parent = heightTape })
IronHouse.FitTape(heightTape, heightLabel, 80, 170, 24, 30)
]==])
s=rep(s,"BackgroundTransparency = 0.38, BorderSizePixel = 0, Visible = false, ZIndex = 0, Parent = modal.gui })","BackgroundTransparency = 0.25, BorderSizePixel = 0, Visible = false, ZIndex = 0, Parent = modal.gui })\n	New(\"UIGradient\", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.35, 0), NumberSequenceKeypoint.new(1, 0) }), Parent = shades[i] })")
s=rep(s,"			entry.c.ring.Transparency = if nextUp then 0.1 else 1\n			if entry.c.glow then entry.c.glow.Transparency = if nextUp then 0.45 else 1 end\n			entry.c.pct.TextColor3 = if nextUp then TEAL else Theme.TextColor.Primary\n","			entry.c.ring.Visible = nextUp\n			entry.c.pct.TextColor3 = if nextUp then IH.Red else IH.Ink\n")
s=rep(s,[[string.format("Grow to spurt %d", (data.growthSpurts or 0) + 1)]],[[string.format("NEXT: SPURT %d", (data.growthSpurts or 0) + 1)]])
s=rep(s,[[if ready then "Ready to grow!" elseif progress.maxed then (maxedWords or "Your full physique")]],[[if ready then "READY TO GROW!" elseif progress.maxed then string.upper(maxedWords or "FULL PHYSIQUE")]])
s=rep(s,"		trainGroup = order[1].group.id\n",[==[
		trainGroup = order[1].group.id
		local weakest = string.upper(order[1].group.name)
		note.Text = if ready then "TIME TO GROW!" elseif order[1].share >= 0.995 then "LOOKING HUGE!" else weakest .. (if string.sub(weakest, -1) == "S" then " ARE SLACKING!" else " IS SLACKING!")
]==])
s=rep(s,"		spurtLabel.Text = \"Spurt \" .. (data.growthSpurts or 0)\n","")
s=rep(s,"{ pos.X + size.X, pos.Y, 1 - pos.X - size.X, size.Y } }","{ pos.X + size.X * 0.7, 0, 1 - pos.X - size.X * 0.7, 1 } }")
s=rep(s,"			shades[i].Visible = true\n","			shades[i].Visible = i == 4 -- (your side of the room stays clear)\n")
s=rep(s,"		fov = math.clamp(math.deg(2 * math.atan(need / (2 * distance))), 20, 85)\n",[==[
		fov = math.clamp(math.deg(2 * math.atan(need / (2 * distance))), 20, 85)
		-- the chart: how much of the stage your body takes, and where your head ends (the box keeps 12% for the hair)
		local share = tall / (2 * distance * math.tan(math.rad(fov) / 2)) / math.max(size.Y, 0.01)
		headLine.Position = UDim2.fromScale(0.02, math.clamp(0.5 - share / 2 + share * 0.06, 0.1, 0.9))
		chart.Position = UDim2.fromScale(0.02, math.clamp(0.5 + share / 2 + 0.01, 0.2, 1))
		chart.Size = UDim2.new(0, 42, math.clamp(0.5 + share / 2 - 0.02, 0.2, 0.98), 0)
]==])
local i=0 for l in (s.."\n"):gmatch("(.-)\n") do i+=1 if l:find("TEAL") or l:find("spurtLabel") or l:find("stageFoot") or l:find("Loadline") then log[#log+1]=i..": "..l:sub(1,150) end end
fin("StatsClient",s)
return table.concat(log,"\n")

--=== 2026-12-22T17:40:52.693Z ===
local G=_G.guiStage local o={}
local names={"StatsClient","MachineHud","ActiveRep","PlateRack","TutorialClient","NextGoalClient","TrainerCameraFade","TopBar","TopBarClient","MusicPlayerClient","RightColumn","SideMenu","ProgressClient","ActiveBoostsClient","MachineSignsClient","AdventClient"}
for _,n in names do for _,r in {game.ReplicatedStorage,game.StarterPlayer,game.StarterGui,game.ReplicatedFirst} do for _,s in r:GetDescendants() do if s.Name==n and s:IsA("LuaSourceContainer") then
 local refs=select(2,s.Source:gsub("script[%.:]",""))
 local newsrc=G.ih[n] or G[n]
 local pats={} for l in newsrc:gmatch("[^\n]+") do if l:find("script%.") or l:find("script:") or l:find("%(script%)") then pats[#pats+1]=l:match("[^%s=(]*script[%.:%)][%w%.:%(\"]*") end end
 o[#o+1]=n.." "..s:GetFullName().." "..s.ClassName.." same="..tostring(G.orig[n]==s.Source).." children="..#s:GetChildren().." ih="..tostring(G.ih[n]~=nil).." enabled="..tostring(s:IsA("ModuleScript") or s.Enabled).." len="..#newsrc.." :: "..table.concat(pats," , "):sub(1,300) end end end end
local ws={} for k,v in workspace:GetAttributes() do ws[#ws+1]=k.."="..tostring(v) end
o[#o+1]="ws "..table.concat(ws,",")
o[#o+1]=game.StarterPlayer.StarterPlayerScripts:FindFirstChild("StatsClient",true).Source:sub(1,200)
o[#o+1]="G.orig.Stats "..tostring(G.orig.StatsClient)
return table.concat(o,"\n")

--=== 2026-12-22T17:43:16.073Z ===
local rep=_G.guiStage.rep local L=_G.guiStage.log table.clear(L)
local o={}
-- 1. Doctor check
local docs={} for _,x in game:GetDescendants() do if x.Name=="GymArcDoctorClient" and x:IsA("ModuleScript") then docs[#docs+1]=x o[#o+1]=x:GetFullName().." "..#x.Source end end
local doc for _,x in docs do if not x:GetFullName():find("Before") and not x:GetFullName():find("Backup") then doc=x end end
o[#o+1]="LIVE "..doc:GetFullName()
local s=doc.Source
s=rep(s,"function D.Run(opts)\n",[==[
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
					local half = part.Size / 2 + Vector3.one * 0.35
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

function D.Run(opts)
]==],"doc fn")
s=rep(s,"preplay = D.PrePlay,","preplay = D.PrePlay, firstview = D.FirstView,","doc group")
local f,e=loadstring(s) o[#o+1]="doc compile "..tostring(f~=nil).." "..tostring(e)
if f then doc.Source=s end
_G.docLive=doc
o[#o+1]=table.concat(L,"\n")
return table.concat(o,"\n")

--=== 2026-12-22T17:45:26.159Z ===
local rep=_G.guiStage.rep local L=_G.guiStage.log table.clear(L) local o={}
local doc=game.ReplicatedStorage.Tools.GymArcDoctorClient
local d=rep(doc.Source,"local half = part.Size / 2 + Vector3.one * 0.35\n","local half = part.Size / 2 + Vector3.one * 0.1\n","margin")
local mc=game.StarterPlayer.StarterPlayerScripts:FindFirstChild("MenuClient",true)
_G.menuBefore=mc.Source
local s=mc.Source
s=rep(s,"local playPressedMark -- (1 Nov: set below)\n",[==[
-- (23 Dec) the first view after PLAY: behind the character where they stand NOW (the tutorial has just moved a new player to
-- the bench, so the spawn's pose put the camera inside the Incline Bench's plates), stopped short of the first machine or
-- wall. Only with too little room behind them does it turn, to the nearest side that has room. Machine parts are tested by
-- shape: they don't collide and rays don't see them, so Roblox's own camera doesn't move out of them either.
local VIEW_FAR, VIEW_ENOUGH = 13, 8.5
local function clearView(character: Model, root: BasePart): (CFrame, number)
	local height = character:GetExtentsSize().Y
	local focus = root.Position + Vector3.new(0, height * 0.25, 0)
	local parts = {}
	for _, model in ipairs(game:GetService("CollectionService"):GetTagged("Machine")) do
		if model:IsA("Model") and model:IsDescendantOf(Workspace) and (model:GetPivot().Position - focus).Magnitude < VIEW_FAR + 12 then
			for _, part in ipairs(model:GetDescendants()) do
				if part:IsA("BasePart") and part.Transparency < 0.5 then table.insert(parts, { part.CFrame, part.Size / 2 + Vector3.one * 0.5 }) end
			end
		end
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character }
	local function room(out: Vector3): number
		local hit = Workspace:Raycast(focus, out * VIEW_FAR, params)
		local reach = if hit then math.max((hit.Position - focus).Magnitude - 1, 0) else VIEW_FAR
		for _, box in ipairs(parts) do
			for t = 2, reach, 0.4 do
				local at = box[1]:PointToObjectSpace(focus + out * t)
				if math.abs(at.X) < box[2].X and math.abs(at.Y) < box[2].Y and math.abs(at.Z) < box[2].Z then
					reach = t - 0.8
					break
				end
			end
		end
		return reach
	end
	local best, bestReach = nil, -1
	for step = 0, 23 do
		local turn = math.rad(15 * math.ceil(step / 2) * (if step % 2 == 0 then 1 else -1))
		local out = root.CFrame:VectorToWorldSpace(CFrame.Angles(0, turn, 0):VectorToWorldSpace(Vector3.new(0, 0.2, 1).Unit))
		local reach = room(out)
		if reach > bestReach + 0.5 then best, bestReach = out, reach end
		if reach >= VIEW_ENOUGH then break end
	end
	bestReach = math.max(bestReach, 4)
	return CFrame.lookAt(focus + (best :: Vector3) * bestReach, focus), bestReach
end

local playPressedMark -- (1 Nov: set below)
]==],"fn")
s=rep(s,"		if behindView then\n			camera.CameraType = Enum.CameraType.Scriptable\n			camera.CFrame = behindView\n		end\n		camera.CameraType = Enum.CameraType.Custom\n		if humanoid then camera.CameraSubject = humanoid end\n	end\n",[==[
		local function place()
			local view, reach = behindView, nil
			if rootPart and rootPart.Parent and character then
				local ok, found, far = pcall(clearView, character, rootPart)
				if ok then view, reach = found, far end
			end
			if view then
				camera.CameraType = Enum.CameraType.Scriptable
				camera.CFrame = view
			end
			camera.CameraType = Enum.CameraType.Custom
			if humanoid then camera.CameraSubject = humanoid end
			-- (Roblox's camera keeps its own zoom, not the pose's distance: held to it for a moment, then the player's again)
			if reach then
				local most = player.CameraMaxZoomDistance
				local held = math.max(reach, player.CameraMinZoomDistance)
				if held < most then
					player.CameraMaxZoomDistance = held
					task.delay(0.25, function() if player.CameraMaxZoomDistance == held then player.CameraMaxZoomDistance = most end end)
				end
			end
		end
		place()
		-- a slow connection: the tutorial's move to the bench can land after this, so look again when it does
		if rootPart then
			task.spawn(function()
				local at, until_ = rootPart.Position, os.clock() + 4
				while os.clock() < until_ and rootPart.Parent do
					task.wait(0.1)
					if (rootPart.Position - at).Magnitude > 12 then
						if camera.CameraType == Enum.CameraType.Custom then place() end
						break
					end
					at = rootPart.Position
				end
			end)
		end
	end
]==],"handBack")
local f,e=loadstring(s) local g,e2=loadstring(d) o[#o+1]=tostring(f~=nil).." "..tostring(e).." / "..tostring(g~=nil).." "..tostring(e2)
if f and g and #L==0 then mc.Source=s doc.Source=d o[#o+1]="applied" end
return table.concat(o,"\n")..table.concat(L,"\n")

--=== 2026-12-22T17:46:45.467Z ===
local G=_G.guiStage local rep,span=G.rep,G.span local L=G.log table.clear(L) local o={}
local P=game.StarterPlayer.StarterPlayerScripts
local h=P:FindFirstChild("HeightCameraClient",true) local mc=P:FindFirstChild("MenuClient",true)
_G.heightBefore=h.Source
local s=h.Source
s=rep(s,"local token = 0\nlocal function zoomTo(distance: number)\n","local token = 0\nlocal free = nil -- (23 Dec) the player's own limits while a hold runs: a second hold inside 0.3 s read the first hold's min = max as theirs, and the zoom stayed locked all session\nlocal function zoomTo(distance: number)\n","a")
s=rep(s,"	local was = { player.CameraMinZoomDistance, player.CameraMaxZoomDistance }\n	distance","	local was = free or { player.CameraMinZoomDistance, player.CameraMaxZoomDistance }\n	free = was\n	distance","b")
s=rep(s,"		if token ~= mine then return end\n","		if token ~= mine then return end\n		free = nil\n","c")
s=rep(s,"if player.Character then task.spawn(track, player.Character) end\n","-- (23 Dec) the first view after PLAY (MenuClient clearView) asks for its zoom here, so only this script holds the limits\nplayer:GetAttributeChangedSignal(\"ViewZoom\"):Connect(function()\n	local want = player:GetAttribute(\"ViewZoom\")\n	if type(want) == \"number\" then\n		zoomTo(want)\n		player:SetAttribute(\"ViewZoom\", nil)\n	end\nend)\n\nif player.Character then task.spawn(track, player.Character) end\n","d")
local m=mc.Source
m=span(m,"			if reach then\n				local most","		end\n		place()","			if reach then player:SetAttribute(\"ViewZoom\", reach) end\n")
m=rep(m,"-- (Roblox's camera keeps its own zoom, not the pose's distance: held to it for a moment, then the player's again)","-- (Roblox's camera keeps its own zoom, not the pose's distance: HeightCameraClient moves it there)","e")
local f,e=loadstring(s) local f2,e2=loadstring(m)
if f and f2 and #L==0 then h.Source=s mc.Source=m o[1]="applied" else o[1]=tostring(e)..tostring(e2)..table.concat(L,",") end
local a=m:find("local function handBack",1,true) o[2]=m:sub(a,a+1700)
return table.concat(o,"\n")

--=== 2026-12-22T17:51:34.374Z ===
local G=_G.guiStage local rep=G.rep table.clear(G.log) local mc=game.StarterPlayer.StarterPlayerScripts:FindFirstChild("MenuClient",true) local s=mc.Source
s=rep(s,"local VIEW_FAR, VIEW_ENOUGH = 13, 8.5\nlocal function clearView(character: Model, root: BasePart): (CFrame, number)\n	local height = character:GetExtentsSize().Y\n","-- Returns the zoom it needs, or nil when nothing is in the way (your own zoom stays).\nlocal VIEW_ENOUGH = 8.5\nlocal function clearView(character: Model, root: BasePart): (CFrame, number?)\n	local height = character:GetExtentsSize().Y\n	local VIEW_FAR = math.max(13, height * 1.9)\n","1")
s=rep(s,"		local hit = Workspace:Raycast(focus, out * VIEW_FAR, params)\n		local reach =","		local hit = Workspace:Raycast(focus, out * VIEW_FAR, params)\n		for _ = 1, 8 do -- (people walk out of the way: your trainers behind you are not a wall)\n			local who = hit and hit.Instance:FindFirstAncestorWhichIsA(\"Model\")\n			while who and not who:FindFirstChildOfClass(\"Humanoid\") do who = who:FindFirstAncestorWhichIsA(\"Model\") end\n			if not who then break end\n			params:AddToFilter(who)\n			hit = Workspace:Raycast(focus, out * VIEW_FAR, params)\n		end\n		local reach =","2")
s=rep(s,"	return CFrame.lookAt(focus + (best :: Vector3) * bestReach, focus), bestReach\n","	return CFrame.lookAt(focus + (best :: Vector3) * bestReach, focus), if bestReach < VIEW_FAR - 0.5 then bestReach else nil\n","3")
s=rep(s,"math.min","math.min","x")
local f,e=loadstring(s) if f then mc.Source=s end return tostring(f~=nil)..tostring(e).." "..table.concat(G.log,";")
