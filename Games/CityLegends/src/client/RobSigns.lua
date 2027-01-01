--[[
	RobSigns (client, 1 Jan 2027, owner about the big "OPEN NOW" over the roofs: "thats not like jailbreak and the text is covered by
	stuff too and the building too"): an open robbery near you is the map's own picture (client/MapSigns, MapIcons) with its name once under
	it, on the screen over the place: no tree and no building is ever in front of it.
	  * only the big robberies and the cash truck, at most MOST, only in the middle part of the view: you look at it or drive to it
	  * a green light = open, red and beating = somebody robs it (police players see only those). Closed: nothing, the map says when
	  * fades on the way in and is gone at the door, behind you, inside, with a bag, on a job, under a window or a line of the top
	    (client/TopRow); after CALM seconds it is half as strong
	HeatClient starts it (Config.Robberies.Heat).
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local D = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("HeatData"))
local UI = require(script.Parent:WaitForChild("UI"))
local Pack = require(script.Parent:WaitForChild("PackKit"))
local MapSigns = require(script.Parent:WaitForChild("MapSigns"))
local TopRow = require(script.Parent:WaitForChild("TopRow"))

local RobSigns = {}
local player = Players.LocalPlayer

local MOST = 2
local GONE, FULL = 110, 190 -- studs from the place (flat): nothing, all of it
local GONE_TRUCK, FULL_TRUCK = 60, 110 -- (you drive right behind it)
local SIDE, SOFT = 0.28, 0.07 -- this part of the screen on each side stays free (tiles, map, buttons), and where it begins to fade
local ROOF, FLOOR = 0.2, 0.62 -- of the height: the same
local CALM = 8
local SIZE = if UI.isTouch then 34 else 54

local roofs: { [string]: Vector3 } = {}
for _, s in D.Signs do
	roofs["rob:" .. s.id] = s.pos
end

type Show = { mark: any, name: any, holder: any, sign: any, alpha: number, drawn: number, seen: number }
local shows: { [string]: Show } = {}
local near: { any } = {}

local function num(name: string): number
	return (player:GetAttribute(name) :: number?) or 0
end

function RobSigns.quiet(): boolean
	if UI.firstDrive == true or UI.modalOpen or Pack.isUp() or num("Loot") > 0 then
		return true
	end
	for _, a in { "Guide", "WorkJob", "Lockup", "InTrolley", "InBlackout", "Trapped", "Hooked" } do
		if player:GetAttribute(a) ~= nil then
			return true
		end
	end
	return false
end

-- twice a second: which ones
local function look()
	local eye = workspace.CurrentCamera.CFrame.Position
	local cop = player:GetAttribute("Officer") ~= nil
	local list = {}
	if not RobSigns.quiet() then
		for _, s in MapSigns.list() do
			if s.kind ~= "atm" and (s.rob == "busy" or s.rob == "open" and not cop) then
				local d = Vector3.new(s.at.X - eye.X, 0, s.at.Z - eye.Z).Magnitude
				if d < D.SignFar then
					table.insert(list, { s = s, d = d })
				end
			end
		end
	end
	table.sort(list, function(a, b)
		return a.d < b.d
	end)
	near = {}
	for i = 1, math.min(MOST, #list) do
		near[i] = list[i].s
	end
end

local function build(id: string): Show
	local holder = Pack.scaled({ Name = "RobSign", AnchorPoint = Vector2.new(0.5, 1), Size = UDim2.fromOffset(SIZE, SIZE), ZIndex = 1, Visible = false, Parent = UI.screen() })
	local mark = MapSigns.make(holder, SIZE, 1)
	mark.box.Position, mark.box.Visible = UDim2.fromScale(0.5, 0.5), true
	local size = if UI.isTouch then 12 else 20
	local name = Pack.text("", size, size * 0.26, { Name = "Place", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 1), Size = UDim2.fromOffset(SIZE * 6, size * 1.5), ZIndex = 3, Parent = holder })
	local show: Show = { mark = mark, name = name, holder = holder, sign = nil, alpha = 0, drawn = -1, seen = 0 }
	shows[id] = show
	return show
end

-- how strong it is at that place of the screen (0..1 of its width and height)
function RobSigns.strength(x: number, y: number, far: number, truck: boolean): number
	local a, b = if truck then GONE_TRUCK else GONE, if truck then FULL_TRUCK else FULL
	local k = math.clamp((far - a) / (b - a), 0, 1)
	k *= math.clamp((math.min(x, 1 - x) - SIDE) / SOFT, 0, 1)
	return k * math.clamp((FLOOR - y) / SOFT, 0, 1)
end

local function draw(show: Show, a: number)
	if math.abs(a - show.drawn) < 0.02 and not (a == 0 and show.drawn ~= 0) then
		return
	end
	show.drawn = a
	local m = show.mark
	show.holder.Visible = a > 0
	m.sign.ImageTransparency = 1 - a
	m.glow.ImageTransparency = 1 - a * (if show.sign and show.sign.rob == "busy" then 0.75 else 0.5)
	show.name.TextTransparency = 1 - a
	local line = show.name:FindFirstChildOfClass("UIStroke")
	line.Transparency = 1 - a * 0.8
end

local function frame(dt: number)
	local cam = workspace.CurrentCamera
	local view, eye = cam.ViewportSize, cam.CFrame.Position
	local wanted: { [string]: number } = {}
	local placed: { Vector2 } = {}
	for _, s in near do
		local truck = s.live ~= nil
		local at = if truck then s.live() else s.at
		if at then
			local p, _ = cam:WorldToViewportPoint(if truck then at + Vector3.new(0, 11, 0) else roofs[s.id] or at + Vector3.new(0, 40, 0))
			if p.Z > 0 then
				-- (a roof higher than the view: it stays at the top of the free part)
				local x, y = p.X, math.max(p.Y, view.Y * ROOF)
				local show = shows[s.id] or build(s.id)
				local k = RobSigns.strength(x / view.X, y / view.Y, Vector3.new(at.X - eye.X, 0, at.Z - eye.Z).Magnitude, truck)
				local w, h = show.holder.AbsoluteSize.X, show.holder.AbsoluteSize.Y * 1.5
				if TopRow.covers(x - w * 1.5, y - h, w * 3, h + 4) then
					k = 0
				end
				for _, o in placed do
					if math.abs(o.X - x) < w * 3 and math.abs(o.Y - y) < h then
						k = 0 -- (the nearer one stays)
					end
				end
				if k > 0 then
					table.insert(placed, Vector2.new(x, y))
				end
				if show.sign ~= s or show.name:GetAttribute("Says") ~= s.name then
					show.sign = s
					show.name:SetAttribute("Says", s.name)
					show.name.Text = s.name
				end
				show.holder.Position = UDim2.fromOffset(math.floor(x + 0.5), math.floor(y - h / 3 + 0.5))
				wanted[s.id] = k
			end
		end
	end
	for id, show in shows do
		local want = wanted[id] or 0
		show.seen = if want > 0 then show.seen + dt elseif show.alpha <= 0 then 0 else show.seen
		if show.seen > CALM then
			want *= 0.5
		end
		-- (gone at once when its place is behind you: it has nowhere to stand)
		show.alpha = if wanted[id] == nil then 0 else show.alpha + math.clamp(want - show.alpha, -dt * 4, dt * 3)
		if show.alpha > 0 then
			local was = show.mark.key
			MapSigns.paint(show.mark, show.sign, { cop = player:GetAttribute("Officer") ~= nil })
			if show.mark.key ~= was then
				show.drawn = -1 -- (a new picture comes in full strength)
			end
		end
		draw(show, show.alpha)
	end
end

function RobSigns.init()
	task.spawn(function()
		while true do
			task.wait(0.5)
			local ok, err = pcall(look)
			if not ok then
				warn("[CityLegends] RobSigns:", err)
				task.wait(5)
			end
		end
	end)
	RunService.RenderStepped:Connect(function(dt)
		if #near > 0 or next(shows) then
			frame(dt)
		end
	end)
end

return RobSigns
