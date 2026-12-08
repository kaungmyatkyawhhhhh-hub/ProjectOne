-- (9 Dec, slot 12) GoTrain drew over every window while on a machine (DisplayOrder 30 > modals 24-29).
-- Applied in Studio (Edit) to StarterPlayerScripts.ProgressClient. Run in Edit; asserts its anchor.
local s = game.StarterPlayer.StarterPlayerScripts.ProgressClient
local src = s.Source
local old = "\ttrainGui.DisplayOrder = if currentMachine then 30 else 5\nend\n"
local a, b = src:find(old, 1, true)
assert(a and not src:find(old, b, true), "anchor")
local new = "\t-- (9 Dec, slot 12) on a machine it sits above the machine HUD (30), but never over an open window (Store, Pass,\n\t-- Trainers draw at 24-29): while Kit.ModalOpen() it drops back under them (also checked every frame below)\n\ttrainGui.DisplayOrder = if currentMachine and not Kit.ModalOpen() then 30 else 5\nend\ngame:GetService(\"RunService\").Heartbeat:Connect(function()\n\tif trainGui.DisplayOrder ~= 5 and Kit.ModalOpen() then trainGui.DisplayOrder = 5 end\nend)\n"
s.Source = src:sub(1, a - 1) .. new .. src:sub(b + 1)
