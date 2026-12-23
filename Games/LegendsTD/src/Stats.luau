--!strict
-- Stats: what the owner sees in the Creator Dashboard (Analytics): how far new players get, where gold comes from and goes, how matches end. Never stops the game.
local Stats = {}
Stats.__index = Stats
Stats.Steps = { "Joined", "Map", "Placed", "Upgraded", "Wave 3", "Finished", "Won", "Chest" } -- the first visit, in this order. Only add at the end
function Stats.new(service: any): any -- nil: tell nobody (Studio)
	return setmetatable({ to = service, told = setmetatable({}, { __mode = "k" }) }, Stats)
end
function Stats._tell(self: any, f: (any) -> ())
	if self.to then
		pcall(f, self.to)
	end
end
function Stats.step(self: any, p: any, name: string)
	local told, n = self.told[p] or {}, table.find(Stats.Steps, name)
	self.told[p] = told
	if n and not told[name] then
		told[name] = true
		self:_tell(function(to)
			to:LogOnboardingFunnelStepEvent(p, n, name)
		end)
	end
end
function Stats.gold(self: any, p: any, n: number, why: string) -- after the gold has changed
	if n ~= 0 then
		self:_tell(function(to)
			to:LogEconomyEvent(p, if n > 0 then Enum.AnalyticsEconomyFlowType.Source else Enum.AnalyticsEconomyFlowType.Sink, "Gold", math.abs(n), p:GetAttribute("Gold"), if n > 0 then Enum.AnalyticsEconomyTransactionType.Gameplay.Name else Enum.AnalyticsEconomyTransactionType.Shop.Name, why)
		end)
	end
end
function Stats.code(self: any, p: any, word: string) -- which creator's code brings players
	self:_tell(function(to)
		to:LogCustomEvent(p, "Code", 1, { [Enum.AnalyticsCustomFieldKeys.CustomField01.Name] = word })
	end)
end
function Stats.match(self: any, p: any, m: any)
	self:_tell(function(to)
		to:LogCustomEvent(p, "Match end wave", m.wave, { [Enum.AnalyticsCustomFieldKeys.CustomField01.Name] = m.mode, [Enum.AnalyticsCustomFieldKeys.CustomField02.Name] = m.map, [Enum.AnalyticsCustomFieldKeys.CustomField03.Name] = if m.win then "Won" else "Lost" })
	end)
end
return Stats
