-- In Play (Client): how many machines are really set up. Moves each free machine's bar 2 studs for a moment through PlateLift
-- (onboarding's probe, 25 Dec). FAULT = true makes the fault on purpose, on this screen only: a copy of a crunch bench comes
-- in with its MachineId 1 s late. The old script never sets that one up (DEAD 1, every time), the new one does (DEAD 0).
local FAULT = FAULT or false
local CS = game:GetService("CollectionService")
local M = require(game.ReplicatedStorage.Shared.Config.Machines)
local function load(m) local d = M.ById[m:GetAttribute("MachineId")] return m:FindFirstChild(d and d.load or "Bar") end
local function busy(m) return m:GetAttribute("UserId") or (m:FindFirstChild("Occupant") and m.Occupant.Value) end
local made = false
if FAULT then
	for _, m in CS:GetTagged("Machine") do
		if m:GetAttribute("MachineId") == "CrunchBench" and load(m) and not busy(m) then
			local copy = m:Clone()
			CS:RemoveTag(copy, "Machine")
			copy:SetAttribute("MachineId", nil)
			assert(copy:FindFirstChild("Load") and not copy:FindFirstChild("Bar"), "this copy cannot show the fault")
			copy.Name = "FAULT_CrunchBench"
			copy.Parent = m.Parent
			CS:AddTag(copy, "Machine")
			task.wait(1)
			copy:SetAttribute("MachineId", "CrunchBench")
			task.wait(1)
			made = true
			break
		end
	end
	assert(made, "no free crunch bench here: stand near one and run it again")
end
local ok, dead, skip = 0, {}, 0
for _, m in CS:GetTagged("Machine") do
	local b = load(m)
	local id = m:GetAttribute("MachineId") -- (the probe would put the stone and the keg at the wrong height)
	if not b or not b:IsA("BasePart") or busy(m) or id == "AtlasStone" or id == "KegToss" then skip += 1 continue end
	local was, at = m:GetAttribute("PlateLift"), b.CFrame
	m:SetAttribute("PlateLift", (was or 0) + 2)
	task.wait() task.wait()
	local moved = (b.CFrame.Position - at.Position).Magnitude
	m:SetAttribute("PlateLift", was)
	task.wait()
	if moved > 1 then ok += 1 else table.insert(dead, m.Name) end
end
return ("registered %d, DEAD %d, skipped %d | %s"):format(ok, #dead, skip, table.concat(dead, " "))
