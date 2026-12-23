--!strict
-- Best: who got furthest in Endless, one list per legend. Kept in ordered stores "LTD_Best_<legend>", key = the player's number.
-- Asked to forget a player? Remove his key here too, not only in LTD_Players.
local Best = { busy = 0 }
local names = {} :: { [number]: string }
local stores = {} :: any
function Best.store(legend: string): any -- nil when there is none. Studio has its own, so a test never shows up in the real list
	if stores[legend] == nil then
		local ok, s = pcall(function()
			return game:GetService("DataStoreService"):GetOrderedDataStore((if game:GetService("RunService"):IsStudio() then "LTD_StudioBest_" else "LTD_Best_") .. legend)
		end)
		stores[legend] = if ok then s else false
	end
	return stores[legend] or nil
end
function Best.post(store: any, id: number, wave: number)
	if not store or not (wave >= 1) or wave % 1 ~= 0 then -- nan fails too
		return
	end
	Best.busy += 1
	for i = 1, 3 do
		local ok = pcall(function()
			store:UpdateAsync(tostring(id), function(old: any)
				return if type(old) == "number" and old >= wave then nil else wave
			end)
		end)
		if ok or i == 3 then
			break
		end
		task.wait(i)
	end
	Best.busy -= 1
end
function Best.read(store: any, n: number, name: (number) -> string): { any }?
	if not store then
		return nil
	end
	local ok, page = pcall(function()
		return store:GetSortedAsync(false, n):GetCurrentPage()
	end)
	if not ok then
		return nil
	end
	local out = {}
	for i, q in page do
		local id = tonumber(q.key) or 0
		if not names[id] then
			local found, s = pcall(name, id)
			names[id] = if found then s else nil :: any
		end
		out[i] = { id = id, n = names[id] or "Player", w = q.value }
	end
	return out
end
function Best.pack(list: { any }?): string
	return game:GetService("HttpService"):JSONEncode(list or {})
end
return Best
