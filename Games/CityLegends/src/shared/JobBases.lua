--[[
	JobBases (26 Dec 2026, owner: "all the jobs should have a base, for example if the player is a cop, they will start at a
	jail police station"): where each job starts. Taking a job on JOBS, or the first drive of a visit with it, puts you there in
	the job's car (server/Jobs.lua). A list of free parking spots, ground level, facing the way out; the first empty one is taken.
	A job without a list starts where you are. The taxi rank and the parcel depot stand beside the police station
	(tools/jail_kit/build_jobs.py, in the station's frame); the tea shop is the one that was there.
]]

local JailData = require(script.Parent:WaitForChild("JailData"))

local spot = JailData.spot
-- the kerb by the tea shop's post, facing with the traffic
local function kerb(along: number): CFrame
	local way = Vector3.new(-0.631, 0, 0.776)
	local p = Vector3.new(35553.1, 36.45, 27386.1) + Vector3.new(0.776, 0, 0.631) * 7.5 + way * along
	return CFrame.lookAt(p, p + way)
end

-- on the kerb lane in front of the Central Fire Station (its front 35925.3, 44576.9), with the traffic: tools/jobs/fire_spot.py
local function engine(x: number, z: number): CFrame
	local p = Vector3.new(x, 23.1, z)
	return CFrame.lookAt(p, p + Vector3.new(-0.031, 0, 1))
end
local FIRE = { engine(35986.3, 44576.9), engine(35987.0, 44553.1), engine(35985.5, 44600.8) }

return {
	police = if JailData.On then JailData.Patrol else nil,
	taxi = { spot(-196, 0.12, 16, 0, -1), spot(-184, 0.12, 16, 0, -1), spot(-208, 0.12, 16, 0, -1), spot(-208, 0.12, -1, -1, 0) }, -- (the bay at -172 has a waiting taxi: tools/jail_kit/rank_life.py)
	delivery = { spot(-256, 0.12, 6, 0, -1), spot(-236, 0.12, 6, 0, -1), spot(-276, 0.12, 6, 0, -1) },
	tea = { kerb(0), kerb(22), kerb(-22) },
	-- (1 Jan 2027) the power company's crew parks in the parcel depot's yard; the cafe, the cleaner and the car dealer start on foot (server/Work.base)
	epc = { spot(-276, 0.12, 6, 0, -1), spot(-256, 0.12, 6, 0, -1), spot(-236, 0.12, 6, 0, -1) },
	fire = FIRE,
} :: { [string]: { CFrame } }
