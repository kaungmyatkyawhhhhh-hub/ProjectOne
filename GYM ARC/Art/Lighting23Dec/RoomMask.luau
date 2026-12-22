-- RoomMask (23 Dec 2026): what each part of a fixed-camera shot shows, so room_light.py measures the ROOM only (no characters, no props).
-- READ ONLY. Run through execute_luau; returns one line per spot: name|cols|rows|string of F floor, W wall, C ceiling, P prop, H character, . sky/glass
local SPOTS = {
	{ "hall",    Vector3.new(6, 9, -8),     Vector3.new(-14, 2, -50) },
	{ "bench",   Vector3.new(-50, 12, -10), Vector3.new(-20, 3, -60) },
	{ "pro",     Vector3.new(56, 10, -12),  Vector3.new(105, 3, -70) },
	{ "members", Vector3.new(-50, 9, -72),  Vector3.new(-92, 3, -116) },
	{ "vip",     Vector3.new(-108, 9, -72), Vector3.new(-150, 3, -116) },
	{ "town",    Vector3.new(0, 9, 62),     Vector3.new(0, 7, 10) },
}
local ASPECT, FOV = ASPECT_OVERRIDE or 1220 / 745, workspace.CurrentCamera.FieldOfView
local COLS, ROWS = 48, 28
local out = { "fov " .. FOV .. " viewport " .. tostring(workspace.CurrentCamera.ViewportSize) }
for _, s in ipairs(SPOTS) do
	local cf, t, row = CFrame.lookAt(s[2], s[3]), math.tan(math.rad(FOV / 2)), {}
	for r = 1, ROWS do
		for c = 1, COLS do
			local dir = cf:VectorToWorldSpace(Vector3.new(((c - .5) / COLS * 2 - 1) * t * ASPECT, (1 - (r - .5) / ROWS * 2) * t, -1)).Unit
			local params, ch, skip = RaycastParams.new(), ".", {}
			for _ = 1, 12 do
				params.FilterDescendantsInstances = skip
				local h = workspace:Raycast(s[2], dir * 260, params)
				if not h then break end
				local p, m = h.Instance, h.Instance:FindFirstAncestorOfClass("Model")
				if p.Transparency > 0.3 then table.insert(skip, p) continue end
				if m and m:FindFirstChildOfClass("Humanoid") or (m and m.Parent and m.Parent:FindFirstChildOfClass("Humanoid")) then ch = "H" break end
				local a = { p.Size.X, p.Size.Y, p.Size.Z } table.sort(a)
				local big = a[2] * a[3] > 60 or p:IsA("Terrain")
				ch = if not big or p.Material == Enum.Material.Neon then "P" elseif h.Normal.Y > .7 then "F" elseif h.Normal.Y < -.7 then "C" else "W"
				break
			end
			row[#row + 1] = ch
		end
	end
	out[#out + 1] = s[1] .. "|" .. COLS .. "|" .. ROWS .. "|" .. table.concat(row)
	task.wait()
end
return table.concat(out, "\n")
