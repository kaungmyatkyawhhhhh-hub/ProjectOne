-- 5. HOME and Genetics views, three small faults a separate checker found in v4752 (23 Dec). Run in Edit, once, on v4752.
-- By the big Christmas tree the camera could sit against your body; narrow wall panels could be hidden; the walls search had no early stop.
-- The same three changes are already in ClearShot inside 4_prompts_phone_home.luau.
local module = game:GetService("ReplicatedStorage").Shared.UI.ClearShot
local source = module.Source
local function swap(old, new)
	local i, j = source:find(old, 1, true)
	assert(i and not source:find(old, j + 1, true), "not found exactly once: " .. old:sub(1, 50))
	source = source:sub(1, i - 1) .. new .. source:sub(j + 1)
end
swap([==[
-- a wall, a floor, a ceiling: never hidden, so a good view has none in it
local function isWall(part: BasePart): boolean
	local x, y, z = part.Size.X, part.Size.Y, part.Size.Z
	local most = math.max(x, y, z)
	return (most > ClearShot.MaxHide or x + y + z - most - math.min(x, y, z) > 8) and wholeOf(part) == nil
end
]==], [==[
-- a wall, a floor, a ceiling: never hidden, so a good view has none in it. A slab is thin: a thick block (a tree) may go.
-- Anything in a folder named Walls counts, however narrow its panels
local function isWall(part: BasePart): boolean
	local x, y, z = part.Size.X, part.Size.Y, part.Size.Z
	local most, least = math.max(x, y, z), math.min(x, y, z)
	if wholeOf(part) then return false end
	if most > ClearShot.MaxHide or (least < 4 and x + y + z - most - least > 8) then return true end
	local up = part.Parent
	while up and up ~= workspace do
		if up.Name == "Walls" or up.Name == "ExteriorWalls" then return true end
		up = up.Parent
	end
	return false
end
]==])
swap([==[
		local score = ClearShot.Score(walls, shot)
]==], [==[
		local score = ClearShot.Score(walls, shot, least + 1) -- (a view worse than the best stops early)
]==])
swap([==[
		if left[e.part] then at = math.min(at, crosses(e, target, eye) or 1) end
]==], [==[
		local t = left[e.part] and crosses(e, target, eye)
		if t and t > 0 then at = math.min(at, t) end -- (0 = the target is inside that box: it can't be seen past)
]==])
assert(loadstring(source))
module.Source = source
return "ClearShot updated"
