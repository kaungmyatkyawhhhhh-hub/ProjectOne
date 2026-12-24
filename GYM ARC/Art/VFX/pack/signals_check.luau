-- Does each burst play ONCE at its moment and leave nothing behind? Run in Play after the title, FreshPlayer ON.
-- v4890: 0 bursts (FAIL). v4894: MoneyCollect, Upgrade, Collect, ElectricShock once each (PASS).
-- 1) CLIENT (first): watch the world
_G.log = {}
workspace.ChildAdded:Connect(function(c)
	if c.Name ~= "PackBurst" then return end
	task.wait()
	local me, t0 = {}, os.clock()
	for _, e in c:GetDescendants() do if e:IsA("ParticleEmitter") then me.first = me.first or e.Texture:match("%d+") end end
	table.insert(_G.log, me)
	c.Destroying:Once(function() me.gone = os.clock() - t0 end)
end)
--[[ 2) SERVER: the game's own remotes, to the test player only
local p = game.Players:GetPlayers()[1] local R = game.ReplicatedStorage.Remotes
R.DataChanged:FireClient(p, { "onboarding", "tutorialStep" }, 100) task.wait(2)          -- tutorial over, on this screen only
R.DataChanged:FireClient(p, { "coins" }, 1000) task.wait(1)
R.DataChanged:FireClient(p, { "coins" }, 1010) task.wait(3)                                -- +10: nothing
R.DataChanged:FireClient(p, { "coins" }, 1510) task.wait(4)                                -- 14221318481 MoneyCollect
R.RepResult:FireClient(p, { levels = { UpperChest = 2 }, coins = 0, seq = -1 }) task.wait(4) -- 14164156363 Upgrade
R.RepResult:FireClient(p, { levels = { UpperChest = 3 }, coins = 0, seq = -1 }) task.wait(4) -- within 30 s: nothing
R.PlayerEvent:FireClient(p, "GiftReceived", {}) task.wait(4)                               -- 120290933969332 Collect
R.RepResult:FireClient(p, { levels = {}, coins = 0, pr = "135 lb", seq = -1 }) task.wait(4)  -- 14582813693 ElectricShock
   (A real gift of coins during the test, such as the playtime gift, adds its own MoneyCollect.)
   3) CLIENT: for _, l in _G.log do print(l.first, l.gone) end print(workspace:FindFirstChild("PackBurst")) -- every gone is a number, last is nil
]]
