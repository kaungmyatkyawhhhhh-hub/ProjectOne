-- the one script change: other people, and everybody on a weak phone, wear the light shapes. BACK = true takes it out again. TRY = only checks.
local TRY, BACK = true, false
local s = game.StarterPlayer.StarterPlayerScripts.StageBodyClient
local EDITS = {
	{ "function NEW_SET.first(): boolean return", [[-- (October body) rig.Light = the same shapes with a third of the triangles: other people, and everybody on a weak phone
NEW_SET.low = require(Shared.LowEnd).IsLowEnd
function NEW_SET.shape(rig, name: string, character): any
	local light = rig:FindFirstChild("Light")
	local small = light and (character ~= Players.LocalPlayer.Character or NEW_SET.low()) and light:FindFirstChild(name)
	return small or rig:FindFirstChild(name)
end
function NEW_SET.first(): boolean return]] },
	{ "local src = own.rig:FindFirstChild(name)\n\t\tlocal bare = ", "local src = NEW_SET.shape(own.rig, name, character)\n\t\tlocal bare = " },
	{ "local src = own.rig:FindFirstChild(name)\n\t\t-- (17 Dec, owner", "local src = NEW_SET.shape(own.rig, name, character)\n\t\t-- (17 Dec, owner" },
}
local src = s.Source
for i, e in ipairs(EDITS) do
	local old, new = e[if BACK then 2 else 1], e[if BACK then 1 else 2]
	local a, b = string.find(src, old, 1, true)
	assert(a, "edit " .. i .. ": text not found")
	assert(not string.find(src, old, b + 1, true), "edit " .. i .. ": text found twice")
	src = string.sub(src, 1, a - 1) .. new .. string.sub(src, b + 1)
end
assert(loadstring(src), "does not compile")
if not TRY then s.Source = src end
return "StageBodyClient " .. #s.Source .. " -> " .. #src .. (if TRY then " (checked only)" else " (written)")
