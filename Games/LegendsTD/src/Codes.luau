--!strict
-- Codes: a word from a video or the game page gives gold, once for each player. One word for each creator: the numbers in the Creator Dashboard ("Code") then show who brings players.
-- Only gold, nothing random. Until = os.time() of the end, leave it out for no end. An empty list hides the field in the game.
local Codes = {}
Codes.List = {} :: { [string]: { Gold: number, Until: number? } } -- example: MIA10 = { Gold = 100, Until = 1800000000 }
Codes.Slow = "Too fast. Try again in a minute."
local tries = setmetatable({}, { __mode = "k" }) :: any
function Codes.take(p: Instance, word: any, list: any, now: number): (number?, string)
	if type(word) ~= "string" or #word > 40 then
		return nil, "This code does not exist."
	end
	local t = tries[p]
	if not t or now - t.at >= 60 then
		t = { at = now, n = 0 }
		tries[p] = t
	end
	t.n += 1
	if t.n > 5 then
		return nil, Codes.Slow
	end
	word = word:upper():gsub("[^%w]", "")
	local c, used = list[word], string.split(p:GetAttribute("Codes") or "", ",")
	if not c then
		return nil, "This code does not exist."
	elseif table.find(used, word) then
		return nil, "You have used this code."
	elseif c.Until and now > c.Until then
		return nil, "This code is over."
	end
	table.insert(used, word)
	p:SetAttribute("Codes", table.concat(used, ","))
	p:SetAttribute("Gold", p:GetAttribute("Gold") :: number + c.Gold)
	return c.Gold, word
end
return Codes
