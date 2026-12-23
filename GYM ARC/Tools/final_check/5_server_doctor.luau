-- SERVER, first thing in every Play: from here any server script error is a FAIL.
local D = require(game.ServerStorage.Tools.GymArcDoctor)
D.Watch()
return "watching | FreshPlayer " .. tostring(workspace:GetAttribute("FreshPlayer"))
-- later, server:  return (D.Run({}))          every group that needs no set-up. D.PaidBoosts(true) is money-system's, not mine.
-- client:         return (require(game.ReplicatedStorage.Tools.GymArcDoctorClient).Run({ failsOnly = true }))
-- on a machine:   Run({ only = { "grips", "ui", "stamina" }, failsOnly = true })
-- clothes:        Run({ only = { "outfit" } })
