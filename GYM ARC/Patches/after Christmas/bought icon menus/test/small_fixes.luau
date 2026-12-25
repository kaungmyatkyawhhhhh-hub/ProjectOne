-- SMALL FIXES check, part 2 (Client, within 1 s of part 1). Must FAIL before patch 16 / with SmallFixes off
local gui = game.Players.LocalPlayer.PlayerGui
local out, bad = {}, 0
local function say(ok, text) if not ok then bad += 1 end table.insert(out, (if ok then "PASS " else "FAIL ") .. text) end
local seen
for _ = 1, 40 do
	task.wait(0.1)
	local band = gui:FindFirstChild("Notifications") and gui.Notifications:FindFirstChild("Band", true)
	if band and band.Visible and string.find(band.Text.Text, "VIP") then seen = band.Text.Text break end
end
say(seen ~= nil, "VIP gift message: " .. tostring(seen))
local bus for _, d in game:GetDescendants() do if d.Name == "OpenArmLadder" and d:IsA("BindableEvent") then bus = d end end
bus:Fire()
task.wait(2)
local wrestle for _, d in gui:GetDescendants() do if d.Name == "Wrestle" and d:IsA("GuiButton") and d.AbsoluteSize.X > 30 then wrestle = d end end
local word if wrestle then for _, d in wrestle:GetDescendants() do if d:IsA("TextLabel") and d.Text ~= "" then word = d.Text end end if wrestle.Text ~= "" then word = wrestle.Text end end
say(word ~= nil and not string.find(string.lower(word), "^wrestle"), "ladder, nobody at a table: the button says " .. tostring(word))
return (if bad == 0 then "ALL PASS\n" else bad .. " FAIL\n") .. table.concat(out, "\n")
