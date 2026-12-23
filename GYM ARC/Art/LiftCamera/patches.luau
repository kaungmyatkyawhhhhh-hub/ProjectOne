-- (23 Dec, worker lifting) hooks for Shared.LiftView in MachineClient, StageBodyClient and HeightCameraClient. Run with execute_luau in Edit.
-- WRITE = false: swaps in memory + compile check only. WRITE = true: saves (Founder lock needed; LiftView.luau must be in
-- ReplicatedStorage.Shared first). Every old text must be found exactly once, else nothing is written.
local WRITE = false
local SP = game.StarterPlayer.StarterPlayerScripts
local FILES = {}
FILES.MachineClient = {
{ [[	local flatBench = poseFor(model) == "BenchPress"
	if not flatBench and game:GetService("ReplicatedStorage"):GetAttribute("LiftCamera") ~= true then return end]],
[[	-- (23 Dec) the start view never comes from the feet end or from behind: Shared.LiftView (attribute LiftView = false: the old view)
	if game:GetService("ReplicatedStorage"):GetAttribute("LiftView") ~= false then
		require(Shared.LiftView).Enter(model, poseFor(model), player.Character, if retried then nil else function()
			if current and current.model == model then frameCamera(model, true) end
		end)
		return
	end
	local flatBench = poseFor(model) == "BenchPress"
	if not flatBench and game:GetService("ReplicatedStorage"):GetAttribute("LiftCamera") ~= true then return end]] },
{ [[	current = nil
	require(Shared.UI.PowerRing).Cancel() -- (4 Dec)]],
[[	current = nil
	require(Shared.LiftView).Leave() -- (23 Dec)
	require(Shared.UI.PowerRing).Cancel() -- (4 Dec)]] },
}
FILES.StageBodyClient = {
{ [[		local aim = Vector3.new(0, (bodyScale - 1) * (neck - groundY), 0)]],
[[		-- (23 Dec) + the lift view's shift toward the head (Shared.LiftView), else this loop takes it away twice a second
		local aim = Vector3.new(0, (bodyScale - 1) * (neck - groundY), 0) + (humanoid:GetAttribute("LiftViewShift") or Vector3.zero)]] },
}
FILES.HeightCameraClient = {
{ [[	local was = free or { player.CameraMinZoomDistance, player.CameraMaxZoomDistance }]],
[[	-- (23 Dec) the place's own limits: another script (Shared.LiftView) may be holding the player's for a moment
	local base = game:GetService("StarterPlayer")
	local was = free or { base.CameraMinZoomDistance, base.CameraMaxZoomDistance }]] },
}
local new, out = {}, {}
for name, edits in pairs(FILES) do
	local src = SP[name].Source
	for i, e in ipairs(edits) do
		local a, b = string.find(src, e[1], 1, true)
		assert(a, name .. " edit " .. i .. ": text not found")
		assert(not string.find(src, e[1], b + 1, true), name .. " edit " .. i .. ": text found twice")
		src = string.sub(src, 1, a - 1) .. e[2] .. string.sub(src, b + 1)
	end
	assert(loadstring(src), name)
	new[name] = src
end
if WRITE then -- only after all three compiled
	assert(game.ReplicatedStorage.Shared:FindFirstChild("LiftView"), "put LiftView in Shared first")
	for name, src in pairs(new) do game:GetService("ScriptEditorService"):UpdateSourceAsync(SP[name], function() return src end) end
end
for name, src in pairs(new) do table.insert(out, name .. " " .. #src) end
return (if WRITE then "saved: " else "compiles, nothing saved: ") .. table.concat(out, ", ")
