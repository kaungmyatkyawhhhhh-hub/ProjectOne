-- In Play (Client): does an event storm make Roblox lose tag signals? Makes the same kind of storm as MachineHud line 515 (a
-- label whose TextBounds handlers change its size again, two handlers = it doubles) and tags 76 empty folders while it runs.
-- Lost signals support the guess. All heard does NOT disprove it (real machines arrive by streaming). Touches no machine. Every handler stops after 5000 calls, so it always ends.
local CS, LS = game:GetService("CollectionService"), game:GetService("LogService")
local TAG, N = "ZZ_StormTest", 76
local heard, calls, warned = {}, 0, 0
local box = Instance.new("Folder") box.Name = "ZZ_Storm" box.Parent = workspace
local gui = Instance.new("ScreenGui") gui.Name = "ZZ_Storm" gui.Parent = game.Players.LocalPlayer.PlayerGui
local label = Instance.new("TextLabel") label.Text = "45 LB" label.TextSize = 20 label.Size = UDim2.fromOffset(200, 40) label.Parent = gui
local conns = { CS:GetInstanceAddedSignal(TAG):Connect(function(f) heard[f] = true end),
	LS.MessageOut:Connect(function(m) if string.find(m, "deferred event growth", 1, true) then warned += 1 end end) }
for _ = 1, 2 do
	table.insert(conns, label:GetPropertyChangedSignal("TextSize"):Connect(function()
		calls += 1
		if calls < 5000 then label.TextSize = if label.TextSize == 20 then 21 else 20 end
	end))
end
local function add() local f = Instance.new("Folder") f.Parent = box CS:AddTag(f, TAG) return f end
label.TextSize = 21
for i = 1, N do add() if i % 19 == 0 then task.wait() calls = math.min(calls, 100) label.TextSize += 1 end end
task.wait(2)
local got, there = 0, #CS:GetTagged(TAG)
for _ in heard do got += 1 end
for _, c in conns do c:Disconnect() end
box:Destroy() gui:Destroy()
if warned == 0 then return "no storm was made (" .. calls .. " calls, 0 warnings): this run says nothing" end
return ("storm: %d handler calls, %d warnings | %d of %d signals heard, %d tagged"):format(calls, warned, got, N, there)
