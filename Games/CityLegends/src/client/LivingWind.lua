--[[
	LivingWind (26 Dec 2026), item "wind" of LivingMap: the wind you can see. LivingMap makes one gust value that runs down
	the street; here the nearest trees and palms lean with it, round their foot and under one degree, and the nearest wires
	swing. Workspace.GlobalWind follows, so clouds move with the same wind.
	Each tree keeps its exact old place and is put back there when it is no longer one of the nearest.
	MEASURE FIRST (alive.json): nobody knows yet if a moved tree still shares its draw call, or what its shadow costs.
	Off with the phone's Reduced Motion.
]]

local GuiService = game:GetService("GuiService")
local Workspace = game:GetService("Workspace")

local Wind = { id = "wind", ready = false }

local TREES, TREES_LOW = 12, 3
local WIRES = 8 -- (weak phones: none)
local RANGE = 120
local CALM, GUST = math.rad(0.25), math.rad(0.55) -- lean: both together stay under one degree
local NEAR, FAST_STEP, SLOW_STEP = 50, 1 / 30, 1 / 10 -- s between two moves of a tree, near and further off
local SWING = 0.04 -- of a wire's own curve
local PULL_SPEED = 60 -- studs/s: your car pulls at the wires over it

local axis = Vector3.xAxis
local trees: { [any]: any } = {} -- LivingMap's entry -> when it moves next
local wires: { [any]: boolean } = {}
local wantTrees, wantWires = {}, {}
local listT, wireT, windT, pull = 0, 0, 0, 0
local oldWind: Vector3? = nil
local shownWind = Vector3.zero

function Wind.start(L: any): boolean
	axis = Vector3.yAxis:Cross(L.wind)
	return true
end

local function still(w: any)
	if w.beam.Parent then
		w.beam.CurveSize0, w.beam.CurveSize1 = w.c0, w.c1
	end
	wires[w] = nil
end
local function upright(L: any, t: any)
	if t.q.Parent and not t.q:GetAttribute("Knocked") then -- (client/Knock has it: it falls or lies)
		L.put(t.q, t.cf)
	end
	trees[t] = nil
end

local function choose(L: any)
	table.clear(wantTrees)
	table.clear(wantWires)
	local left = if L.low then TREES_LOW else TREES
	for _, t in L.trees do
		if left == 0 or t.d > RANGE then
			break
		end
		if t.q.Parent and (t.d < 25 or L.flat(t.foot - L.eye):Dot(L.look) > 0) then
			wantTrees[t] = true
			left -= 1
		end
	end
	left = if L.low then 0 else WIRES
	for _, w in L.wires do
		if left == 0 or w.d > RANGE then
			break
		end
		if w.beam.Parent and w ~= L.perch and L.flat(w.at - L.eye):Dot(L.look) > 0 then
			wantWires[w] = true
			left -= 1
		end
	end
	for t in trees do
		if not wantTrees[t] then
			upright(L, t)
		end
	end
	for t in wantTrees do
		trees[t] = trees[t] or 0
	end
	for w in wires do
		if not wantWires[w] then
			still(w)
		end
	end
	for w in wantWires do
		wires[w] = true
	end
end

function Wind.step(L: any, dt: number)
	if GuiService.ReducedMotionEnabled then
		Wind.reset(L)
		return
	end
	local now = L.now
	if now >= windT then
		windT = now + 0.5
		oldWind = oldWind or Workspace.GlobalWind
		local w = L.wind * (3 + 13 * L.gust)
		if (w - shownWind).Magnitude > 0.5 then
			shownWind = w
			Workspace.GlobalWind = w
		end
	end
	if now >= listT then
		listT = now + 0.5
		choose(L)
	end
	for t, at in trees do
		if now >= at then
			trees[t] = now + (if t.d < NEAR then FAST_STEP else SLOW_STEP)
			if t.q.Parent and not t.q:GetAttribute("Knocked") then
				local g = L.gustAt(t.foot)
				local a = CALM * math.sin(now * 1.1 + t.phase) + GUST * g * (0.8 + 0.2 * math.sin(now * 2.6 + t.phase))
				L.move(t.q, CFrame.new(t.foot) * CFrame.fromAxisAngle(axis, a) * (t.cf - t.foot))
			end
		end
	end
	if now >= wireT then
		wireT = now + 0.1
		pull = math.max(pull - 0.07, if L.driving and L.speed > PULL_SPEED then 1 else 0)
		for w in wires do
			if w.beam.Parent then
				local g = L.gustAt(w.at)
				if pull > g and L.flat(w.at - L.pos).Magnitude < 25 then
					g = pull
				end
				local k = 1 + SWING * (0.2 + 0.8 * g) * math.sin(now * 1.9 + w.phase)
				w.beam.CurveSize0, w.beam.CurveSize1 = w.c0 * k, w.c1 * k
			end
		end
	end
end

function Wind.reset(L: any)
	for t in trees do
		upright(L, t)
	end
	for w in wires do
		still(w)
	end
	listT = 0
	if oldWind then
		Workspace.GlobalWind = oldWind
		oldWind, shownWind = nil, Vector3.zero
	end
end

function Wind.stats(): any
	local n, m = 0, 0
	for _ in trees do
		n += 1
	end
	for _ in wires do
		m += 1
	end
	return { trees = n, wires = m }
end

return Wind
