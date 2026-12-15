-- Chrome bars, 15 Dec 2026 (v4052). RECORD + UNDO. Run in the Edit command bar.
-- Owner: "make the bars look like silvers gym chrome bars". What shipped:
--  * GYM BAR template ReplicatedStorage.GymAssets.BarMeshes.T1 (PlateClient draws it on every barbell in Play):
--    SurfaceAppearance ColorMap = baked chrome bands (88629459032697, build_chrome_bands.py), MetalnessMap = "" (dielectric!),
--    RoughnessMap 0.20 polish (114993711536892) / 0.32 knurl (130285941375795), tints: shaft/collar B8C3D4, sleeve/end cap C6D0E0,
--    knurl 9CA6B6, seams (Joint, EndCapRing, bushings) 34373C. Old values in PreChromeC/M/R/Tint attributes on each SA.
--  * 50 plain "Bar" Parts in Gym/ProGym (barbells, pull-up, dips, leg-raise, hip thrust, cable handles) swapped for clones of
--    T1.Shaft (MeshPart, same name/size/CFrame/attributes, ChromeSwap15Dec = old path). Old Parts in ServerStorage.Backup_ChromeBars15Dec.
--  * GA_Chrome rack/bench pieces (Chrome, Horn, Handle, Head, Load; not lockers, not DB_ handles, not decor) -> GA_ChromeGloss
--    (Metal base, metalness 0.35, roughness 0.20) colour 464B53. Old in PreChromeMV / PreChromeColor.
-- Why not metalness 1: Roblox metal mirrors the hazy sky indoors, so it renders flat cream-white ("glowing tube") at any tint.
local MODE = "UNDO"
if MODE ~= "UNDO" then return "record only" end
for _, p in ipairs(game.ReplicatedStorage.GymAssets.BarMeshes.T1:GetChildren()) do
	local sa = p:FindFirstChildWhichIsA("SurfaceAppearance")
	if sa and sa:GetAttribute("PreChromeR") then
		sa.ColorMap, sa.MetalnessMap, sa.RoughnessMap = sa:GetAttribute("PreChromeC"), sa:GetAttribute("PreChromeM"), sa:GetAttribute("PreChromeR")
		sa.Color, p.Color = sa:GetAttribute("PreChromeTint"), p:GetAttribute("PreChromeColor")
	end
end
for _, r in ipairs({ workspace.Gym, workspace.ProGym }) do
	for _, p in ipairs(r:GetDescendants()) do
		if p:IsA("BasePart") and p:GetAttribute("PreChromeMV") then p.MaterialVariant = p:GetAttribute("PreChromeMV"); p.Color = p:GetAttribute("PreChromeColor") end
	end
end
for _, old in ipairs(game.ServerStorage.Backup_ChromeBars15Dec:GetChildren()) do
	local par = old:GetAttribute("SwapParent")
	for _, m in ipairs(game:GetDescendants()) do
		if m:IsA("MeshPart") and m.Name == "Bar" and m:GetAttribute("ChromeSwap15Dec") == par .. ".Bar" and (m.Position - old.Position).Magnitude < 0.01 then
			old.Parent = m.Parent; m:Destroy(); break
		end
	end
end
return "undone"
