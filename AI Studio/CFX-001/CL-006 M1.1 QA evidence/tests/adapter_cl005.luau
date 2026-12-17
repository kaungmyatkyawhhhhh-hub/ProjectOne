--!nocheck
-- Adapter binding CL-006's frozen M1 tests to CL-005's M1.1 delivery (read-only evidence copy, manifest-verified).
-- It only maps names: Config field names -> normalised constants K. It adds no behaviour. Public API is used as-is.
-- Written after reading CL-005's source (the tests themselves were frozen before that).
local rbx = require("@lune/roblox")
local process = require("@lune/process")
-- CFX_SRC (relative to this file) lets the mutation run point at an isolated copy; default = the manifest-verified original.
local ROOT = process.env.CFX_SRC
if ROOT == nil or ROOT == "" then ROOT = "../evidence/cl005_m11_delivery_original/CFX/src/" end
return function()
	local Config = require(ROOT .. "shared/Config")
	local Crane = require(ROOT .. "client/Core/Crane")
	local Ship = require(ROOT .. "client/Core/Ship")
	local Drop = require(ROOT .. "client/Core/Drop")
	local c = Config
	local Impl = {
		Config = c, Crane = Crane, Ship = Ship, Drop = Drop,
		origin = rbx.Vector3.new(c.Ship.Origin.X, c.Ship.Origin.Y, c.Ship.Origin.Z),
		K = {
			L_loaded = c.Rope.LLoaded, L_empty = c.Rope.LEmpty, rollPerM_deg = c.Ship.TiltDegPerM, wobbleDeg = c.Ship.WobbleDeg,
			bobAmp = c.Ship.BobAmplitude, pivotX = c.Ship.TiltPivot.X, pivotY = c.Ship.TiltPivot.Y, railY = c.Gantry.TrolleyPivotY,
			colSpacing = c.Grid.ColumnSpacing, tierBase = c.Grid.TierBaseY, tierH = c.Grid.TierStep, springPeriod = c.Ship.SpringPeriod,
			springZeta = c.Ship.DampingRatio, thetaClamp = c.Pendulum.MaxTheta, bobHz = c.Ship.BobHz, wobbleHz = c.Ship.WobbleHz,
		},
	}
	return Impl
end
