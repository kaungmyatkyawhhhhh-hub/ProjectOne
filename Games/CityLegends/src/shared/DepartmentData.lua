--!strict
--[[
	DepartmentData (2 Jan 2027, owner: "i want there to be a community around this game, for example, MM Firefighters, MM Police
	Force and more"): which job belongs to which department. One row per job; the names are made up, no real force.
	name = Strings "dept.<id>"; call = the word of the callsign ("FIRE 07"); tint = the callsign over the head; plate = the job
	car's number plate shows the callsign (the taxi keeps its real red hire plate).
	Ranks are the job's own (Config.Jobs ranks, Strings "jobRank.<job>", saved job XP): nothing new is saved here.
	A new department = a row here, its job in Config.Jobs, its clothes in WorkData.Wear. Off: Departments in Config.Jobs.
]]
local rgb = Color3.fromRGB

export type Row = { id: string, name: string, call: string, tint: Color3, plate: boolean }
local D = {}

D.Most = 99 -- callsigns per word: 01 to 99
D.Jobs = {
	fire = { id = "fire", name = "MM Fire", call = "FIRE", tint = rgb(255, 150, 96), plate = true },
	police = { id = "police", name = "MM Police", call = "POLICE", tint = rgb(140, 184, 255), plate = true },
	epc = { id = "power", name = "MM Power", call = "POWER", tint = rgb(255, 214, 110), plate = true },
	rescue = { id = "rescue", name = "MM Rescue", call = "RESCUE", tint = rgb(150, 226, 170), plate = true }, -- (no such job yet: the row waits)
	taxi = { id = "transit", name = "MM Transit", call = "TRANSIT", tint = rgb(240, 226, 170), plate = false },
	bus = { id = "transit", name = "MM Transit", call = "TRANSIT", tint = rgb(240, 226, 170), plate = false },
} :: { [string]: Row }

return D
