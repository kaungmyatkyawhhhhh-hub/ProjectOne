-- SUPERSEDED (8 Dec): not run as written; the final v6c positions are in ../README.md "v6c placed" (stats 7.3, -10.3, yaw -15).
-- v6c (8 Dec, founder): STATS board beside the RIGHT art board (BoardLift), Gym League style,
-- angled toward the approach, so the sight line from the BUY pad side to the mannequin is free.
-- Run in Edit. Rests on whatever is under it (deck or floor), yaw snapped to 15 deg.
local s = workspace.Gym.NorthStarStandV6
local stats, lift, plat = s.Stats, s.BoardLift, s.Platform
local GAP = 0.35
local lcf, lsz = lift:GetBoundingBox()
local _, ssz = stats:GetBoundingBox()
-- outer side of the lift board (away from the stand centre), slightly toward the front
local C = plat:GetPivot().Position
local side = Vector3.new(lcf.Position.X - C.X, 0, 0).Unit
local x = lcf.Position.X + side.X * (lsz.X / 2 + ssz.X / 2 + GAP)
local z = lcf.Position.Z - 1.2
-- face the approach (front centre of the stand), snapped to 15 deg
local target = Vector3.new(C.X, 0, C.Z - 14)
local dir = (target - Vector3.new(x, 0, z))
local yaw = math.atan2(-dir.X, -dir.Z)
yaw = math.rad(math.floor(math.deg(yaw) / 15 + 0.5) * 15)
stats:PivotTo(CFrame.new(x, 0, z) * CFrame.Angles(0, yaw, 0))
-- rest on the ground under it
local p = RaycastParams.new(); p.FilterType = Enum.RaycastFilterType.Exclude
p.FilterDescendantsInstances = { stats }
local bcf, bsz = stats:GetBoundingBox()
local hit = workspace:Raycast(Vector3.new(x, 20, z), Vector3.new(0, -40, 0), p)
local groundY = hit and hit.Position.Y or 0
local bottom = bcf.Position.Y - bsz.Y / 2
stats:PivotTo(stats:GetPivot() + Vector3.new(0, groundY - bottom, 0))
return string.format("stats at %.2f %.2f %.2f yaw %d, ground %s y=%.2f",
	x, stats:GetPivot().Position.Y, z, math.deg(yaw), hit and hit.Instance:GetFullName() or "none", groundY)
