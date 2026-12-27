-- Client, in Play with FreshPlayer ON. Same probe before and after the patch. About 25 s.
local p = game.Players.LocalPlayer
local cam = workspace.CurrentCamera
local U = require(game.ReplicatedStorage.Shared.UI.UIBus)
local function waitFor(s, f) local t = os.clock() while os.clock() - t < s do if f() then return true end task.wait(0.1) end return false end
if p:GetAttribute("MenuPlayed") ~= true then
	waitFor(15, function() return p:GetAttribute("AutoPlay") ~= nil end) task.wait(1)
	if p:GetAttribute("MenuPlayed") ~= true then p:SetAttribute("PlayPressed", true) end
	waitFor(9, function() return p:GetAttribute("MenuPlayed") == true end)
end
waitFor(12, function() return cam.CameraType == Enum.CameraType.Custom end) task.wait(2)
local ch = p.Character
local root, head = ch.HumanoidRootPart, ch.Head
local trainer
waitFor(6, function() local f = workspace:FindFirstChild("LocalTrainers") trainer = f and f:FindFirstChildOfClass("Model") return trainer ~= nil end)
local out = { "camera " .. cam.CameraType.Name }
if trainer then
	local t, h = trainer.UpperTorso.Color, trainer.Head.Color
	table.insert(out, "trainer trunk " .. t:ToHex() .. " skin " .. h:ToHex() .. (if t == h then "  -> SKIN under the shirt" else "  -> cloth"))
end
task.wait(1.5)
local start = trainer and trainer.HumanoidRootPart.Position
local far, plateOff, plateAll, npcOff, npcAll, neckMax, who = 0, 0, 0, 0, 0, 0, {}
local still = root.Position
for i = 0, 31 do
	local a = i / 16 * math.pi * 2
	local at = root.Position + Vector3.new(0, 1.5, 0)
	cam.CFrame = CFrame.lookAt(at + Vector3.new(math.cos(a) * 12, 4, math.sin(a) * 12), at)
	for _ = 1, 4 do
		task.wait(0.12)
		if trainer and trainer.Parent then far = math.max(far, ((trainer.HumanoidRootPart.Position - start) * Vector3.new(1, 0, 1)).Magnitude) end
		local plate = ch.Head:FindFirstChild("Nameplate")
		if plate then plateAll += 1 if not plate.Enabled or plate.MaxDistance < 1 then plateOff += 1 end end
		for _, m in workspace.NPCs:GetChildren() do
			local h = m:FindFirstChild("Head") local tag = h and h:FindFirstChild("NameTag")
			if tag and (h.Position - cam.CFrame.Position).Magnitude < 25 and not m:GetAttribute("HiddenHere") then
				npcAll += 1 if not tag.Enabled or tag.MaxDistance < 1 then npcOff += 1 who[m.Name] = (who[m.Name] or 0) + 1 end
			end
		end
		local n = ch.Head:FindFirstChild("Neck")
		if n then local _, ang = n.Transform:ToAxisAngle() neckMax = math.max(neckMax, math.deg(ang)) end
	end
end
table.insert(out, string.format("you moved %.2f; trainer walked %.1f studs while only the camera turned", (root.Position - still).Magnitude, far))
table.insert(out, string.format("your plate hidden %d of %d looks; NPC tags within 25 studs hidden %d of %d", plateOff, plateAll, npcOff, npcAll))
for k, v in who do table.insert(out, "   " .. k .. " " .. v) end
table.insert(out, string.format("neck turned at most %.0f degrees", neckMax))
return table.concat(out, "\n")
