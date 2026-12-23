-- (23 Dec, worker lifting; found by onboarding) PlateClient: a held / hanging loading rod with 0 lb on it is not drawn.
-- Bodyweight machines (Crunch Bench, Pull-Up Bar, Dips, Hanging Leg Raise) hold their plate on a short loose rod; with no
-- plate it was a bare dark rod at the player's hips. Run with execute_luau in Edit. WRITE = false: compile check only.
local WRITE = false
local E = {
	{ [[-- what this machine shows now: nil = nothing; else the tier, the plate list, the layout]],
	[[-- (23 Dec) the short loose rod a bodyweight machine's plate sits on: hidden while no plate is on it (picture safety). Never a
-- long bar you hang from, never a strongman object, a stack or the treadmill's belt
local function looseRod(model, machine)
	if not machine or machine.layout ~= "Center" or machine.dumbbell or machine.strongman or machine.trains == "Stamina" or model:GetAttribute("Stack") then return nil end
	local rod = barPart(model, machine)
	return if rod and rod.Size.Magnitude < 2 then rod else nil
end

-- what this machine shows now: nil = nothing; else the tier, the plate list, the layout]] },
	{ [[			input = { machine = machine, rest = rest, list = list, tier = tier,]],
	[[			input = { machine = machine, rest = rest, list = list, on = Machines.ById[model:GetAttribute("MachineId")], tier = tier,]] },
	{ [[		if not input.machine then
			release(model)]],
	[[		-- (every step, not only on a change: a streamed-in rod is a new part)
		local rod = looseRod(model, input.on)
		if rod then
			local see = if input.machine then 0 else 1
			if rod.LocalTransparencyModifier ~= see then rod.LocalTransparencyModifier = see end
		end

		if not input.machine then
			release(model)]] },
}
local target = game.StarterPlayer.StarterPlayerScripts.PlateClient
local src = target.Source
for i, e in ipairs(E) do
	local a, b = string.find(src, e[1], 1, true)
	assert(a, "edit " .. i .. ": text not found")
	assert(not string.find(src, e[1], b + 1, true), "edit " .. i .. ": text found twice")
	src = string.sub(src, 1, a - 1) .. e[2] .. string.sub(src, b + 1)
end
assert(loadstring(src), "does not compile")
if WRITE then game:GetService("ScriptEditorService"):UpdateSourceAsync(target, function() return src end) end
return (if WRITE then "saved " else "compiles, nothing saved ") .. #src
