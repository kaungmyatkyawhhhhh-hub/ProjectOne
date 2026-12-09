-- patch_markers.luau (10 Dec 2026, worker lift-fx; founder job from the owner's Incline Bench screenshots)
-- Owner: "on some machines or exercises, it doesnt show up. and also there should be double white outline, the inner outline
-- must be less transparent and the outer outline must be more transparent. and they have to glow too."
-- Run in EDIT mode. Patches StarterPlayer.StarterPlayerScripts.MachineSignsClient with plain find/replace (each old text
-- must occur exactly once; idempotent: skips if the marker "SignEdgeOuter" is already there).
local target = game.StarterPlayer.StarterPlayerScripts:FindFirstChild("MachineSignsClient")
assert(target, "MachineSignsClient missing")
local s = target.Source
if string.find(s, "SignEdgeOuter", 1, true) then return "already patched" end
local function rep(old, new)
	local a, b = string.find(s, old, 1, true)
	assert(a, "not found: " .. string.sub(old, 1, 70))
	assert(not string.find(s, old, b + 1, true), "found twice: " .. string.sub(old, 1, 70))
	s = string.sub(s, 1, a - 1) .. new .. string.sub(s, b + 1)
end

-- 1) the look numbers
rep([==[	FloorPad = 0.5,       -- studs around the machine's footprint
}]==], [==[	FloorPad = 0.5,       -- studs around the machine's footprint
	-- (10 Dec, owner: "double white outline, the inner outline must be less transparent and the outer outline must be more
	-- transparent. and they have to glow too") both markers: an inner line, an outer line a little outside it, a soft glow
	InnerT = 0.15, OuterT = 0.6,          -- the lines' transparency at full strength
	OuterGap = 0.16, OuterWidth = 0.045,  -- diamond: studs from the inner line to the outer one, its width
	GlowPad = 0.5,                        -- diamond: studs the soft glow reaches past the inner line
	FloorOuterGap = 0.24, FloorOuterWidth = 0.06, FloorGlowWidth = 0.8, -- floor: same, the glow band's width
}]==])

-- 2) the kit's glow texture (Config/UI.ReadyGlow, 9-slice) for the diamond's halo
rep([==[local BodyFigure = require(Shared.UI.BodyFigure)
]==], [==[local BodyFigure = require(Shared.UI.BodyFigure)
local UIConfig = require(Config.UI)
]==])

-- 3) diamond: inner edges no longer overlap at the corners (coplanar = flicker); outer edges + the glow plate behind
rep([==[	edges[i] = signPart("SignEdge", if horizontal then Vector3.new(SIGN.Side + SIGN.EdgeWidth, SIGN.EdgeWidth, 0.12) else Vector3.new(SIGN.EdgeWidth, SIGN.Side + SIGN.EdgeWidth, 0.12),
		SIGN.Edge, Enum.Material.Neon, 1)
end]==], [==[	-- (10 Dec) the side edges stop at the top / bottom ones (they overlapped in the same plane at the corners: flicker)
	edges[i] = signPart("SignEdge", if horizontal then Vector3.new(SIGN.Side + SIGN.EdgeWidth, SIGN.EdgeWidth, 0.12) else Vector3.new(SIGN.EdgeWidth, SIGN.Side - SIGN.EdgeWidth, 0.12),
		SIGN.Edge, Enum.Material.Neon, 1)
end
-- (10 Dec, owner) the outer line: a thinner, more see-through square SIGN.OuterGap outside the inner one
local outerEdges = {}
local OUTER_SIDE = SIGN.Side + SIGN.OuterGap * 2
for i = 1, 4 do
	local horizontal = i <= 2
	outerEdges[i] = signPart("SignEdgeOuter", if horizontal then Vector3.new(OUTER_SIDE + SIGN.OuterWidth, SIGN.OuterWidth, 0.1) else Vector3.new(SIGN.OuterWidth, OUTER_SIDE - SIGN.OuterWidth, 0.1),
		SIGN.Edge, Enum.Material.Neon, 1)
end
-- the soft white glow: the kit's ReadyGlow (a blurred rounded square, 9-slice) on a plate just behind the glass
local glowPlate = signPart("SignGlow", Vector3.new(SIGN.Side + SIGN.GlowPad * 2, SIGN.Side + SIGN.GlowPad * 2, 0.02), SIGN.Edge, Enum.Material.SmoothPlastic, 1)
local glowGui = New("SurfaceGui", { Name = "MachineSignGlow", Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
	PixelsPerStud = 100, LightInfluence = 0, Brightness = 1.6, Enabled = false, Parent = glowPlate })
local glowImage = New("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = UIConfig.ReadyGlow, ScaleType = Enum.ScaleType.Slice,
	SliceCenter = Rect.new(110, 110, 146, 146), SliceScale = SIGN.GlowPad * 100 / 84, ImageColor3 = SIGN.Edge, ImageTransparency = 1, Parent = glowGui })]==])

