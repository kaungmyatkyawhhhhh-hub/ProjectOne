-- v12j (8 Dec, store-design): NORTH STAR title stripes ~30 deg on screen; "19 Dec" read from Config/Limiteds endsAt.
local RS = game:GetService("ReplicatedStorage")
local SES = game:GetService("ScriptEditorService")
local function patch(scr, pairs_)
	local src = scr.Source
	for _, p in ipairs(pairs_) do
		local a, b = string.find(src, p[1], 1, true)
		assert(a, scr.Name .. ": not found: " .. p[1]:sub(1, 60))
		assert(not string.find(src, p[1], b + 1, true), scr.Name .. ": found twice: " .. p[1]:sub(1, 60))
		src = src:sub(1, a - 1) .. p[2] .. src:sub(b + 1)
	end
	assert(loadstring(src), scr.Name .. ": compile failed")
	SES:UpdateSourceAsync(scr, function() return src end)
end

-- Kit: Roblox turns a UIGradient in real screen space, so the old "squash the angle by h/w" made the stripes ~10 deg
patch(RS.Shared.UI.Kit, {
	{ [=[st.fill = New("UIGradient", { Name = "Fancy12", Rotation = opts.rotation or -25,]=], [=[st.fill = New("UIGradient", { Name = "Fancy12", Rotation = opts.rotation or -30,]=] },
	{ [=[local want = math.rad(math.abs(opts.rotation or -25))
				local sgn = if (opts.rotation or -25) < 0 then -1 else 1
				st.fill.Rotation = sgn * math.deg(math.atan(math.tan(want) * h / w))]=],
	  [=[-- (8 Dec, owner: stripes ~30 deg, they looked ~10; UIGradient.Rotation is already the on-screen angle)
				st.fill.Rotation = opts.rotation or -30]=] },
})

-- Config: the end date comes from endsAt (the founder sets endsAt; the words follow)
patch(RS.Shared.Config.Limiteds, {
	{ [=[and it is never sold again after 19 Dec.",]=], [=[and it is never sold again after {ends}.",]=] },
	{ [=[Limiteds.ByKey, Limiteds.ByProduct = {}, {}
for _, item in ipairs(Limiteds.List) do]=],
	  [=[-- "27 Dec" from an end time (UTC), for every text that names the end day
function Limiteds.EndDay(item): string
	local t = item and item.endsAt
	if not t or t >= math.huge then return "the event ends" end
	return (string.gsub(os.date("!%d %b", t), "^0", ""))
end

Limiteds.ByKey, Limiteds.ByProduct = {}, {}
for _, item in ipairs(Limiteds.List) do
	if item.text then item.text = string.gsub(item.text, "{ends}", Limiteds.EndDay(item)) end]=] },
})
patch(RS.Shared.Config.Auras, {
	{ [=[how = "LIMITED: max 100, until 19 Dec only",]=],
	  [=[how = (function() local L = require(script.Parent.Limiteds) local it = L.ByKey.NorthStar return "LIMITED: max " .. (it and it.stock or 100) .. ", until " .. L.EndDay(it) .. " only" end)(),]=] },
})
return "v12j applied"
