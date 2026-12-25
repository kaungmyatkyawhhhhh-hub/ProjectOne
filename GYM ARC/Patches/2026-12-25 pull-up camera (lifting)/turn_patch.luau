-- Pull-up bar: turn the camera once when you get on looking along the bar (26 Dec 2026). Touches ReplicatedStorage.Shared.LiftView only.
-- Run in Edit. MODE = "dry" (writes nothing), "apply" or "undo".
local MODE = MODE or "dry"
local RS = game:GetService("ReplicatedStorage")
local OLD = [[
	local rootCF = root.CFrame
	local lying = LiftView.Lying[pose]
]]
local NEW = [[
	if pose == "PullUp" then return LiftView.OffBar(model, character, camera) end -- (26 Dec)
	local rootCF = root.CFrame
	local lying = LiftView.Lying[pose]
]]
local OLD2 = [[
-- true = handled. `again` is called once]]
local NEW2 = [[
-- (26 Dec) pull-up bars: looking along the bar, its own post pulls Roblox's camera in until the bar fills the screen. Within
-- 25 degrees of the bar: one turn to 45 degrees off it, same tilt and zoom, the near side first, the other side or end
-- when a wall is there (walls all round: the near side, still better than the bar in the lens)
function LiftView.OffBar(model, character, camera)
	local bar = model:FindFirstChild("Bar")
	if not (bar and bar:IsA("BasePart")) then return end
	local toCam, size = camera.CFrame.Position - camera.Focus.Position, bar.Size
	local side = flat(toCam)
	local long = math.max(size.X, size.Y, size.Z)
	local axis = flat(if size.X == long then bar.CFrame.RightVector elseif size.Z == long then bar.CFrame.LookVector else bar.CFrame.UpVector)
	if side.Magnitude < 0.05 or axis.Magnitude < 0.5 then return end
	axis = if side:Dot(axis) < 0 then -axis.Unit else axis.Unit
	if side.Unit:Dot(axis) < math.cos(math.rad(25)) then return end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character, model }
	params.RespectCanCollide = true
	local near, best = if axis:Cross(side).Y >= 0 then 1 else -1, nil
	for _, turn in ipairs({ 45 * near, -45 * near, 135 * near, -135 * near }) do
		local dir = CFrame.Angles(0, math.rad(turn), 0):VectorToWorldSpace(axis) * side.Magnitude + Vector3.new(0, toCam.Y, 0)
		best = best or dir
		if not workspace:Raycast(bar.Position - Vector3.yAxis, dir.Unit * math.max(dir.Magnitude, 8), params) then best = dir break end
	end
	camera.CFrame = CFrame.lookAt(camera.Focus.Position + best, camera.Focus.Position)
end

-- true = handled. `again` is called once]]

local view = RS.Shared:FindFirstChild("LiftView")
assert(view, "LiftView not found")
local new, before = view.Source, #view.Source
for _, pair in { { OLD, NEW }, { OLD2, NEW2 } } do
	local from, to = pair[1], pair[2]
	if MODE == "undo" then from, to = to, from end
	local a, b = string.find(new, from, 1, true)
	assert(a, "LiftView: text not found: " .. string.sub(from, 1, 60))
	assert(not string.find(new, from, b + 1, true), "LiftView: text found twice")
	assert(MODE == "undo" or not string.find(new, "LiftView.OffBar(", 1, true) or pair[1] == OLD2, "LiftView: already patched")
	new = string.sub(new, 1, a - 1) .. to .. string.sub(new, b + 1)
end
assert(loadstring(new), "LiftView does not compile")
-- every machine that uses the pull-up, and which way its bar runs
local out = {}
local byId = require(RS.Shared.Config.Machines).ById
for _, m in game:GetService("CollectionService"):GetTagged("Machine") do
	local def = byId[m:GetAttribute("MachineId")]
	if def and def.pose == "PullUp" then
		local bar = m:FindFirstChild("Bar")
		table.insert(out, m:GetFullName() .. (if bar and bar:IsA("BasePart") then string.format(" bar %.1f %.1f %.1f, axis %s", bar.Size.X, bar.Size.Y, bar.Size.Z, tostring(if bar.Size.X >= math.max(bar.Size.Y, bar.Size.Z) then bar.CFrame.RightVector elseif bar.Size.Z >= bar.Size.Y then bar.CFrame.LookVector else bar.CFrame.UpVector)) else " NO Bar PART: stays as it is"))
	end
end
if MODE ~= "dry" then game:GetService("ScriptEditorService"):UpdateSourceAsync(view, function() return new end) end
return MODE .. ": LiftView " .. before .. " -> " .. #new .. "\n" .. table.concat(out, "\n")