-- 4) floor: outer strips + glow bands
rep([==[for i = 1, 4 do floorStrips[i] = signPart("SignFloor", Vector3.new(1, SIGN.Floor, 0.08), SIGN.Edge, Enum.Material.Neon, 1) end]==],
[==[for i = 1, 4 do floorStrips[i] = signPart("SignFloor", Vector3.new(1, SIGN.Floor, 0.08), SIGN.Edge, Enum.Material.Neon, 1) end
-- (10 Dec, owner) the floor's outer line and a soft glow band between the two lines (a white strip fading out to both
-- sides, on a plate just above the floor and below the lines: nothing coplanar)
local floorOuter, floorGlow = {}, {}
for i = 1, 4 do
	floorOuter[i] = signPart("SignFloorOuter", Vector3.new(1, SIGN.Floor, SIGN.FloorOuterWidth), SIGN.Edge, Enum.Material.Neon, 1)
	local plate = signPart("SignFloorGlow", Vector3.new(1, 0.02, SIGN.FloorGlowWidth), SIGN.Edge, Enum.Material.SmoothPlastic, 1)
	local gui = New("SurfaceGui", { Face = Enum.NormalId.Top, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 40,
		LightInfluence = 0, Brightness = 1.6, Enabled = false, Parent = plate })
	local band = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = SIGN.Edge, BackgroundTransparency = 1, BorderSizePixel = 0, Parent = gui }, {
		New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1) }) }),
	})
	floorGlow[i] = { plate = plate, gui = gui, band = band }
end]==])

-- 5) diamond strengths
rep([==[	for _, edge in ipairs(edges) do edge.Transparency = t end
	glow.Brightness = 0.6 * a]==], [==[	for _, edge in ipairs(edges) do edge.Transparency = 1 - a * (1 - SIGN.InnerT) end
	for _, edge in ipairs(outerEdges) do edge.Transparency = 1 - a * (1 - SIGN.OuterT) end
	glowImage.ImageTransparency = 1 - a * 0.45
	glowGui.Enabled = a > 0
	glow.Brightness = 0.6 * a]==])

-- 6) floor ray: lay the outline on the top VISIBLE surface (a non-collidable mat buried it), measured where the lines are
rep([==[	params.RespectCanCollide = true -- (the floor, not a mat or a decal part lying on it)
	local bottom = boxCf.Position.Y - boxSize.Y / 2
	local hit = Workspace:Raycast(Vector3.new(boxCf.Position.X, bottom + 1.5, boxCf.Position.Z), Vector3.new(0, -6, 0), params)
	local floorY = if hit then hit.Position.Y else bottom]==],
[==[	-- (10 Dec, owner: the outline "doesnt show up" on some machines) it was laid on the collidable floor only, so a
	-- non-collidable mat / trim (e.g. RackMatTrim at the dumbbell spots) covered it. Now: the top visible surface (not
	-- see-through, at most 0.6 above the machine's bottom: never a neighbour's bench), at the centre and the 4 outline corners
	params.RespectCanCollide = false
	local ignore = params.FilterDescendantsInstances
	local bottom = boxCf.Position.Y - boxSize.Y / 2
	local function surfaceAt(x: number, z: number): number?
		for _ = 1, 6 do
			local hit = Workspace:Raycast(Vector3.new(x, bottom + 1.5, z), Vector3.new(0, -6, 0), params)
			if not hit then return nil end
			if hit.Instance.Transparency < 0.9 and hit.Position.Y <= bottom + 0.6 then return hit.Position.Y end
			table.insert(ignore, hit.Instance)
			params.FilterDescendantsInstances = ignore
		end
		return nil
	end
	local floorY = nil
	local hx, hz = boxSize.X / 2 + SIGN.FloorPad, boxSize.Z / 2 + SIGN.FloorPad
	for _, o in ipairs({ Vector3.zero, Vector3.new(-hx, 0, -hz), Vector3.new(hx, 0, -hz), Vector3.new(-hx, 0, hz), Vector3.new(hx, 0, hz) }) do
		local p = boxCf * o
		local y = surfaceAt(p.X, p.Z)
		if y and (not floorY or y > floorY) then floorY = y end
	end
	floorY = floorY or bottom]==])

