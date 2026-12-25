-- lune run test/outgoing <copies WITHOUT the patch>: what the version that goes out now sends
local W = require("./world")(require("@lune/process").args[1])
W.RS:SetAttribute("LiveConfigReady", true)
local PD, An, On = W.req(W.Server.PlayerData), W.req(W.Server.Analytics), W.req(W.Config.Onboarding)
PD.Start() PD.Loaded:Connect(function(p) An.Joined(p, PD.Get(p)) end)
local function show(what) print("-- " .. what) for _, e in W.log do if e[1] == "LogOnboardingFunnelStepEvent" then print("   onboarding   " .. e[3]) elseif e[1] == "LogFunnelStepEvent" and e[2] == "FirstSession" then print("   FirstSession " .. e[5]) end end table.clear(W.log) end
local p = W.join(1) W.players.PlayerAdded:Fire(p) table.clear(W.log)
for i = 1, 14 do W.tick(5) end
show("stands still for 70 s, 0 reps")
local q = W.join(2) W.players.PlayerAdded:Fire(q) table.clear(W.log)
local step = 1
local function to(n) if PD.SetTutorialStep(q, n) then An.TutorialStep(q, n, false) print("   (tutorial step " .. On.Steps[n].id .. " starts)") step = n end end
for _ = 1, 4 do to(On.NextStep(step, 0)) end
show("bench tutorial, then the first bar")
W.clock += 1 PD.Get(q).growthSpurts = 1 An.GrowthSpurt(q, PD.Get(q))
show("grows within 5 s of the bar being full")
