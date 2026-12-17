-- Harness: a scripted-input simulation of "carry, steer, drop" built only from
-- the M1 modules (Crane, Ship, Drop). It is TEST CODE, not the Machine (M2):
-- after each landing the crane simply keeps its swing and a new container is
-- treated as hooked immediately, so successive drops can be compared.
local Crane = require("../src/client/Core/Crane")
local Ship = require("../src/client/Core/Ship")
local Drop = require("../src/client/Core/Drop")

local Harness = {}

-- Deterministic input log from an integer seed (no os.time, no math.random).
function Harness.makeLog(seed: number, frames: number, config)
	local state = seed
	local function rnd(): number
		state = (state * 1103515245 + 12345) % 2147483648
		return state / 2147483648
	end
	local g = config.Gantry
	local log = {}
	local frame = 0
	while frame < frames do
		frame += 20 + math.floor(rnd() * 60)
		table.insert(log, { frame = frame, kind = "target", x = g.TravelMinX + rnd() * (g.TravelMaxX - g.TravelMinX) })
		if rnd() < 0.7 then
			frame += 15 + math.floor(rnd() * 90)
			table.insert(log, { frame = frame, kind = "drop" })
		end
	end
	return log
end

-- Returns { drops = {...}, refused = n, topples = n, trolleyX = {...}, theta = {...} }
function Harness.run(config, log, frames: number)
	local crane = Crane.new(config)
	local ship = Ship.new(config)
	local heights = { 0, 0, 0, 0, 0 }
	local out = { drops = {}, refused = 0, topples = 0, trolleyX = {}, theta = {} }
	local drop = nil
	local lockedCol, lockedTier, trolleyColAtDrop, startFrame = nil, nil, nil, 0
	local nextEvent = 1
	local origin = ship.origin
	for frame = 1, frames do
		while log[nextEvent] and log[nextEvent].frame <= frame do
			local e = log[nextEvent]
			nextEvent += 1
			if e.kind == "target" then
				crane:setTarget(e.x)
			elseif e.kind == "drop" and drop == nil then
				local cf = crane:containerCFrame()
				local col = Ship.targetColumn(cf.Position.X - origin.X, config)
				if col == nil or heights[col] >= config.Grid.Tiers then
					out.refused += 1 -- refused: container stays hooked
				else
					lockedCol, lockedTier = col, heights[col] + 1
					trolleyColAtDrop = Ship.targetColumn(crane:state().x - origin.X, config)
					drop = Drop.new(cf, lockedCol, lockedTier, ship)
					startFrame = frame
				end
			end
		end
		crane:step()
		ship:step()
		local st = crane:state()
		out.trolleyX[frame] = st.x
		out.theta[frame] = st.theta
		if drop then
			local cf, done = drop:step()
			if done then
				heights[lockedCol] += 1
				local M = ship:addLanding(lockedCol)
				table.insert(out.drops, {
					frame = frame,
					startFrame = startFrame,
					col = lockedCol,
					tier = lockedTier,
					shifted = (lockedCol ~= trolleyColAtDrop),
					M = M,
					px = cf.Position.X,
					py = cf.Position.Y,
				})
				drop = nil
				if math.abs(M) >= config.Ship.ToppleM then
					out.topples += 1
					ship:reset()
					heights = { 0, 0, 0, 0, 0 }
				end
			end
		end
	end
	return out
end

return Harness
