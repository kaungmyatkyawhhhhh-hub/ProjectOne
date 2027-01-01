--[[
	JobPlace (shared, 1 Jan 2027): where a job starts, for the maps and the job's page. One question, one answer:
	  JobPlace.at("cafe") -> Vector3?   (nil: this job has no place of its own)
	It keeps no numbers: cars' jobs stand in shared/JobBases, the jobs on foot in shared/WorkData.
]]

local function need(name: string): any
	return require(script.Parent:WaitForChild(name))
end

local JobPlace = {}

local function find(id: string): Vector3?
	local base = need("JobBases")[id]
	if base then
		return base[1].Position
	end
	local W = need("WorkData")
	if id == "cafe" then
		return W.cafe.Work
	elseif id == "janitor" then
		return W.janitor.Base.Position
	elseif id == "dealer" then
		for _, room in need("Showrooms").List do
			if room.id == W.dealer.Room then
				return room.arrive.Position
			end
		end
	elseif id == "valet" then
		return W.valet.Hotels[1].porch.Position
	end
	return nil
end

local known: { [string]: any } = {}
function JobPlace.at(id: string): Vector3?
	if known[id] == nil then
		local ok, at = pcall(find, id)
		known[id] = if ok and at then at else false
	end
	return known[id] or nil
end

return JobPlace
