--!strict
--[[
	HourCap (shared, 31 Dec 2026): the limit on what one way of earning pays in an hour: in full up to the limit, then a tenth.
	By UserId, so leaving and coming back doesn't start the hour again. One HourCap.new per way of earning, kept by its server
	module. It only counts: the caller pays, and puts 2x Cash, VIP and the like on top of what take gives back.
]]
local HourCap = {}

export type Cap = { take: (self: Cap, userId: number, amount: number, now: number, whole: boolean?) -> number }

-- take = how much of `amount` he gets, already counted. now = os.clock(); whole = whole dollars, rounded down before they count
function HourCap.new(limit: number): Cap
	local hours: { [number]: { at: number, paid: number } } = {}
	return {
		take = function(_self: Cap, userId: number, amount: number, now: number, whole: boolean?): number
			local hour = hours[userId]
			if not hour or now - hour.at > 3600 then
				hour = { at = now, paid = 0 }
				hours[userId] = hour
			end
			local paid = math.min(amount, math.max(amount * 0.1, limit - hour.paid))
			if whole then
				paid = math.floor(paid)
			end
			hour.paid += paid
			return paid
		end,
	}
end

return HourCap
