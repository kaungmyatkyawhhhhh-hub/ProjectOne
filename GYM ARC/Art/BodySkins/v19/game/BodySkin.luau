--!strict
-- BodySkin (vfx-lead, 23 Dec 2026): Inferno / Frostbite / Black Marble as real materials on arms, hands and feet.
-- The person stays a person: head, chest, clothes and the top of the shoulder keep their own look (the colour map is see-through
-- there: AlphaMode Overlay shows the part's own skin colour). Client only. One switch per skin: attribute On = true on
-- BodySkinKit.Skins.<Alter id>; off or anything missing = nil, and the game goes on with today's skin.
-- (25 Dec, body v19) the clothes stay on (dark outfit, long pants): arms, hands and feet show it. No LowerLeg sheet any more.
-- Kit (built by install_kit.luau): ReplicatedStorage.BodySkinKit
--   Skins.<Alter id>.{UpperArm, LowerArm, StockRightArm, StockLeftArm, StockRightFoot, StockLeftFoot} = SurfaceAppearance
-- Hands + feet always wear the game's own stock shapes, BodyStagesR15.GS0.<R15 part> (the Stock sheets are painted for their layout, left and right differ).
-- Growth stages 1-25: one sheet per limb fits every stage (the bodies share one layout). Stage 0, and hands + feet at every stage: the Stock sheets.
local RS = game:GetService("ReplicatedStorage")
local BodySkin = {}
local LIMBS = { UpperArm = true, LowerArm = true } -- (shins: under the long pants, no sheet and no shape)
local ENDS = { Hand = true, Foot = true }

-- which sheet a part wears, and whether it needs the stock shape; nil = leave the part alone
function BodySkin.Plan(part: string, stage: number, covered: boolean): (string?, boolean)
	local n = part:gsub("^Left", ""):gsub("^Right", "")
	local side = if part:sub(1, 4) == "Left" then "StockLeft" else "StockRight"
	if ENDS[n] then return side .. (if n == "Foot" then "Foot" else "Arm"), true end -- (always: a player who paid sees the skin even in long sleeves and long trousers)
	if covered then return nil, false end -- (a sleeve or long trousers stay on: the material comes out from under them)
	if LIMBS[n] then
		if stage < 1 then return side .. "Arm", true end
		return n, false
	end
	return nil, false
end

function BodySkin.For(alter: any): Instance?
	local kit = type(alter) == "string" and RS:FindFirstChild("BodySkinKit")
	local skins = kit and (kit :: Instance):FindFirstChild("Skins")
	local skin = skins and skins:FindFirstChild(alter)
	local stages = RS:FindFirstChild("BodyStagesR15") -- (painted for body v19: on the old bodies the arms would smear, so there today's skin stays)
	local new = RS:FindFirstChild("BodyStagesV19")
	if not (stages and stages:GetAttribute("NewBodies") == true and new and new:FindFirstChild("GS25")) then return nil end
	return if skin and skin:GetAttribute("On") == true and #skin:GetChildren() >= 6 and stages:FindFirstChild("GS0") then skin else nil
end

local function stockShape(part: string): MeshPart?
	local stages = RS:FindFirstChild("BodyStagesR15")
	local own = stages and stages:FindFirstChild("GS0")
	return own and own:FindFirstChild(part) :: MeshPart?
end

-- meshes first: buildPieces calls this for the mesh a part should wear (nil = its own choice)
function BodySkin.Mesh(part: string, stage: number, covered: boolean): MeshPart?
	local _, stock = BodySkin.Plan(part, stage, covered)
	return if stock then stockShape(part) else nil
end

-- every stock shape, for buildPieces' preload (a cold mesh freezes the game for a moment)
function BodySkin.Meshes(): { Instance }
	local list: { Instance } = {}
	for _, side in { "Left", "Right" } do
		for _, n in { "UpperArm", "LowerArm", "Hand", "Foot" } do table.insert(list, stockShape(side .. n) :: any) end
	end
	return list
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
	sa:SetAttribute("Skin", skin.Name)
	sa.Parent = piece
	return true
end

-- the last step of a body's pass, after its clothes: only parts that do not wear this skin yet
function BodySkin.DressAll(skin: Instance, character: Model, parts: { string }, stages: { [string]: number }, covered: { [string]: boolean })
	for _, name in parts do
		local piece = character:FindFirstChild(name)
		local has = piece and piece:FindFirstChild("BodySkin")
		if piece and piece:IsA("BasePart") and stages[name] and not (has and has:GetAttribute("Skin") == skin.Name) then
			BodySkin.Dress(skin, piece, stages[name], covered[name] == true)
		end
	end
end
return BodySkin
