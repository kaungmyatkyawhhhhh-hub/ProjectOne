-- Play only, Client (this screen only, gone after Stop). Makes the fault of 25 Dec on purpose: about 76 machines arrive, but
-- their one arrival signal is worth nothing, because the MachineId is still missing when it comes.
-- 1. BEFORE: ReplicatedStorage attribute MachineSweepOff = true (Client). 2. run this. 3. Doctor Run({ only = { "machines" } }):
-- about 76 dead. 4. MachineSweepOff = nil, wait 2 s, Doctor again: 0 dead. Then real reps on three of the machines printed here.
local HOW_MANY = 76
local CS = game:GetService("CollectionService")
local taken = {}
for _, m in CS:GetTagged("Machine") do
	if #taken >= HOW_MANY then break end
	local occupant = m:FindFirstChild("Occupant")
	if m:IsDescendantOf(workspace) and not m:GetAttribute("UserId") and not (occupant and occupant.Value) then
		table.insert(taken, { m = m, parent = m.Parent, id = m:GetAttribute("MachineId") })
	end
end
for _, t in taken do t.m.Parent = nil end
task.wait(1) -- (MachineClient looks every 0.25 s and lets go of a machine that isn't in the world)
for _, t in taken do t.m:SetAttribute("MachineId", nil) end
for _, t in taken do t.m.Parent = t.parent end
task.wait(0.5) -- (the signals have come by now, for machines without an id)
for _, t in taken do t.m:SetAttribute("MachineId", t.id) end
task.wait(0.5)
local names = {}
for _, t in taken do table.insert(names, t.m:GetFullName():gsub("^Workspace%.", "") .. "@" .. math.floor(t.m:GetPivot().X) .. "," .. math.floor(t.m:GetPivot().Z)) end
return #taken .. " machines made deaf: " .. table.concat(names, " ")
