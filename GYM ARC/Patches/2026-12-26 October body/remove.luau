-- the way back: body v19 on again, the October set gone. Then edits.luau with BACK = true, TRY = false.
local RS, SS = game.ReplicatedStorage, game.ServerStorage
local old = assert(SS:FindFirstChild("BodyStagesV19_before_October"), "body v19 is not parked")
local now = RS:FindFirstChild("BodyStagesV19")
if now then assert(now:GetAttribute("Look") == "October", "that is not the October set") now:Destroy() end
old.Name = "BodyStagesV19"
old.Parent = RS
return "body v19 is back"
