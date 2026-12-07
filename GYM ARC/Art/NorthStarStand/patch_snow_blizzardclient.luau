-- (7 Dec, north-star for the founder; owner: "there should be snow outside snowing") BlizzardClient's camera emitter
-- also gives calm OUTDOOR snow all event long. Run in Edit with execute_luau. Idempotent (skips if already patched).
local s = game.StarterPlayer.StarterPlayerScripts.BlizzardClient
local src = s.Source
if src:find("AMBIENT SNOW", 1, true) then return "already patched" end
local old = [[	local camera = Workspace.CurrentCamera
	local snowOn = on and camera ~= nil and camera.CFrame.Position.Y > -6
	if snowOn then
		if snowPart.Parent ~= camera then snowPart.Parent = camera end
		snowPart.CFrame = CFrame.new(camera.CFrame.Position + Vector3.new(-8, 9, -2))
		emitter.Rate = if Theme.ReducedMotion() then 20 else 60 -- (9 studs up, under gym roofs: from 22 up the flakes hid behind the ceiling)
		emitter.Speed = if Theme.ReducedMotion() then NumberRange.new(5, 8) else NumberRange.new(6, 12)
	end
	emitter.Enabled = snowOn]]
local new = [[	local camera = Workspace.CurrentCamera
	local snowOn = on and camera ~= nil and camera.CFrame.Position.Y > -6
	if snowOn then
		if mode ~= "storm" then mode = "storm" stormLook() end
		if snowPart.Parent ~= camera then snowPart.Parent = camera end
		snowPart.Size = Vector3.new(44, 1, 44)
		snowPart.CFrame = CFrame.new(camera.CFrame.Position + Vector3.new(-8, 9, -2))
		emitter.Rate = if Theme.ReducedMotion() then 20 else 60 -- (9 studs up, under gym roofs: from 22 up the flakes hid behind the ceiling)
		emitter.Speed = if Theme.ReducedMotion() then NumberRange.new(5, 8) else NumberRange.new(6, 12)
		emitter.Enabled = true
	else
		-- AMBIENT SNOW (7 Dec, owner: "there should be snow outside snowing"): calm flakes round the camera all event
		-- long, only OUTDOORS (a ray up hits no roof), faded in/out over ~1 s. Low graphics / Reduced Motion: fewer.
		local t0 = os.clock()
		local dt = math.min(t0 - (lastBeat or t0), 0.1)
		lastBeat = t0
		if camera and t0 >= roofCheckAt then
			roofCheckAt = t0 + 0.25
			roofed = underRoof(camera.CFrame.Position)
		end
		local want = if camera and not roofed and camera.CFrame.Position.Y > -6 then 1 else 0
		ambient += math.clamp(want - ambient, -dt, dt) -- 1 s fade
		if ambient > 0.01 and camera then
			if mode ~= "calm" then mode = "calm" calmLook() end
			if snowPart.Parent ~= camera then snowPart.Parent = camera end
			snowPart.Size = Vector3.new(60, 1, 60)
			snowPart.CFrame = CFrame.new(camera.CFrame.Position + Vector3.new(-3, 16, -3))
			local base = if Theme.ReducedMotion() then 12 elseif lowGraphics() then 16 else 34
			emitter.Rate = base * ambient
			emitter.Enabled = true
		else
			emitter.Enabled = false
		end
	end]]
local a, b = src:find(old, 1, true)
assert(a, "heartbeat block not found")
src = src:sub(1, a - 1) .. new .. src:sub(b + 1)
-- helpers, right after the emitter is made
local anchor = "local wasOn = false\n"
local helpers = [[-- (7 Dec) AMBIENT SNOW helpers: the storm look above; the calm look = slow soft flakes in two sizes with a little sway
local mode, ambient, roofed, roofCheckAt, lastBeat = nil, 0, false, 0, nil
local function stormLook()
	emitter.Lifetime = NumberRange.new(2.4, 3.6)
	emitter.SpreadAngle = Vector2.new(25, 25)
	emitter.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0.25) })
	emitter.Acceleration, emitter.Drag = Vector3.new(22, -4, 6), 0.4
end
local function calmLook()
	emitter.Lifetime = NumberRange.new(6, 8)
	emitter.Speed = NumberRange.new(2.5, 4)
	emitter.SpreadAngle = Vector2.new(12, 12)
	emitter.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.26, 0.11), NumberSequenceKeypoint.new(1, 0.22, 0.09) }) -- (envelope: small and big flakes)
	emitter.Acceleration, emitter.Drag = Vector3.new(1.6, -0.6, 0.9), 0.15 -- (a little wind; RotSpeed spins the soft dots)
end
local roofParams = RaycastParams.new()
roofParams.FilterType = Enum.RaycastFilterType.Exclude
roofParams.IgnoreWater = true
local function underRoof(pos: Vector3): boolean
	local skip = { snowPart }
	if player.Character then table.insert(skip, player.Character) end
	for _ = 1, 4 do -- (invisible helper parts and see-through glass do not count as a roof)
		roofParams.FilterDescendantsInstances = skip
		local hit = Workspace:Raycast(pos, Vector3.new(0, 120, 0), roofParams)
		if not hit then return false end
		if hit.Instance.Transparency < 0.9 then return true end
		table.insert(skip, hit.Instance)
	end
	return true
end
local qualityOk, gameSettings = pcall(function() return UserSettings():GetService("UserGameSettings") end)
local function lowGraphics(): boolean
	if not qualityOk then return false end
	local q = gameSettings.SavedQualityLevel.Value
	return q >= 1 and q <= 3
end

]]
local c = src:find(anchor, 1, true)
assert(c, "anchor not found")
src = src:sub(1, c - 1) .. helpers .. src:sub(c)
s.Source = src
return "patched, len " .. #src
