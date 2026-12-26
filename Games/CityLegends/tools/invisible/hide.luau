--[[ The invisible tutorial test, part 1 (26 Dec 2026): hides everything that TELLS a player what to do or where to go. The world stays.
	Paste into execute_luau, datamodel Client, in a running Play, when the player sits in the car. No script is changed, nothing is saved.
	Hidden: every screen of the game, words and icons that float over things (BillboardGui), the blue drop column, job rings, the
	waypoint's light, the robbery's drop-off ring and lane, outlines (Highlight), every "press E" prompt. What comes later is caught too
	(listeners, no loop). Kept: car, camera, traffic, street / shop / job-board signs (SurfaceGui, pictures), road paint, lamp glows,
	headlight glare, the gold chips (nearest one 1,700 studs away).
	_G.INV.say() = what is hidden now   _G.INV.left() = floating words still seen (must be 0)   _G.INV.show() = all back
	Then tools/invisible/look.luau. Roblox's own top bar and chat are never in a screen_capture. ]]
local Players = game:GetService("Players")
local Tags = game:GetService("CollectionService")
local Prompts = game:GetService("ProximityPromptService")
local me = Players.LocalPlayer
assert(me, "run this on the Client of a running Play")
if _G.INV then
	_G.INV.show()
end

local INV = {}
_G.INV = INV
local held: { [any]: any } = {}
local conns = {}

-- keeps one property at `off`; what the game sets meanwhile is remembered and comes back with show()
local function hold(o: any, prop: string, off: any, group: string)
	if held[o] then
		return
	end
	local h: any = { prop = prop, off = off, was = o[prop], want = o[prop], group = group, sets = 0 }
	held[o] = h
	o[prop] = off
	local ok, signal = pcall(o.GetPropertyChangedSignal, o, prop)
	if ok then
		h.con = signal:Connect(function()
			local v = o[prop]
			if v ~= off then
				h.want = v
				h.sets += 1
				o[prop] = off
			end
		end)
	end
end

local function inCamera(o: Instance?): boolean
	return o ~= nil and o:IsDescendantOf(workspace.CurrentCamera)
end

-- a sign that floats: words, or drawn over everything. (A lamp's glow and a headlight's glare are a picture only.)
local function floating(g: any)
	if g.Name == "LampHalo" or g.Name == "LampGlare" or Tags:HasTag(g, "LampHalo") or Tags:HasTag(g, "NightGold") then
		return
	end
	if g.AlwaysOnTop or g:FindFirstChildWhichIsA("TextLabel", true) or g:FindFirstChildWhichIsA("TextButton", true) then
		hold(g, "Enabled", false, "floating words")
	end
end
local function words(t: Instance)
	local g = t:FindFirstAncestorWhichIsA("BillboardGui")
	if g then
		floating(g)
	end
end

-- the game's own markers in the world (see-through on this screen only: the scripts go on writing Transparency)
local function marker(o: Instance)
	local up = o.Parent
	if not up then
		return
	end
	local activity = up.Name == "Activities" and up.Parent == workspace and o.Name ~= "LegendsChip" and o.Name ~= "Face" -- (the gold chips stay) the drop column, race and dispatch rings, checkpoints
	local job = o.Name == "JobTarget" and up == workspace
	local light = o.Name == "Waypoint" and inCamera(o)
	local loot = (o.Name == "Marker" or o.Name == "Beam") and up:GetAttribute("Dropoff") == true
	if activity or job or light or loot then
		hold(o, "LocalTransparencyModifier", 1, "markers")
	end
end

local WORLD: { [string]: (any) -> () } = {
	BillboardGui = floating,
	TextLabel = words,
	TextButton = words,
	Part = marker,
	MeshPart = marker,
	Highlight = function(o)
		hold(o, "Enabled", false, "outlines")
	end,
	Beam = function(o)
		if o.Name == "CashLane" then
			hold(o, "LocalTransparencyModifier", 1, "markers")
		end
	end,
}
local function screen(o: any)
	hold(o, "Enabled", false, "screens")
end
local SCREENS: { [string]: (any) -> () } = {
	ScreenGui = screen,
	BillboardGui = screen,
	SurfaceGui = function(o)
		if o.Name == "Glass" or o.Name == "Sheet" or inCamera(o.Adornee) then -- a window on the turned glass; never a car's dials
			screen(o)
		end
	end,
	Highlight = WORLD.Highlight,
}

local function watch(root: Instance, what: { [string]: (any) -> () })
	table.insert(conns, root.DescendantAdded:Connect(function(o)
		local f = what[o.ClassName]
		if f then
			f(o)
		end
	end))
	for i, o in root:GetDescendants() do
		local f = what[o.ClassName]
		if f and o.Parent then
			f(o)
		end
		if i % 20000 == 0 then
			task.wait()
		end
	end
end

function INV.say(): string
	local groups: { [string]: any } = {}
	for o, h in held do
		local g = groups[h.group] or { n = 0, names = {} }
		groups[h.group] = g
		g.n += 1
		local clear = h.group == "markers" and o:IsA("BasePart") and o.Transparency >= 1 -- (the game itself has it out of sight)
		if h.want ~= h.off and not clear then -- (it would be seen now)
			g.names[o.Name] = (g.names[o.Name] or 0) + 1
		end
	end
	local out = {}
	for name, g in groups do
		local list = {}
		for k, n in g.names do
			table.insert(list, if n > 1 then k .. " x" .. n else k)
		end
		table.sort(list)
		table.insert(out, string.format("%s: %d, of these on now: %s", name, g.n, if #list > 0 then string.sub(table.concat(list, ", "), 1, 500) else "none"))
	end
	table.sort(out)
	return table.concat(out, "\n")
end

function INV.left(): string
	local n, list = 0, {}
	for _, root in { workspace, me.PlayerGui } :: { Instance } do
		for _, o in root:GetDescendants() do
			if o:IsA("BillboardGui") and o.Enabled and (o.AlwaysOnTop or o:FindFirstChildWhichIsA("TextLabel", true) ~= nil) or o:IsA("ScreenGui") and o.Enabled then
				n += 1
				if n <= 10 then
					table.insert(list, o:GetFullName())
				end
			end
		end
	end
	return n .. " left " .. table.concat(list, "; ")
end

function INV.show(): string
	for _, c in conns do
		c:Disconnect()
	end
	table.clear(conns)
	local n, ask = 0, {}
	for o, h in held do
		if h.con then
			h.con:Disconnect()
		end
		n += 1
		pcall(function()
			o[h.prop] = h.want
		end)
		-- (off before, turned on by the game while hidden: if the game turned it off again, that could not be seen)
		if h.group == "screens" and h.was == h.off and h.want ~= h.off then
			table.insert(ask, o.Name)
		end
	end
	table.clear(held)
	if _G.INV == INV then
		_G.INV = nil
	end
	return n .. " back" .. (if #ask > 0 then ". Opened while hidden, look at them: " .. table.concat(ask, ", ") else "")
end

hold(Prompts, "Enabled", false, "prompts")
watch(me:WaitForChild("PlayerGui"), SCREENS)
watch(workspace, WORLD)
return "hidden\n" .. INV.say() .. "\n" .. INV.left()
