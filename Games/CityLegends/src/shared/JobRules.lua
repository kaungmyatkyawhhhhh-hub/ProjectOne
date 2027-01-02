--[[
	JobRules: the sums for jobs (Config.Jobs), pure so tools/jobs_test.luau can check them.
	J = Config.Jobs. Used by server/Jobs.lua (pays) and client/JobsClient.lua (the HUD bar).
]]

local JobRules = {}

-- rank (1..5) for this much job XP, the XP into that rank and the XP the rank spans (0 at the top)
function JobRules.rank(J: any, xp: number): (number, number, number)
	local r = 1
	for i, need in J.RankXp do
		if xp >= need then
			r = i
		end
	end
	local nextAt = J.RankXp[r + 1]
	if not nextAt then
		return r, 0, 0
	end
	return r, xp - J.RankXp[r], nextAt - J.RankXp[r]
end

function JobRules.mult(J: any, rank: number, double: boolean?): number
	return (J.RankMult[rank] or 1) * (if double then J.DoublePayMult else 1)
end

-- (owner, 19 Nov 2026: AFK limits) a post's pay stops rising after rank 3 (J.PostRankCap: not in Config,
-- its size limit); the rank title and XP still go on
function JobRules.payRank(J: any, job: any, rank: number): number
	return if job.kind == "post" then math.min(rank, J.PostRankCap or 3) else rank
end

function JobRules.paycheck(J: any, job: any, rank: number, double: boolean?): number
	return math.floor(job.paycheck * JobRules.mult(J, JobRules.payRank(J, job, rank), double) + 0.5)
end

-- a bus stop, taxi fare or patrol point: the job's base plus its rate per stud of the leg
function JobRules.taskPay(J: any, job: any, rank: number, dist: number, double: boolean?): number
	return math.floor(((job.base or 0) + (job.perStud or 0) * math.max(0, dist)) * JobRules.mult(J, rank, double) + 0.5)
end

-- a leg this long can't be driven quicker than this
function JobRules.minLegSeconds(J: any, dist: number): number
	return dist / J.MaxSps
end

-- the UTC day number (posts' daily cap)
function JobRules.day(t: number): number
	return math.floor(t / 86400)
end

function JobRules.byId(J: any, id: any): any
	for _, job in J.List do
		if job.id == id then
			return job
		end
	end
	return nil
end

-- (2 Jan 2027) the vehicle of a job at this rank (D = JobsData): the last row of byRank he has reached; has(car id) = its model is here,
-- without it the row before it, and without any of them the job's old car. nil: this job has no vehicle
function JobRules.vehicle(D: any, id: any, rank: number, has: (string) -> boolean): any
	local v = D.Vehicles[id]
	local row = nil
	for _, r in (v and v.byRank) or {} do
		if rank >= r.from and has(r.car) then
			row = r
		end
	end
	return row or v
end
-- (2 Jan 2027, owner: "u can choose ur cars from ur team") all cars of a job: { car, label, look, from, open = his rank has reached it }
function JobRules.vehicles(D: any, id: any, rank: number, has: (string) -> boolean): { any }
	local v = D.Vehicles[id]
	local list = {}
	for _, r in (v and v.byRank) or {} do
		if has(r.car) then
			table.insert(list, { car = r.car, label = r.label, look = r.look, from = r.from, open = rank >= r.from })
		end
	end
	if v and #list == 0 then
		table.insert(list, { car = v.car, label = v.label, look = v.look, from = 1, open = true })
	end
	return list
end

-- cars with beacons, and are they lit: the driver's switch (attribute Beacons) before the game's own (Siren: a call, a chase)
JobRules.BEACONS = { police = true, fire = true } :: { [string]: boolean }
function JobRules.beacons(car: Instance): boolean
	local hand = car:GetAttribute("Beacons")
	if hand ~= nil then
		return hand == true
	end
	return car:GetAttribute("Siren") == true
end
function JobRules.modelHere(car: string): boolean
	local models = game:GetService("ReplicatedStorage"):FindFirstChild("CarModels", true)
	return models ~= nil and models:FindFirstChild(car) ~= nil
end

return JobRules
