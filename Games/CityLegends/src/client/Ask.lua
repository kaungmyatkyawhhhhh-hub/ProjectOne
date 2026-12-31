--[[
	Ask (client, 31 Dec 2026): asking the server without an error reaching the screen. Knows no remote by itself.
	It must not show messages or keep a busy flag: who needs those (Chauffeur, Housing, Market) asks in its own way.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Ask = {}

-- the answer, or nil when it failed (no remote, an error on the server)
function Ask.any(call: RemoteFunction?, ...: any): any
	if not call then
		return nil
	end
	local ok, res = pcall(call.InvokeServer, call, ...)
	return if ok then res else nil
end

-- the same, for answers that must be a table: anything else is nil
function Ask.table(call: RemoteFunction?, ...: any): any
	local res = Ask.any(call, ...)
	return if type(res) == "table" then res else nil
end

-- a remote by name for a start step: at most 20 s, then a warning and nil (the step ends, its thread doesn't wait for ever)
function Ask.remote(name: string): any
	local folder = ReplicatedStorage:WaitForChild("Remotes", 20)
	local r = folder and folder:WaitForChild(name, 20)
	if not r then
		warn("[CityLegends] startup: remote " .. name .. " missing after 20 s, going on without it")
	end
	return r
end

return Ask
