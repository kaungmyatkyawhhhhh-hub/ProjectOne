--!strict
-- Paid: what Robux bought. Only fixed things, never gold, luck or a roll (Config.Shop). Attributes: P_<Key> = owns that pass, Lives = second chances left,
-- Packed = the fixed team was given, Bills = the last receipts, so none counts twice.
local Paid = {}
function Paid.take(p: Instance, key: string, bill: string): boolean -- false: we had this receipt already
	local bills = string.split(p:GetAttribute("Bills") or "", ",")
	if table.find(bills, bill) then
		return false
	end
	table.insert(bills, bill)
	while #bills > 30 or bills[1] == "" do
		table.remove(bills, 1)
	end
	if key == "Life" then
		p:SetAttribute("Lives", (p:GetAttribute("Lives") or 0) + 1)
	end
	p:SetAttribute("Bills", table.concat(bills, ","))
	return true
end
function Paid.pack(p: Instance, Cfg: any, give: (string) -> ()) -- the fixed team, once
	if not p:GetAttribute("P_Pack") or p:GetAttribute("Packed") then
		return
	end
	p:SetAttribute("Packed", true)
	for _, q in Cfg.Shop do
		for _, k in if q.Key == "Pack" then q.Units else {} do
			give(k)
		end
	end
end
function Paid.rest(who: any, gold: number): number -- a match can end twice (second chance): the second time only what is new
	local more = math.max(0, gold - (who.paid or 0))
	who.paid = (who.paid or 0) + more
	return more
end
return Paid