-- 7) floor placement: inner sides no longer overlap the ends; outer strips + glow bands
rep([==[	floorStrips[3].Size, floorStrips[3].CFrame = Vector3.new(0.08, SIGN.Floor, d), flat * CFrame.new(-w / 2, 0, 0)
	floorStrips[4].Size, floorStrips[4].CFrame = Vector3.new(0.08, SIGN.Floor, d), flat * CFrame.new(w / 2, 0, 0)
	shown.footprint = fp]==], [==[	floorStrips[3].Size, floorStrips[3].CFrame = Vector3.new(0.08, SIGN.Floor, d - 0.08), flat * CFrame.new(-w / 2, 0, 0)
	floorStrips[4].Size, floorStrips[4].CFrame = Vector3.new(0.08, SIGN.Floor, d - 0.08), flat * CFrame.new(w / 2, 0, 0)
	-- (10 Dec, owner) the outer line SIGN.FloorOuterGap outside, the glow band centred between the two (side pieces stop
	-- at the end pieces: nothing overlaps in one plane)
	local g, ow, gw = SIGN.FloorOuterGap, SIGN.FloorOuterWidth, SIGN.FloorGlowWidth
	local turn = CFrame.Angles(0, math.pi / 2, 0)
	local W2, D2 = w + g * 2, d + g * 2
	floorOuter[1].Size, floorOuter[1].CFrame = Vector3.new(W2 + ow, SIGN.Floor, ow), flat * CFrame.new(0, 0, -D2 / 2)
	floorOuter[2].Size, floorOuter[2].CFrame = Vector3.new(W2 + ow, SIGN.Floor, ow), flat * CFrame.new(0, 0, D2 / 2)
	floorOuter[3].Size, floorOuter[3].CFrame = Vector3.new(D2 - ow, SIGN.Floor, ow), flat * CFrame.new(-W2 / 2, 0, 0) * turn
	floorOuter[4].Size, floorOuter[4].CFrame = Vector3.new(D2 - ow, SIGN.Floor, ow), flat * CFrame.new(W2 / 2, 0, 0) * turn
	local Wm, Dm = w + g, d + g -- (the band's middle: halfway between the lines)
	local gy = 0.03 - SIGN.Floor * 1.5 -- (plate centre 0.03 above the floor; the lines start at 0.05)
	floorGlow[1].plate.Size, floorGlow[1].plate.CFrame = Vector3.new(Wm + gw, 0.02, gw), flat * CFrame.new(0, gy, -Dm / 2)
	floorGlow[2].plate.Size, floorGlow[2].plate.CFrame = Vector3.new(Wm + gw, 0.02, gw), flat * CFrame.new(0, gy, Dm / 2)
	floorGlow[3].plate.Size, floorGlow[3].plate.CFrame = Vector3.new(math.max(0.1, Dm - gw), 0.02, gw), flat * CFrame.new(-Wm / 2, gy, 0) * turn
	floorGlow[4].plate.Size, floorGlow[4].plate.CFrame = Vector3.new(math.max(0.1, Dm - gw), 0.02, gw), flat * CFrame.new(Wm / 2, gy, 0) * turn
	shown.footprint = fp]==])

-- 8) floor strengths (inner 0.15 / outer 0.6 at full; a touch dimmer while you stand outside it), written only on change
rep([==[local function setFloorAlpha(a: number, bright: boolean)
	local visible = if bright then a else a * 0.55
	for _, strip in ipairs(floorStrips) do strip.Transparency = 1 - visible end
end]==], [==[local lastFloorVisible = -1
local function setFloorAlpha(a: number, bright: boolean)
	local visible = if bright then a else a * 0.85
	if math.abs(visible - lastFloorVisible) < 0.002 then return end
	lastFloorVisible = visible
	for _, strip in ipairs(floorStrips) do strip.Transparency = 1 - visible * (1 - SIGN.InnerT) end
	for _, strip in ipairs(floorOuter) do strip.Transparency = 1 - visible * (1 - SIGN.OuterT) end
	for _, band in ipairs(floorGlow) do
		band.gui.Enabled = visible > 0
		band.band.BackgroundTransparency = 1 - visible * 0.5
	end
end]==])

