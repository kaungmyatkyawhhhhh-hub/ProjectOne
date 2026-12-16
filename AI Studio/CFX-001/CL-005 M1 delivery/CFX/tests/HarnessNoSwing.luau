-- Same simulation as Harness, with the crane's swing switched off, to test AT29.
-- Implemented by wrapping Crane.new so the Harness code is not duplicated.
local Crane = require("../src/client/Core/Crane")
local Harness = require("./Harness")

local NoSwing = {}

function NoSwing.run(config, log, frames: number)
	local original = Crane.new
	Crane.new = function(c)
		local crane = original(c)
		crane:setSwingEnabled(false)
		return crane
	end
	local ok, result = pcall(Harness.run, config, log, frames)
	Crane.new = original
	assert(ok, result)
	return result
end

return NoSwing
