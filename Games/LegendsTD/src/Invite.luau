--!strict
-- Invite: gold for bringing somebody new (Config.Guest). Roblox says who invited a player (GetJoinData().ReferredByPlayerId).
-- It counts when the new one has finished a first match, so joining and leaving is worth nothing. The one who invited may be offline or
-- on another server: his gold waits in the store "LTD_Mail", key = his number, until he comes. Asked to forget a player? Remove that key too.
local Invite = { busy = 0 }
-- data = the save as it was loaded. Only a first visit ever can have a host
function Invite.host(data: any, by: any, id: number): number
	return if type(by) == "number" and by > 0 and by ~= id and data.gold == nil then by else 0
end
function Invite.played(p: Instance, C: any): (number?, number) -- after a match: who invited him, and his own gold. Only once
	local host = p:GetAttribute("Host") or 0
	if host <= 0 then
		return nil, 0
	end
	p:SetAttribute("Host", 0)
	p:SetAttribute("Gold", p:GetAttribute("Gold") :: number + C.Guest.New)
	return host, C.Guest.New
end
function Invite.post(store: any, host: number, wait: any?)
	if not store then
		return
	end
	Invite.busy += 1
	for i = 1, 3 do
		if pcall(store.UpdateAsync, store, tostring(host), function(old: any)
			return (if type(old) == "number" then old else 0) + 1
		end) then
			break
		end
		(wait or task.wait)(i)
	end
	Invite.busy -= 1
end
function Invite.claim(store: any, id: number, p: Instance, C: any): (number, number) -- friends paid, gold
	local ok, some = pcall(function()
		return store:GetAsync(tostring(id))
	end)
	if not ok or type(some) ~= "number" or some <= 0 then
		return 0, 0
	end
	local n = 0
	ok = pcall(store.UpdateAsync, store, tostring(id), function(old: any)
		n = if type(old) == "number" then old else 0
		return 0
	end)
	if not ok then
		return 0, 0
	end
	local had = p:GetAttribute("Guests") or 0
	n = math.clamp(n, 0, math.max(0, C.Guest.Max - had))
	p:SetAttribute("Guests", had + n)
	p:SetAttribute("Gold", p:GetAttribute("Gold") :: number + n * C.Guest.Host)
	return n, n * C.Guest.Host
end
return Invite
