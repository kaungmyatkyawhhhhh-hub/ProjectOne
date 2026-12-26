--[[
	JobBases (26 Dec 2026, owner: "all the jobs should have a base, for example if the player is a cop, they will start at a
	jail police station"): where each job starts. Taking a job on JOBS, or the first drive of a visit with it, puts you there in
	the job's car (server/Jobs.lua). A list of free parking spots, ground level, facing the way out; the first empty one is taken.
	A job without a list starts where you are.
]]

local JailData = require(script.Parent:WaitForChild("JailData"))

return {
	police = if JailData.On then JailData.Patrol else nil,
} :: { [string]: { CFrame } }
