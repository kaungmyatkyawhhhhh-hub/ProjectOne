-- Client, in a Play: every picture that is really drawn, on the screen and in the world, and which ones are NOT from the new set.
-- Start() once, then open windows / walk around; Report() gives the list. OK = pictures looked at and allowed to stay (shapes, light, auras), id -> why.
local Hunt = {}
Hunt.OK = {} :: { [string]: string }
local seen: { [string]: { path: string, w: number, h: number, n: number } } = {}
local on = false
local function shown(g: Instance): boolean
	local p: Instance? = g
	while p and p ~= game do
		if p:IsA("GuiObject") and not p.Visible then return false end
		if p:IsA("LayerCollector") then return p.Enabled end
		p = p.Parent
	end
	return false
end
local function look(root: Instance)
	for i, d in ipairs(root:GetDescendants()) do
		if i % 1500 == 0 then task.wait() end
		if (d:IsA("ImageLabel") or d:IsA("ImageButton")) and d.ImageTransparency < 0.95 then
			local id = string.match(d.Image, "%d%d%d%d%d+")
			local s = d.AbsoluteSize
			if id and s.X >= 8 and s.Y >= 8 and shown(d) then
				local e = seen[id]
				if not e then seen[id] = { path = d:GetFullName(), w = s.X, h = s.Y, n = 1 } else e.n += 1 end
			end
		end
	end
end
function Hunt.Start()
	if on then return end
	on = true
	task.spawn(function()
		while on do
			look(game.Players.LocalPlayer.PlayerGui)
			look(workspace) -- (signs, boards, stands, bubbles over heads)
			task.wait(1)
		end
	end)
end
function Hunt.Stop() on = false end
function Hunt.Report(): { string }
	local Art = require(game.ReplicatedStorage.Shared.Config.IconArt)
	local new, name = {}, {}
	for n, id in pairs(Art.Real) do local k = string.match(id, "%d+") if k then new[k] = n end end
	for n, id in pairs(Art.Shape) do local k = string.match(id, "%d+") if k then new[k] = "shape " .. n end end
	for _, set in ipairs({ Art.Pack, Art.Own }) do for n, id in pairs(set) do name[string.match(tostring(id), "%d+") or ""] = n end end
	local out = {}
	for id, e in pairs(seen) do
		if not new[id] and not Hunt.OK[id] then
			table.insert(out, string.format("%s %s | %dx%d | %s", id, if name[id] then "OLD ICON " .. name[id] else if Art.Old2New()[id] then "old, has a new one: " .. Art.Old2New()[id] else "?", e.w, e.h, e.path))
		end
	end
	-- the hole the skateboard fell through: a name of the old sets without a real object
	for _, set in ipairs({ Art.Pack, Art.Own }) do for n in pairs(set) do
		local r = Art.Real[Art.As[n] or n]
		if not r or r == "" then table.insert(out, "no real object for the name: " .. n) end
	end end
	table.sort(out)
	return out
end
return Hunt
