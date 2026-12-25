-- lune run test/with_order <order_edits.luau> <patched copies>: onboarding's step order on top of my patch, then the old and the new way through the real ActionService
local fs, luau, process = require("@lune/fs"), require("@lune/luau"), require("@lune/process")
local folder, bad = process.args[2], 0
local function say(ok, text) if not ok then bad += 1 end print((if ok then "PASS " else "FAIL ") .. text) end
for _, e in luau.load(fs.readFile(process.args[1]))() do
	local path = folder .. "/" .. e[1] .. ".luau"
	if not fs.isFile(path) then print("NOTE no copy of " .. e[1]) continue end
	local src = fs.readFile(path):gsub("\r\n", "\n")
	local a, b = src:find(e[2], 1, true)
	local once = a ~= nil and src:find(e[2], b + 1, true) == nil
	say(once, "found once: " .. e[1])
	if once then fs.writeFile(path, src:sub(1, a - 1) .. e[3] .. src:sub(b + 1)) end
end
local World = require("./world")
for _, share in { 100, 0 } do
	local W = World(folder)
	W.RS:SetAttribute("LiveConfigReady", true) W.RS:SetAttribute("Live_FirstMinute_Share", share)
	W.stub.BodyService = setmetatable({}, { __index = function() return function() end end })
	W.stub.TrainerService = { AddFreeRolls = function() end, AddSpotRolls = function() end, Refresh = function() end }
	local PD, On = W.req(W.Server.PlayerData), W.req(W.Config.Onboarding)
	PD.Start() W.req(W.Server.ActionService).Start()
	local p = W.join(5) W.players.PlayerAdded:Fire(p)
	local d = PD.Get(p)
	local fresh = W.req(W.Config.FirstMinute).Fresh(d)
	say(fresh == (share == 100), share .. "%: the switch works with onboarding's NedFirst")
	d.growthSpurts, d.onboarding.tutorialStep = 1, On.FirstGrowthStep
	if fresh then d.onboarding.nedPaid = true end
	local way = {}
	for _ = 1, 6 do
		local at = d.onboarding.tutorialStep
		if at >= On.Done then break end
		W.clock += 2
		local before = d.coins
		W.RS.kids.Remotes.PlayerAction.OnServerEvent:Fire(p, "TutorialStep", On.NextStep(at, 1, fresh))
		local now = d.onboarding.tutorialStep
		table.insert(way, if now >= On.Done then "Done +" .. (d.coins - before) else On.Steps[now].id)
	end
	local got, want = table.concat(way, " > "), if share == 100 then "BeatNed > ShopBar > Done +500" else "ShopBar > BeatNed > Done +750"
	say(got == want, share .. "%: " .. got)
end
if bad > 0 then process.exit(1) end
