# writes patch.luau from the edit list and the two modules, and new/<script>.luau from the offline copies for the test
import os, sys
D = os.path.dirname(os.path.abspath(__file__))
E = {
"MachineClient": [
("\nlocal STAMINA_SEGMENTS = 10", "\nFEEL.First = require(Shared:WaitForChild(\"FirstLift\")) -- (26 Dec) a new player's first reps; does nothing unless the server set FirstMinute on you\n\nlocal STAMINA_SEGMENTS = 10"),
("repDepth = function(state, now)\n", "repDepth = function(state, now)\n\tif state.first then return FEEL.First.Depth(state, now) end\n"),
("\tif not current or current.racking then return end\n\t-- (owner, 6 Dec: \"if they try to lift", "\tif not current or current.racking then return end\n\tif FEEL.First.Active(current) then FEEL.First.Begin(current, repState, liftTier(current.machine)) return end\n\t-- (owner, 6 Dec: \"if they try to lift"),
("function tryLift()\n\tif not current then return end\n", "function tryLift()\n\tif not current then return end\n\tif FEEL.First.Active(current) then FEEL.First.Tap(current, beginRep) return end\n"),
("\tif not current or not pumpReady() then return false end\n", "\tif not current or FEEL.First.On() or not pumpReady() then return false end\n"),
("local function onLockout(model, character, state)\n\tlocal machine = Machines.ById[model:GetAttribute(\"MachineId\")]\n",
 "local function onLockout(model, character, state)\n\tlocal machine = Machines.ById[model:GetAttribute(\"MachineId\")]\n"
 "\tif state.first and current and model == current.model then\n"
 "\t\tcurrent.lockedSeq, current.lockedBig, current.lastLockout = state.seq, true, os.clock()\n"
 "\t\tcurrent.reps += 1\n\t\trefreshReps()\n\t\tpump(character, machine)\n"
 "\t\tFEEL.First.Land(state, model, character, barOf(model), bars.metal(machine, state.tier))\n"
 "\t\tUIBus.TutorialRep:Fire(machine, current.reps)\n\t\treturn\n\tend\n"),
("\telseif input.UserInputType == Enum.UserInputType.Touch then\n\t\tPOPUP.tapStarts[input]", "\telseif input.UserInputType == Enum.UserInputType.Touch and FEEL.First.Active(current) then\n\t\ttryLift()\n\telseif input.UserInputType == Enum.UserInputType.Touch then\n\t\tPOPUP.tapStarts[input]"),
("\tlastJumpRequest = now\n\tif current and now", "\tlastJumpRequest = now\n\tif FEEL.First.Active(current) then return end\n\tif current and now"),
("\tcurrent.openedAt = os.clock()\n\n\t-- chalk up", "\tcurrent.openedAt = os.clock()\n\tFEEL.First.Enter(current, tryLift)\n\n\t-- chalk up"),
("\tcurrent = nil\n\trequire(Shared.LiftView).Leave()", "\tFEEL.First.Leave()\n\tcurrent = nil\n\trequire(Shared.LiftView).Leave()"),
],
"MachineService": [
("\t\tlocal noZones = inTutorial(data)\n\t\tlocal work = Machines.UsableTier(machine, p0, lv0, pl0)\n\t\tlocal baseline",
 "\t\tlocal noZones = inTutorial(data) or player:GetAttribute(\"FirstMinute\") == true -- (26 Dec) a first rep can't fail\n\t\tlocal work = Machines.UsableTier(machine, p0, lv0, pl0)\n\t\tlocal baseline"),
("\tlocal exactCost = baseCost + (session.staminaCarry or 0)\n", "\tif player:GetAttribute(\"FirstMinute\") == true then baseCost = 0 end -- (26 Dec) and never runs out\n\tlocal exactCost = baseCost + (session.staminaCarry or 0)\n"),
("\tsession.model:SetAttribute(\"Reps\", (session.model:GetAttribute(\"Reps\") or 0) + 1)\n",
 "\tsession.model:SetAttribute(\"Reps\", (session.model:GetAttribute(\"Reps\") or 0) + 1)\n"
 "\tif player:GetAttribute(\"FirstMinute\") == true and machine.plateKind == \"Bar\" and not machine.dumbbell then -- (26 Dec) the others see the plates of rep 4 and 7 (a look only)\n"
 "\t\tlocal first = require(game:GetService(\"ReplicatedStorage\").Shared.FirstLift)\n"
 "\t\tif not session.firstText or session.model:GetAttribute(\"PlateLoad\") ~= session.firstText then\n"
 "\t\t\tsession.firstOwn, session.firstBase = session.model:GetAttribute(\"PlateLoad\"), first.BarText(session.model, machine)\n\t\tend\n"
 "\t\tsession.firstText = first.AddPlates(session.firstBase, tonumber(player:GetAttribute(\"FirstReps\")) or (session.reps or 0) + 1)\n"
 "\t\tsession.model:SetAttribute(\"PlateLoad\", session.firstText)\n"
 "\tend\n"),
("\t\tlocal load = session.model:GetAttribute(\"PlateLoad\")\n\t\tif type(load)", "\t\tlocal load = session.model:GetAttribute(\"PlateLoad\")\n\t\tif load ~= nil and load == session.firstText then load = session.firstOwn end -- (26 Dec) plates that came by themselves aren't the player's own choice\n\t\tif type(load)"),
("\tlocal failed = loadedCost == nil and zone == \"Red\" and", "\tlocal failed = loadedCost == nil and zone == \"Red\" and player:GetAttribute(\"FirstMinute\") ~= true and"),
("\tlocal big = session.nextBig\n", "\tlocal big = session.nextBig and player:GetAttribute(\"FirstMinute\") ~= true\n"),
("\tsession.nextBig = math.random() < Gains.BigRep.Chance\n", "\tsession.nextBig = player:GetAttribute(\"FirstMinute\") ~= true and math.random() < Gains.BigRep.Chance\n"),
("\tenter(player, model)\n\treturn sessions[player] ~= nil\nend\n", "\tenter(player, model)\n\treturn sessions[player] ~= nil\nend\n"
 "-- (26 Dec, the first minute) puts a player on this machine, off their old one first. -> true, or false and why: \"taken\" (a player is on\n"
 "-- it; a gym-goer steps off by itself), \"not ready\" (no living body or no save yet: ask again), \"no machine\", \"refused\" (locked).\n"
 "-- They keep their old machine unless this one is free. Off again: MachineService.LeavePlayer(player)\n"
 "function MachineService.Seat(player, model): (boolean, string?)\n"
 "\tif sessions[player] and sessions[player].model == model then return true end\n"
 "\tlocal machine = model and model.Parent and Machines.ById[model:GetAttribute(\"MachineId\")]\n"
 "\tif not machine or machine.dumbbell then return false, \"no machine\" end\n"
 "\tlocal character = player.Character\n"
 "\tlocal humanoid = character and character:FindFirstChildOfClass(\"Humanoid\")\n"
 "\tif not humanoid or humanoid.Health <= 0 or not character:FindFirstChild(\"HumanoidRootPart\") or not PlayerData.Get(player) then return false, \"not ready\" end\n"
 "\tif humanoid.Sit then -- (on a stool or the skateboard)\n\t\thumanoid.Sit = false\n\t\ttask.wait(0.1)\n\tend\n"
 "\tlocal occupant = occupants[model]\n"
 "\tif occupant and not isNpc(occupant) then return false, \"taken\" end\n"
 "\tleave(player)\n"
 "\tenter(player, model)\n"
 "\tif sessions[player] then return true end\n"
 "\treturn false, \"refused\"\n"
 "end\n"),
],
"LiftSoul": [
("\tui.cash.Visible = not picking and os.clock() - last.cash < 0.9\nend\n", "\tui.cash.Visible = not picking and os.clock() - last.cash < 0.9\n\trequire(Shared.FirstLift).Calm(ui) -- (26 Dec) a new player's first minute: only Stop stays\nend\n"),
("\tui.beat.Visible = bar or attempt ~= nil\n", "\tui.beat.Visible = (bar or attempt ~= nil) and player:GetAttribute(\"FirstMinute\") ~= true\n"),
]}
def q(s):
    n = 1
    while ("]" + "=" * n + "]") in s: n += 1
    return "[" + "=" * n + "[\n" + s + "]" + "=" * n + "]"
