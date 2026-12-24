-- Does every changed aura wear its layers, through the game's own AuraClient? Play, CLIENT, after the title, FreshPlayer ON.
-- v4902: fails (there is no PackAura). v4904: 11 x PASS, the other four 0 layers, nothing left when it comes off.
local p = game.Players.LocalPlayer
local A = require(game.ReplicatedStorage.Shared.VFX.PackAura)
local low = require(game.ReplicatedStorage.Shared.LowEnd).IsLowEnd()
local function worn() local l, r = 0, 0 for _, b in workspace.AuraLocal:GetChildren() do if b.Name == "PackAura" then for _, e in b:GetChildren() do if e:IsA("ParticleEmitter") then l += 1 r += e.Rate end end end end return l, r end
for _, k in { "ember", "frost", "storm", "toxic", "shadow", "golden", "forged", "gemstone", "elemental", "living_legend", "diamond_star", "north_star", "blizzard", "fairy_lights", "candy_cane" } do
	p:SetAttribute("AuraPreview", k) task.wait(1.2)
	local want, full = A.Looks[k] or {}, 0
	for _, x in want do full += x[2] end
	local l, r = worn()
	print(if l == #want and math.abs(r - full * (if low then 0.5 else 1)) < 0.1 then "PASS" else "FAIL", k, l, r)
end
p:SetAttribute("AuraPreview", nil) task.wait(1)
print(if worn() == 0 then "PASS" else "FAIL", "off")