-- 9) dumbbell spots get the full diamond (their config's main muscle), still DUMBBELLS / TRAIN / no "!"
rep([==[	if machine and machine.dumbbell then machine = DUMBBELL_SPOT end]==],
[==[	-- (10 Dec, owner: "on some machines or exercises, it doesnt show up") a dumbbell spot was the simple label with no
	-- diamond; it now gets the full diamond like every station (its config's main muscle), still named DUMBBELLS, TRAIN,
	-- no "!" (the action field). DUMBBELL_SPOT stays for reference. Arm wrestling tables keep the simple label (owner 14 Oct).
	if machine and machine.dumbbell then machine = setmetatable({ id = machine.id, name = DUMBBELL_SPOT.name, action = DUMBBELL_SPOT.action }, { __index = machine }) end]==])

-- 10) diamond positions: outer edges + glow plate move with the glass
rep([==[		edges[4].CFrame = glass.CFrame * CFrame.new(half, 0, 0)]==], [==[		edges[4].CFrame = glass.CFrame * CFrame.new(half, 0, 0)
		local outerHalf = half + SIGN.OuterGap
		outerEdges[1].CFrame = glass.CFrame * CFrame.new(0, outerHalf, 0)
		outerEdges[2].CFrame = glass.CFrame * CFrame.new(0, -outerHalf, 0)
		outerEdges[3].CFrame = glass.CFrame * CFrame.new(-outerHalf, 0, 0)
		outerEdges[4].CFrame = glass.CFrame * CFrame.new(outerHalf, 0, 0)
		glowPlate.CFrame = glass.CFrame * CFrame.new(0, 0, 0.09) -- (just behind the glass, away from the camera)]==])

-- 11) the HUD-band rule hid the WHOLE sign when only the name reached the top band / side columns (tall machines):
-- now only the name steps aside; the diamond goes only when its own centre is there
rep([==[	local want = 0
	if anchor and nearest == shown.model then]==], [==[	local want, nameOff = 0, false
	if anchor and nearest == shown.model then]==])
rep([==[				if onScreen and (namePoint.Y < size.Y * 0.16 or namePoint.X < size.X * 0.2 or namePoint.X > size.X * 0.8) then want = 0 end]==],
[==[				-- (10 Dec, owner: the diamond "doesnt show up" on some machines: over tall ones the name reached the top band
				-- and this hid the whole sign) only the name steps aside; the diamond goes only when its centre is there
				if onScreen and (namePoint.Y < size.Y * 0.16 or namePoint.X < size.X * 0.2 or namePoint.X > size.X * 0.8) then nameOff = true end
				local centrePoint, centreOn = cam:WorldToViewportPoint(centre)
				if centreOn and (centrePoint.Y < size.Y * 0.16 or centrePoint.X < size.X * 0.2 or centrePoint.X > size.X * 0.8) then want = 0 end]==])
rep([==[	if shown.alpha ~= before then setAlpha(shown.alpha) end]==], [==[	if shown.alpha ~= before then setAlpha(shown.alpha) end
	nameGui.Enabled = shown.alpha > 0 and not shownSimple and not nameOff]==])

-- compile check BEFORE writing: a temp ModuleScript that parses the whole patched source and returns at once
local probe = Instance.new("ModuleScript")
probe.Source = "do return {} end" .. string.char(10) .. s
local okReq, err = pcall(require, probe)
probe:Destroy()
assert(okReq, "compile failed: " .. tostring(err))
target.Source = s
return "patched " .. #s .. " | compile ok"