src = {k: open(p, encoding="utf-8", newline="").read().replace("\r\n", "\n") for k, p in {"MachineClient": sys.argv[1], "MachineService": sys.argv[2], "LiftSoul": sys.argv[4]}.items()}
os.makedirs(sys.argv[3], exist_ok=True)
for k, edits in E.items():
    s = src[k]
    for a, b in edits:
        assert s.count(a) == 1, (k, s.count(a), a[:70])
        s = s.replace(a, b)
    open(os.path.join(sys.argv[3], k + ".luau"), "w", encoding="utf-8", newline="").write(s)
mods = {m: open(os.path.join(D, m + ".luau"), encoding="utf-8").read() for m in ("FirstLift", "FirstRace")}
out = ['-- First minute, lifting part (26 Dec 2026). Made by gen_patch.py, change it there. Run in Edit, AFTER the publish.',
'-- MODE = "dry" (writes nothing), "apply" or "undo" (undo removes the edits and the two new modules).', 'local MODE = MODE or "dry"', 'local EDITS = {}']
for k, edits in E.items():
    out.append(f"EDITS.{k} = {{")
    for a, b in edits: out.append("{ " + q(a) + ", " + q(b) + " },")
    out.append("}")
out.append("local MODULES = {}")
for m, s in mods.items(): out.append(f"MODULES.{m} = " + q(s))
out.append('''local SES = game:GetService("ScriptEditorService")
local Shared = game:GetService("ReplicatedStorage").Shared
local function find(name)
	local hit
	for _, root in { game:GetService("StarterPlayer"), game:GetService("ServerScriptService"), Shared } do
		for _, d in root:GetDescendants() do
			if d.Name == name and d:IsA("LuaSourceContainer") then assert(not hit, name .. " found twice") hit = d end
		end
	end
	return assert(hit, name .. " not found")
end
local jobs, report = {}, {}
for name, edits in EDITS do
	local target = find(name)
	local new, before = target.Source, #target.Source
	for i, pair in edits do
		local from, to = pair[1], pair[2]
		if MODE == "undo" then from, to = to, from end
		local a, b = string.find(new, from, 1, true)
		assert(a, name .. " edit " .. i .. ": text not found (live source changed? or already patched)")
		assert(not string.find(new, from, a + 1, true), name .. " edit " .. i .. ": text found twice")
		assert(MODE == "undo" or not string.find(new, to, 1, true), name .. " edit " .. i .. ": already patched")
		new = string.sub(new, 1, a - 1) .. to .. string.sub(new, b + 1)
	end
	assert(loadstring(new), name .. " does not compile")
	table.insert(jobs, { target = target, new = new })
	table.insert(report, name .. " " .. before .. " -> " .. #new)
end
for name, source in MODULES do
	assert(loadstring(source), name .. " does not compile")
	assert(MODE == "undo" or not Shared:FindFirstChild(name), name .. " is already there")
end
if MODE ~= "dry" then
	for name, source in MODULES do
		if MODE == "undo" then
			if Shared:FindFirstChild(name) then Shared[name]:Destroy() end
		else
			local m = Instance.new("ModuleScript")
			m.Name, m.Source, m.Parent = name, source, Shared
		end
	end
	for _, j in jobs do SES:UpdateSourceAsync(j.target, function() return j.new end) end
end
return MODE .. ": " .. table.concat(report, ", ")''')
open(os.path.join(D, "patch.luau"), "w", encoding="utf-8", newline="\n").write("\n".join(out) + "\n")
print("ok")
