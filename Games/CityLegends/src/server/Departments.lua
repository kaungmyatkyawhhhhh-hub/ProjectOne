--!strict
--[[
	Departments (server, 2 Jan 2027): the callsign of everybody at work for a department (shared/DepartmentData). He gets it when
	his job begins, nobody else in this server has it, and it is free again when he leaves the job or the server. The number
	comes from his user id, so he mostly finds the same one again. Nothing is saved.
	Player attributes: Callsign ("FIRE 07"), Dept (the department's id), DeptRank (1 to 5; server/WorkWear dresses him by it),
	RankJob, RankNow, RankShare (every job: its id, his rank, the way to the next 0..1; client/RankStrip shows them).
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config")) :: any
local Data = require(Shared:WaitForChild("DepartmentData"))

local Departments = {}

local owner: { [string]: Player } = {} -- callsign -> who has it
local has: { [Player]: { call: string, sign: string? } } = {}

local function put(player: Player, name: string, value: any)
	if player:GetAttribute(name) ~= value then
		player:SetAttribute(name, value)
	end
end

local function free(player: Player)
	local h = has[player]
	has[player] = nil
	if h and h.sign and owner[h.sign] == player then
		owner[h.sign] = nil
	end
end

local function pick(player: Player, word: string): string?
	local first = player.UserId % Data.Most
	for i = 0, Data.Most - 1 do
		local sign = string.format("%s %02d", word, (first + i) % Data.Most + 1)
		if not owner[sign] then
			owner[sign] = player
			return sign
		end
	end
	return nil
end

-- his job and rank now (server/Jobs.lua, once a second and at every change; nil = no job). Gives back his callsign
function Departments.sync(player: Player, job: string?, rank: number?, share: number?): string?
	local row = if Config.Jobs.Departments and job then Data.Jobs[job] else nil
	local h = has[player]
	if h and (not row or h.call ~= row.call) then
		free(player)
		h = nil
	end
	if row and not h then
		h = { call = row.call, sign = pick(player, row.call) }
		has[player] = h
	end
	local sign = if h then h.sign else nil
	put(player, "Callsign", sign)
	put(player, "Dept", if row then row.id else nil)
	put(player, "DeptRank", if row then rank else nil)
	put(player, "RankJob", if rank then job else nil)
	put(player, "RankNow", rank)
	put(player, "RankShare", if rank and share then math.floor(share * 1000 + 0.5) / 1000 else nil)
	return sign
end

-- the job car's number plate (a real plate with other words: no new part, no light, nothing that can flicker)
function Departments.plate(car: Instance, job: string, sign: string?)
	local row = Data.Jobs[job]
	sign = sign and sign:gsub("^FIRE", "FD") -- (the plate letters have no I, as on a real plate)
	if sign and row and row.plate and car:GetAttribute("JobCar") == job and car:GetAttribute("Plate") ~= sign then
		car:SetAttribute("Plate", sign)
	end
end

function Departments.tint(job: string): Color3?
	local row = Data.Jobs[job]
	return if row then row.tint else nil
end

Departments.forget = free -- he left the server

return Departments
