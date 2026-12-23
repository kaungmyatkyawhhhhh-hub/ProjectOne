-- 15 (24 Dec): the plate shelf on a phone with a notch, and the lifting screen's switch ON. Run in Edit (Studio). After patch 14.
local RS = game:GetService('ReplicatedStorage')
local function ed(s, list)
	local src = s.Source
	for i, e in ipairs(list) do
		local a, b = src:find(e[1], 1, true)
		assert(a and not src:find(e[1], b + 1, true), s.Name .. ' ' .. i)
		src = src:sub(1, a - 1) .. e[2] .. src:sub(b + 1)
	end
	assert(loadstring(src))
	s.Source = src
	local h = 5381
	for i = 1, #src do h = (h * 33 + src:byte(i)) % 4294967296 end
	return s.Name .. ' ' .. #src .. ' ' .. h
end
local out = ed(RS.Shared.UI.LiftSoul, {
	{ [==[		local x, lastOwned = 8, 0
]==], [==[		local x, lastOwned, starts = 8, 0, {}
		local near = if shelf.wide < 598 then -4 else 6 -- (a phone with a notch: closer together, so all of the plates you own fit)
		local need = x -- (and a little smaller when that is not enough: iPhone 16 Pro)
		for _, p in ipairs(list) do
			if p.tier == nil or p.tier <= s.owned then need += math.max((WIDE[p.lb] or 124) + 6, 94) + near end
		end
		local fit = math.clamp(shelf.wide / (need + 124), 0.8, 1)
]==] },
	{ [==[			x += w + 6
			if not locked then lastOwned = x end
]==], [==[			table.insert(starts, x - 8)
			x += w + (if locked then 6 else near)
			if not locked then lastOwned = x end
]==] },
	{ [==[		shelf.scroll.CanvasPosition = V(math.clamp(lastOwned + 130 - shelf.wide, 0, math.max(0, x - shelf.wide)), 0)
]==], [==[		local want = lastOwned + 124 * fit - shelf.wide
		if want <= 12 then want = 0 end
		for _, start in ipairs(starts) do -- (never half a plate at the left edge)
			if start >= want then want = start break end
		end
		local px = if shelf.scroll.AbsoluteSize.X > 0 then shelf.scroll.AbsoluteSize.X / shelf.wide else 1 -- (CanvasPosition is in screen pixels)
		shelf.scroll.CanvasPosition = V(math.clamp(want, 0, math.max(0, x - shelf.wide)) * px, 0)
]==] },
	{ [==[			local d = if locked then 104 else WIDE[p.lb] or 124
			local w = math.max(d + 6, if locked then 124 else 94)
]==], [==[			local d = (if locked then 104 else WIDE[p.lb] or 124) * fit
			local w = math.max(d + 6, (if locked then 124 else 94) * fit)
]==] },
})
if RS.Shared.Config.GlowUI.Source:find('\tLift = false,', 1, true) then out ..= '\n' .. ed(RS.Shared.Config.GlowUI, { { '\tLift = false,', '\tLift = true,' } }) end
return out
