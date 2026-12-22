--!strict
-- BodySkin (vfx-lead, 23 Dec 2026): Inferno / Frostbite / Black Marble as real materials on arms, hands, lower legs and feet.
-- The person stays a person: head, chest, clothes and the top of the shoulder keep their own look (the colour map is see-through
-- there: AlphaMode Overlay shows the part's own skin colour). Client only. Behind Config.Body.BodySkins; anything missing = false,
-- and the caller goes on with today's skin.
-- Kit (built by install_kit.luau): ReplicatedStorage.BodySkinKit
--   Skins.<Alter id>.{UpperArm, LowerArm, LowerLeg, Stock} = SurfaceAppearance; StockBare.<R15 part> = the exact stock shapes with a clean layout
-- Growth stages 1-25: one sheet per limb fits every stage (the bodies share one layout). Stage 0, and hands + feet at every stage: "Stock".
local RS = game:GetService("ReplicatedStorage")
local BodySkin = {}
local LIMBS = { UpperArm = true, LowerArm = true, LowerLeg = true }
local ENDS = { Hand = true, Foot = true }

-- which sheet a part wears, and whether it needs the stock shape with the clean layout; nil = leave the part alone
function BodySkin.Plan(part: string, stage: number, covered: boolean): (string?, boolean)
	local n = part:gsub("^Left", ""):gsub("^Right", "")
	if covered then return nil, false end -- (a sleeve or long trousers stay on: the material comes out from under them)
	if ENDS[n] then return "Stock", true end
	if LIMBS[n] then
		if stage < 1 then return "Stock", true end
		return n, false
	end
	return nil, false
end

function BodySkin.For(alter: any): Instance?
	local kit = type(alter) == "string" and RS:FindFirstChild("BodySkinKit")
	local on = kit and require(RS.Shared.Config.Body).BodySkins == true
	local skin = on and (kit :: Instance).Skins:FindFirstChild(alter)
	return if skin and skin:FindFirstChild("Stock") then skin else nil
end

-- meshes first: buildPieces calls this for the mesh a part should wear (nil = its own choice)
function BodySkin.Mesh(part: string, stage: number, covered: boolean): MeshPart?
	local _, stock = BodySkin.Plan(part, stage, covered)
	local kit = stock and RS:FindFirstChild("BodySkinKit")
	return kit and kit.StockBare:FindFirstChild(part) :: MeshPart?
end

-- then the surface: true = this part is dressed
function BodySkin.Dress(skin: Instance, piece: BasePart, stage: number, covered: boolean): boolean
	local sheet = BodySkin.Plan(piece.Name, stage, covered)
	local src = sheet and skin:FindFirstChild(sheet)
	if not src then return false end
	for _, old in piece:GetChildren() do
		if old:IsA("SurfaceAppearance") then old:Destroy() end
	end
	local sa = src:Clone()
	sa.Name = "BodySkin"
	sa.Parent = piece
	return true
end
return BodySkin
