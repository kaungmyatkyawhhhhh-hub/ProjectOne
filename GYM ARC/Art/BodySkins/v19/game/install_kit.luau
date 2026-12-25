-- run in EDIT on my Studio turn, after the uploads. IDS = kit/ids.json pasted in: IDS[skin][sheet][map] = image id; BARE = the model from StockBare.glb in ServerStorage.
-- Builds ReplicatedStorage.BodySkinKit. Every skin is OFF until its folder has the attribute On = true (one skin at a time: IDS may hold just one). Undo: delete BodySkinKit (the old skins were never touched).
local IDS = nil -- paste
local BARE = game.ServerStorage:FindFirstChild("StockBare")
assert(IDS and BARE, "ids or StockBare missing")
local RS = game.ReplicatedStorage
local GLOW = { Inferno = { 9, Color3.fromRGB(255, 190, 150) }, Frostbite = { 1, Color3.new(1, 1, 1) }, BlackMarble = { 1, Color3.new(1, 1, 1) } } -- start values, tune in Play
local kit = RS:FindFirstChild("BodySkinKit") or Instance.new("Folder") kit.Name = "BodySkinKit" -- (a second skin joins the first)
local skins = kit:FindFirstChild("Skins") or Instance.new("Folder") skins.Name = "Skins" skins.Parent = kit
local uri = function(id) return Content.fromAssetId(id) end
for skin, sheets in IDS do
	assert(not skins:FindFirstChild("Alter_" .. skin), skin .. " is already there")
	local f = Instance.new("Folder") f.Name = "Alter_" .. skin f.Parent = skins
	for _, sheet in { "UpperArm", "LowerArm", "Stock" } do
		local m = assert(sheets[sheet], skin .. " " .. sheet)
		local sa = Instance.new("SurfaceAppearance") sa.Name = sheet
		sa.AlphaMode = Enum.AlphaMode.Overlay -- (own skin colour shows above the broken edge)
		sa.ColorMapContent = uri(assert(m.color)) sa.NormalMapContent = uri(assert(m.normal)) sa.RoughnessMapContent = uri(assert(m.rough))
		if m.metal then sa.MetalnessMapContent = uri(m.metal) end
		if m.glow then sa.EmissiveMaskContent = uri(m.glow) sa.EmissiveStrength = GLOW[skin][1] sa.EmissiveTint = GLOW[skin][2] end
		sa:SetAttribute("Pictures", table.concat({ tostring(m.color), tostring(m.normal), tostring(m.rough), tostring(m.metal or ""), tostring(m.glow or "") }, ",")) -- (SkinReady waits for these)
		sa.Parent = f
	end
end
if kit:FindFirstChild("StockBare") then return "added to the kit" end
local bare = Instance.new("Folder") bare.Name = "StockBare" bare.Parent = kit
for _, side in { "Left", "Right" } do
	for _, n in { "UpperArm", "LowerArm", "Hand", "LowerLeg", "Foot" } do
		local p = assert(BARE:FindFirstChild(side .. n, true), side .. n) :: MeshPart
		p = p:Clone() p.Anchored = true p.CanCollide = false p.Parent = bare
	end
end
kit.Parent = RS
return #kit:GetDescendants() .. " instances"
