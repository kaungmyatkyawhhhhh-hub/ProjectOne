-- Back on the pads: Play, CLIENT, while you sit or lie on a machine. How deep the worn back is in the cushion, for sinking in and for floating. Wait 5 s after getting on. FAILs on the game without the patch at sizes 20 and 25; the reverse fly of a new player (size 0) floats 0.23, with and without it.
local player = game:GetService("Players").LocalPlayer
local Shared = game:GetService("ReplicatedStorage").Shared
local Poses, Machines = require(Shared.Config.Poses), require(Shared.Config.Machines)
local body, best, near = player.Character, nil, 12
for _, model in ipairs(workspace:GetDescendants()) do
	local id = model:IsA("Model") and model:GetAttribute("MachineId")
	local pose = id and Machines.ById[id] and Poses[Machines.ById[id].pose]
	local far = pose and pose.pad and (model:GetPivot().Position - body.HumanoidRootPart.Position).Magnitude
	if far and far < near then best, near = { model, pose, id }, far end
end
if not best then return "no machine with a pad near you" end
local model, pose, id = table.unpack(best)
local part = body[if pose.kind == "Sit" then "RightUpperLeg" else "UpperTorso"]
local pad = model:FindFirstChild("Pad", true)
local most, least, foot = -math.huge, math.huge, math.huge
for _ = 1, 90 do
	-- the spot of the cushion under the middle of the back, measured square to the back (a big trunk lies a little tipped)
	local pivot = model:GetPivot()
	local at = pivot:PointToObjectSpace(part.Position)
	local spot = at - pose.pad * (at:Dot(pose.pad) - pose.padAt)
	if pose.kind == "Thrust" then local to = pivot:PointToObjectSpace(pad.Position) spot = Vector3.new(at.X, pose.padAt, math.clamp(at.Z, to.Z - pad.Size.Z / 2, to.Z + pad.Size.Z / 2)) end -- (a narrow bench)
	local to = spot - at
	local back = pivot:VectorToObjectSpace(part.CFrame.ZVector)
	if back:Dot(pose.pad) > 0 then back = -back end
	local deep = part.Size.Z / 2 - to:Dot(back)
	most, least = math.max(most, deep), math.min(least, deep)
	foot = math.min(foot, pivot:PointToObjectSpace(body.RightFoot.Position).Y - body.RightFoot.Size.Y / 2)
	task.wait()
end
local why = if most > (if pose.kind == "Thrust" then 0.7 else 0.55) then "sinks in" elseif most < -0.15 then "floats" else nil -- (cushions 0.35 to 0.5 thick; the box is up to 0.09 deeper than the mesh, 0.25 on the hip thrust, where the back slopes)
return string.format("%s %s%s: %.2f to %.2f in the cushion over 90 frames, part depth %.2f, foot %.2f above the machine's floor", if why then "FAIL" else "PASS", id, if why then " " .. why else "", least, most, part.Size.Z, foot)
