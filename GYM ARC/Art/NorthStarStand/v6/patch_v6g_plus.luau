-- v6g (8 Dec, founder): header reads AURA + GAUNTLETS = NORTH STAR PACK. Applied in Studio Edit, saved v3125.
-- The two small header tiles are hidden; one big kit "+" sits between the boards, above the mannequin's head.
-- NOTE: Roblox caps TextSize at 100 (a "+" glyph at 100 is only ~0.45 stud on this 100 px/stud canvas), so the size comes from a UIScale.
local pack = workspace.Gym.NorthStarStandV6.Header.HeaderPanel.HeaderGui.Pack
local plus = pack:FindFirstChild("Plus") or pack.Tiles.Plus
plus.Parent = pack
pack.Tiles.Visible = false
plus.AnchorPoint = Vector2.new(0.5, 0.5)
plus.Position = UDim2.fromOffset(485, 200) -- canvas x 485 = world x ~14.65 (between the boards), y 200 = world y ~9.2 (above the head + hat)
plus.Size = UDim2.fromOffset(80, 80)
plus.TextScaled = false
plus.TextSize = 100
plus.TextColor3 = Color3.fromHex("FF1F35") -- StandV6Client recolours it to the drop's neon
plus.UIStroke.Color = Color3.fromHex("14060A")
plus.UIStroke.Thickness = 2.5
local u = plus:FindFirstChild("UIScale") or Instance.new("UIScale")
u.Scale = 2.6 -- ~1.2 stud glyph
u.Parent = plus

-- v6g+ (founder): title margin. The header floats 4.5 studs in front of the black board, so from the front camera the title's left end met the board edge.
local title = pack.Title
title.TextSize = 72 -- was 84 (text 716 -> 615 px)
title.Size = UDim2.fromOffset(700, 90)
title.Position = UDim2.fromOffset(485, 6) -- centred on the "+"
