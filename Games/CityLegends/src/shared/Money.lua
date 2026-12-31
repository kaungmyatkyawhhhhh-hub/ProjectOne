--[[
	Money (shared, 31 Dec 2026): how money is written. One place, client and server.
	Money.cash(1234.6) = "$1,234"; Money.cash(-500) = "-$500". Only the look: who has how much is PlayerData.
]]
local Money = {}

function Money.cash(n: number): string
	local s = string.format("%d", math.floor(math.abs(n)))
	local k = 1
	while k > 0 do
		s, k = string.gsub(s, "^(%d+)(%d%d%d)", "%1,%2")
	end
	return (if n <= -1 then "-$" else "$") .. s
end

return Money
