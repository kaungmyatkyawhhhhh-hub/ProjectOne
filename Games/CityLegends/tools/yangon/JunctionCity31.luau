--!strict
--[[ JunctionCity31 (Studio, Edit; 31 Dec 2026, owner: "the junction city is soo unrealistic too"). New outside of Junction City:
	hotel tower, office tower, shopping centre with screen and canopy, footbridge, forecourt, back lane.
	Written by tools/yangon/city/jc31_luau.py: change jc31_template.luau, not this file. How to: build/swarm31/junction_city/HANDOVER.md.
	  local W = loadstring(text)()
	  W.go(newModelId, { clad = id, glt = id, glp = id, lit = id, litE = id, site = id, pave = id, leaf = id, led = id, ledE = id, glassR = id })
	  W.check()   what of others still stands in the new ground, and terrain above the paving (both must say 0)
	  W.undo()    everything back       W.done()   throws the old parts away (after the owner's yes) ]]
local CS, IS, SS, RS = game:GetService("CollectionService"), game:GetService("InsertService"), game:GetService("ServerStorage"), game:GetService("ReplicatedStorage")
local V, C = Vector3.new, Color3.fromRGB
local OLD = "JunctionCity31Old"
-- middle and size of every new mesh
local NEW: any = {
	BLK = { {34487.9, 84.535, 43598}, {366.59, 101.07, 231.805} },
	CAN = { {34496.8, 64.125, 43574.9}, {405.832, 3.45, 195.938} },
	FBR = { {34717.5, 46.15, 43443.8}, {93.332, 36.3, 110.418} },
	GLP = { {34555.8, 77.5, 43621.5}, {513.738, 87, 268.008} },
	GLR = { {34717.4, 58.25, 43438.8}, {11.836, 9.5, 85.91} },
	GLT = { {34555.9, 201.1, 43617}, {513.84, 276.2, 268.129} },
	HTL = { {34358.4, 200.409, 43571.6}, {73.922, 270.819, 180.773} },
	LEA = { {34387.4, 50.06, 43602.5}, {218.77, 11.898, 268.668} },
	LED = { {34332.7, 85.8, 43604.2}, {71.453, 37.2, 236.668} },
	LET = { {34557.1, 183.678, 43573.6}, {507.316, 295.406, 184.57} },
	LIT = { {34556, 186.8, 43617}, {513.84, 303.6, 268.262} },
	OFF = { {34765.8, 187.512, 43595}, {99.32, 309.024, 206.738} },
	PAV = { {34549.8, 34.884, 43612.4}, {558.828, 1.836, 287.227} },
	POD = { {34544.6, 88.45, 43614}, {525.875, 126.9, 284.273} },
	SIG = { {34529.9, 99.7, 43485.8}, {19.594, 10.6, 0.492} },
	SIT = { {34545, 61.3, 43616.1}, {549.25, 70.6, 279.879} },
	WAT = { {34462.3, 128.06, 43518}, {51.895, 0, 37.277} },
}
-- invisible boxes: middle, size, turn about y, tilt about their own z
local COLL: any = {
	{34358.3, 231.65, 43573.4, 64.2, 203.3, 170.5, -0.025, 0},
	{34765.8, 200.6, 43598.5, 89.2, 277.2, 192.3, -0.025, 0},
	{34529.9, 79, 43596.7, 382, 96, 180, -0.025, 0},
	{34585.6, 117.5, 43549.1, 191, 63, 122, -0.025, 0},
	{34430.4, 98, 43496.7, 122, 64, 17, -0.025, 0},
	{34364.5, 47.5, 43489.7, 3.7, 29, 3.5, -0.025, 0},
	{34387.5, 47.5, 43490.3, 3.7, 29, 3.5, -0.025, 0},
	{34422.9, 47.5, 43491.2, 3.7, 29, 3.5, -0.025, 0},
	{34445.1, 47.5, 43491.7, 3.7, 29, 3.5, -0.025, 0},
	{34467.5, 47.5, 43492.3, 3.7, 29, 3.5, -0.025, 0},
	{34489.5, 47.5, 43492.8, 3.7, 29, 3.5, -0.025, 0},
	{34330.6, 47.5, 43503.6, 5, 29, 6.2, -0.025, 0},
	{34330, 47.5, 43527.6, 5, 29, 6.2, -0.025, 0},
	{34329.4, 47.5, 43551.6, 5, 29, 6.2, -0.025, 0},
	{34328.7, 47.5, 43575.6, 5, 29, 6.2, -0.025, 0},
	{34328.1, 47.5, 43599.6, 5, 29, 6.2, -0.025, 0},
	{34327.5, 47.5, 43623.6, 5, 29, 6.2, -0.025, 0},
	{34326.9, 47.5, 43647.6, 5, 29, 6.2, -0.025, 0},
	{34586.8, 47.5, 43503.2, 191, 29, 9.8, -0.025, 0},
	{34711.3, 48, 43503.9, 24, 30, 10.8, -0.025, 0},
	{34732.6, 46.5, 43504.1, 3.2, 27, 3.4, -0.025, 0},
	{34749.6, 46.5, 43504.5, 3.2, 27, 3.4, -0.025, 0},
	{34766.6, 46.5, 43505, 3.2, 27, 3.4, -0.025, 0},
	{34783.6, 46.5, 43505.4, 3.2, 27, 3.4, -0.025, 0},
	{34800.6, 46.5, 43505.8, 3.2, 27, 3.4, -0.025, 0},
	{34765.7, 47, 43600.8, 89.2, 32, 187.7, -0.025, 0},
	{34773.6, 35.7, 43490.2, 24, 5.4, 2, -0.025, 0},
	{34480.7, 63, 43719.8, 112, 64, 68.6, -0.025, 0},
	{34365.5, 68, 43707.6, 119, 74, 84, -0.025, 0},
	{34719, 44, 43396, 4, 20, 2.6, 0, 0},
	{34717.2, 52.3, 43443.8, 9.2, 1.2, 109.642, -0.039, 0},
	{34712.8, 57.9, 43438.6, 0.4, 10, 85.642, -0.039, 0},
	{34722, 57.9, 43439, 0.4, 10, 85.642, -0.039, 0},
	{34741.3, 43.2, 43485.6, 45.318, 1, 5.8, -0.027, -0.418},
	{34690.8, 43.425, 43484.3, 43.49, 1, 5.8, 3.116, -0.425},
	{34744.2, 42.95, 43392.8, 43.905, 1, 5.8, -0.038, -0.445},
	{34307.2, 37.413, 43484.7, 20, 3.9, 4.2, -2.356, 0},
	{34310.1, 38.363, 43487.6, 16.5, 6, 1.8, 0.785, 0},
	{34354.8, 38.363, 43479.6, 22, 5.2, 3.6, -0.025, 0},
	{34386.8, 38.379, 43480.4, 10, 5.2, 3.6, -0.025, 0},
	{34439.8, 38.319, 43481.8, 20, 5.2, 3.6, -0.025, 0},
	{34473.7, 38.177, 43482.6, 24, 5.2, 3.6, -0.025, 0},
	{34286.7, 37.147, 43551.5, 20, 4.8, 5.5, -1.596, 0},
	{34286.1, 36.973, 43575.5, 20, 4.8, 5.5, -1.596, 0},
	{34285.5, 36.877, 43599.5, 20, 4.8, 5.5, -1.596, 0},
	{34284.8, 36.536, 43626.5, 26, 4.8, 5.5, -1.596, 0},
	{34286.5, 38.951, 43543.5, 1.2, 8, 1.2, 0, 0},
	{34286.5, 38.699, 43559.5, 1.2, 8, 1.2, 0, 0},
	{34285.7, 38.57, 43575.5, 1.2, 8, 1.2, 0, 0},
	{34285.5, 38.477, 43599.5, 1.2, 8, 1.2, 0, 0},
	{34284.7, 38.152, 43617.5, 1.2, 8, 1.2, 0, 0},
	{34284.6, 38.172, 43635.5, 1.2, 8, 1.2, 0, 0},
	{34352.9, 39.762, 43474.6, 1.2, 8, 1.2, 0, 0},
	{34399.9, 39.778, 43475.8, 1.2, 8, 1.2, 0, 0},
	{34455.9, 39.671, 43477.2, 1.2, 8, 1.2, 0, 0},
	{34491.9, 39.525, 43478.1, 1.2, 8, 1.2, 0, 0},
	{34289.4, 36.086, 43711.7, 60.574, 2.6, 9.988, -1.546, 0},
	{34288.4, 38.658, 43689.6, 1.2, 8, 1.2, 0, 0},
	{34290, 38.767, 43707.7, 1.2, 8, 1.2, 0, 0},
	{34290.5, 38.861, 43728.7, 1.2, 8, 1.2, 0, 0},
	{34335.9, 40.764, 43474.4, 0.8, 10, 0.8, 0, 0},
	{34375.9, 40.784, 43475.4, 0.8, 10, 0.8, 0, 0},
	{34423.9, 40.763, 43476.6, 0.8, 10, 0.8, 0, 0},
	{34475.9, 40.57, 43477.9, 0.8, 10, 0.8, 0, 0},
	{34300.4, 40.391, 43531.9, 0.8, 10, 0.8, 0, 0},
	{34671.5, 38.861, 43713.4, 265, 10, 1, -0.025, 0},
}
-- the solid floor under the paving
local FLOOR: any = {
	{34403.5, 33.682, 43491.5, 132, 4, 42, -0.025, 0},
	{34529.5, 33.468, 43494.7, 120, 4, 42, -0.025, 0},
	{34607.4, 33.266, 43496.6, 36, 4, 42, -0.025, 0},
	{34649.4, 33.096, 43497.7, 48, 4, 42, -0.025, 0},
	{34682.6, 32.946, 43492.5, 18, 4, 30, -0.025, 0},
	{34697.6, 32.681, 43492.9, 12, 4, 30, -0.025, 0},
	{34730.5, 32.449, 43493.7, 54, 4, 30, -0.025, 0},
	{34766.6, 32.408, 43491.7, 18, 4, 24, -0.025, 0},
	{34790.5, 32.244, 43495.3, 30, 4, 30, -0.025, 0},
	{34807.5, 32.122, 43537.7, 6, 4, 114, -0.025, 0},
	{34817.4, 32.166, 43498.9, 12, 4, 36, -0.025, 0},
	{34826.4, 32.098, 43502.2, 6, 4, 42, -0.025, 0},
	{34313.7, 33.696, 43483.2, 48, 4, 18, -0.025, 0},
	{34286.6, 33.601, 43485.5, 6, 4, 12, -0.025, 0},
	{34292, 33.531, 43509.7, 18, 4, 36, -0.025, 0},
	{34319.1, 33.677, 43507.3, 36, 4, 30, -0.025, 0},
	{34766.2, 32.302, 43506.7, 18, 4, 6, -0.025, 0},
	{34682, 32.899, 43513.5, 18, 4, 12, -0.025, 0},
	{34700, 32.587, 43514, 18, 4, 12, -0.025, 0},
	{34715, 32.438, 43514.4, 12, 4, 12, -0.025, 0},
	{34798, 32.145, 43555.5, 12, 4, 90, -0.025, 0},
	{34816.1, 32.056, 43552.9, 12, 4, 72, -0.025, 0},
	{34279.7, 33.424, 43521.3, 6, 4, 24, -0.025, 0},
	{34342.6, 33.665, 43525.9, 12, 4, 30, -0.025, 0},
	{34354.9, 33.755, 43514.2, 12, 4, 6, -0.025, 0},
	{34825, 32.041, 43556.2, 6, 4, 66, -0.025, 0},
	{34351.8, 33.739, 43520.2, 6, 4, 6, -0.025, 0},
	{34315.5, 33.523, 43528.3, 30, 4, 12, -0.025, 0},
	{34333.5, 33.621, 43528.7, 6, 4, 12, -0.025, 0},
	{34288.4, 33.26, 43533.6, 12, 4, 12, -0.025, 0},
	{34297.4, 33.315, 43533.8, 6, 4, 12, -0.025, 0},
	{34279.3, 33.147, 43536.3, 6, 4, 6, -0.025, 0},
	{34318.3, 33.381, 43537.3, 36, 4, 6, -0.025, 0},
	{34288.2, 33.012, 43542.6, 24, 4, 6, -0.025, 0},
	{34315.2, 33.271, 43543.3, 30, 4, 6, -0.025, 0},
	{34339, 33.389, 43549.9, 18, 4, 18, -0.025, 0},
	{34284.8, 32.756, 43557.5, 18, 4, 24, -0.025, 0},
	{34303, 33.045, 43548.9, 18, 4, 6, -0.025, 0},
	{34321, 33.254, 43549.4, 18, 4, 6, -0.025, 0},
	{34299.7, 32.815, 43560.9, 12, 4, 18, -0.025, 0},
	{34317.9, 33.076, 43555.3, 24, 4, 6, -0.025, 0},
	{34314.6, 32.945, 43564.2, 18, 4, 12, -0.025, 0},
	{34332.6, 33.118, 43564.7, 18, 4, 12, -0.025, 0},
	{34344.5, 33.167, 43571, 6, 4, 24, -0.025, 0},
	{34287.1, 32.575, 43584.6, 24, 4, 30, -0.025, 0},
	{34305.2, 32.7, 43582, 12, 4, 24, -0.025, 0},
	{34320.3, 32.891, 43576.4, 18, 4, 12, -0.025, 0},
	{34335.2, 32.987, 43582.8, 12, 4, 24, -0.025, 0},
	{34817.9, 32.27, 43598, 18, 4, 18, -0.025, 0},
	{34316.9, 32.725, 43594.3, 12, 4, 24, -0.025, 0},
	{34325.7, 32.779, 43600.5, 6, 4, 36, -0.025, 0},
	{34343.7, 32.949, 43601, 6, 4, 36, -0.025, 0},
	{34805.8, 32.338, 43603.7, 6, 4, 18, -0.025, 0},
	{34796.6, 32.406, 43612.5, 12, 4, 24, -0.025, 0},
	{34304.6, 32.531, 43603, 12, 4, 18, -0.025, 0},
	{34330.8, 32.763, 43636.7, 6, 4, 84, -0.025, 0},
	{34336.9, 32.818, 43633.8, 6, 4, 78, -0.025, 0},
	{34817, 32.513, 43634, 18, 4, 54, -0.025, 0},
	{34283.6, 32.328, 43605.5, 18, 4, 12, -0.025, 0},
	{34295.5, 32.376, 43608.8, 6, 4, 18, -0.025, 0},
	{34804.9, 32.553, 43639.7, 6, 4, 54, -0.025, 0},
	{34315.7, 32.569, 43642.3, 12, 4, 72, -0.025, 0},
	{34283, 32.17, 43629.5, 18, 4, 36, -0.025, 0},
	{34303.8, 32.395, 43636, 12, 4, 48, -0.025, 0},
	{34795.7, 32.6, 43648.4, 12, 4, 48, -0.025, 0},
	{34294.7, 32.307, 43638.8, 6, 4, 42, -0.025, 0},
	{34324.4, 32.672, 43651.5, 6, 4, 66, -0.025, 0},
	{34342.6, 32.81, 43643, 6, 4, 48, -0.025, 0},
	{34282.3, 32.34, 43656.5, 18, 4, 18, -0.025, 0},
	{34813.1, 32.699, 43669.9, 12, 4, 18, -0.025, 0},
	{34822.3, 32.624, 43664.1, 6, 4, 6, -0.025, 0},
	{34804, 32.787, 43675.7, 6, 4, 18, -0.025, 0},
	{34299.9, 32.541, 43671.9, 18, 4, 24, -0.025, 0},
	{34794.9, 32.818, 43678.4, 12, 4, 12, -0.025, 0},
	{34281.8, 32.532, 43677.5, 18, 4, 24, -0.025, 0},
	{34812.7, 32.972, 43684.9, 12, 4, 12, -0.025, 0},
	{34487.9, 33.239, 43715.7, 108, 4, 78, -0.025, 0},
	{34554.2, 33.208, 43702.4, 24, 4, 48, -0.025, 0},
	{34578.3, 33.103, 43700, 24, 4, 42, -0.025, 0},
	{34632.2, 32.897, 43704.3, 84, 4, 48, -0.025, 0},
	{34704.3, 32.683, 43700.2, 60, 4, 36, -0.025, 0},
	{34746.5, 32.739, 43692.2, 24, 4, 18, -0.025, 0},
	{34767.5, 32.876, 43692.7, 18, 4, 18, -0.025, 0},
	{34785.6, 32.969, 43690.2, 18, 4, 12, -0.025, 0},
	{34800.6, 33.061, 43690.6, 12, 4, 12, -0.025, 0},
	{34314.1, 32.763, 43702.3, 12, 4, 48, -0.025, 0},
	{34430.8, 33.175, 43717.2, 6, 4, 72, -0.025, 0},
	{34812.4, 33.255, 43699.9, 12, 4, 18, -0.025, 0},
	{34299.1, 32.722, 43701.9, 18, 4, 36, -0.025, 0},
	{34782.1, 33.125, 43708.1, 12, 4, 24, -0.025, 0},
	{34794, 33.233, 43714.4, 12, 4, 36, -0.025, 0},
	{34803, 33.295, 43714.7, 6, 4, 36, -0.025, 0},
	{34280.9, 32.74, 43710.4, 18, 4, 42, -0.025, 0},
	{34742.9, 32.827, 43716.1, 18, 4, 30, -0.025, 0},
	{34761, 32.965, 43713.6, 18, 4, 24, -0.025, 0},
	{34772.9, 33.08, 43716.9, 6, 4, 30, -0.025, 0},
	{34811.8, 33.373, 43720.9, 12, 4, 24, -0.025, 0},
	{34703.7, 32.723, 43724.1, 60, 4, 12, -0.025, 0},
	{34781.7, 33.21, 43726.1, 12, 4, 12, -0.025, 0},
	{34577.7, 33.057, 43724, 24, 4, 6, -0.025, 0},
	{34760.6, 33.02, 43728.6, 18, 4, 6, -0.025, 0},
	{34298.3, 32.867, 43734.9, 18, 4, 30, -0.025, 0},
	{34313.2, 32.899, 43738.3, 12, 4, 24, -0.025, 0},
	{34280.2, 32.877, 43740.4, 18, 4, 18, -0.025, 0},
	{34367, 33.035, 43748.6, 96, 4, 6, -0.025, 0},
	{34421, 33.148, 43750, 12, 4, 6, -0.025, 0},
}
-- no old street poles, cables or kit houses here: x0, z0, x1, z1
local KEEP: any = {
	{34283, 43478, 34325, 43757},
	{34325, 43482, 34822, 43500},
	{34540, 43684, 34818, 43711},
}
-- the new ground (outline, x z)
local OUTLINE: any = {{34276, 43622.5}, {34270.4, 43749.2}, {34540.8, 43756}, {34541.7, 43724}, {34818.1, 43731}, {34829.2, 43490.6}, {34828.9, 43488.4}, {34828.3, 43486.7}, {34827.5, 43485.5}, {34826.1, 43483.9}, {34824.7, 43482.9}, {34823.5, 43482.4}, {34821.5, 43481.9}, {34760.1, 43479.8}, {34372, 43468.8}, {34368.7, 43469.1}, {34356.9, 43471.3}, {34349.3, 43472.4}, {34349, 43472.6}, {34348.8, 43472.5}, {34331.5, 43473.7}, {34319.7, 43474.3}, {34306.8, 43473.6}, {34306.6, 43473.7}, {34306.3, 43473.6}, {34302, 43473.7}, {34299.1, 43474.1}, {34296.8, 43474.8}, {34294.9, 43475.6}, {34292.4, 43476.9}, {34290.4, 43478.3}, {34288.8, 43479.6}, {34287.1, 43481.4}, {34285.4, 43483.7}, {34284.3, 43485.6}, {34283.4, 43487.6}, {34282.5, 43490.2}, {34282, 43492.7}, {34281.8, 43495.3}, {34278, 43582.8}, {34276, 43622.5}}
-- picture on a plain mesh (tex) or as a SurfaceAppearance (sa); see-through; own colour
local LOOK: any = {
	HTL = { tex = "clad" }, OFF = { tex = "clad" }, POD = { tex = "clad" }, CAN = { tex = "clad" }, FBR = { tex = "clad" }, SIT = { tex = "site" }, PAV = { tex = "pave" },
	GLT = { sa = "glt", rough = true }, GLP = { sa = "glp", rough = true }, LIT = { sa = "lit", glow = true, night = true },
	LET = { sa = "lit", glow = true, night = true, day = 1.6 }, LED = { sa = "led", glow = true, own = 1.1 }, LEA = { sa = "leaf", alpha = true },
	BLK = { color = C(38, 38, 40) }, SIG = { color = C(28, 44, 110) }, WAT = { color = C(48, 122, 128), mat = "Glass", tr = 0.08 }, GLR = { color = C(196, 208, 208), mat = "Glass", tr = 0.55 },
}
local SOFT: any = { CAN = true, SIT = true, PAV = true, LIT = true, LET = true, LED = true, GLR = true, BLK = true, SIG = true, WAT = true } -- these throw no shadow (the canopy does: see below)
local M = {}
local function lands(): any return (workspace :: any).Yangon1to1.Landmarks end
local function park(i: Instance)
	local f = SS:FindFirstChild(OLD) or Instance.new("Folder")
	f.Name, f.Parent = OLD, SS
	local h = Instance.new("ObjectValue")
	h.Name, h.Value, h.Parent = i.Name, i.Parent, f
	i.Parent = h
end
local function inside(x: number, z: number): boolean
	local r, j = false, #OUTLINE
	for i = 1, #OUTLINE do
		local a, b = OUTLINE[i], OUTLINE[j]
		if (a[2] > z) ~= (b[2] > z) and x < (b[1] - a[1]) * (z - a[2]) / (b[2] - a[2]) + a[1] then r = not r end
		j = i
	end
	return r
end
local function skin(p: MeshPart, k: string, pic: any)
	local l = LOOK[k]
	for _, x in p:GetChildren() do if x:IsA("SurfaceAppearance") then x:Destroy() end end
	p.TextureID = if l.tex then "rbxassetid://" .. pic[l.tex] else ""
	p.Material = if l.mat then (Enum.Material :: any)[l.mat] else Enum.Material.SmoothPlastic
	p.Color, p.Transparency, p.CastShadow = l.color or C(255, 255, 255), l.tr or 0, k == "CAN" or not SOFT[k]
	p.DoubleSided = k == "LEA"
	if l.sa then
		local s: any = Instance.new("SurfaceAppearance")
		s.ColorMap = "rbxassetid://" .. pic[l.sa]
		if l.rough then s.RoughnessMap = "rbxassetid://" .. pic.glassR end
		if l.alpha then s.AlphaMode = Enum.AlphaMode.Transparency end
		if l.glow then s.EmissiveMaskContent, s.EmissiveStrength = Content.fromUri("rbxassetid://" .. (if k == "LED" then pic.ledE else pic.litE)), l.own or 0 end
		s.Parent = p
	end
	if l.day then p:SetAttribute("Glow", l.day) end -- names and lamps: seen by day too, they shine at night
	if l.night then CS:AddTag(p, "FacadeNight") end -- LIT has no Glow: the lit rooms are hidden by day
end
local function solid(m: Instance, q: any, n: string)
	local p = Instance.new("Part")
	p.Name, p.Anchored, p.Transparency, p.CanTouch, p.CastShadow = n, true, 1, false, false
	p.Size, p.CFrame = V(q[4], q[5], q[6]), CFrame.new(q[1], q[2], q[3]) * CFrame.Angles(0, q[7], 0) * CFrame.Angles(0, 0, q[8])
	p.Parent = m
end
function M.go(newId: number, pic: any): string
	local L, o = lands(), {} :: { string }
	assert(not SS:FindFirstChild(OLD), "already in: M.undo() first")
	for _, k in { "clad", "glt", "glp", "lit", "litE", "site", "pave", "leaf", "led", "ledE", "glassR" } do assert(pic[k], "picture missing: " .. k) end
	local old, a = L.JunctionCity, IS:LoadAsset(newId)
	local m = Instance.new("Model")
	m.Name = "JunctionCity31"
	m.ModelStreamingMode = old.ModelStreamingMode
	local n = 0
	for _, d: any in a:GetDescendants() do
		local k = d:IsA("MeshPart") and d.Name:match("^JC31_(%u+)")
		local e = k and NEW[k]
		if e then
			n += 1
			d.Name, d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery = k, true, false, false, false
			d.CollisionFidelity = Enum.CollisionFidelity.Box
			d.RenderFidelity = Enum.RenderFidelity.Precise
			d.Size, d.CFrame = V(unpack(e[2])), CFrame.new(unpack(e[1]))
			skin(d, k, pic)
			d.Parent = m
		end
	end
	for _, q in COLL do solid(m, q, "Col") end
	for _, q in FLOOR do solid(m, q, "Floor") end
	-- the old outside
	park(old)
	for _, e in { { "IrlSigns21Nov", "JunctionCity_NameWall" }, { "IrlSigns21Nov", "JunctionCity_RoofSign" }, { "IrlBuild21Nov", "JunctionCityCanopy" } } do
		local f = L:FindFirstChild(e[1])
		local d = f and f:FindFirstChild(e[2], true)
		if d then park(d) else table.insert(o, "not there: " .. e[2]) end
	end
	local B, c = (workspace :: any).Yangon1to1:FindFirstChild("Buildings"), 0
	local sh = B and B:FindFirstChild("Shell")
	for _, d in if sh then sh:GetDescendants() else {} do
		if d:IsA("BasePart") and inside(d.Position.X, d.Position.Z) then park(d) c += 1 end
	end
	local ko = RS:FindFirstChild("YgnKit") and RS.YgnKit:FindFirstChild("KeepOut")
	for i, q in if ko then KEEP else {} do
		local b = Instance.new("Part")
		b.Name, b.Anchored, b.CanCollide, b.CanQuery, b.CanTouch, b.Transparency = "jc31_" .. i, true, false, false, false, 1
		b.Size, b.Position = V(q[3] - q[1], 400, q[4] - q[2]), V((q[1] + q[3]) / 2, 200, (q[2] + q[4]) / 2)
		b.Parent = ko
	end
	m.Parent = L
	a:Destroy()
	return n .. " new meshes (must be 17), " .. c .. " old shells out; " .. table.concat(o, ", ")
end
function M.check(): string
	local m, n, o, t, seen = lands().JunctionCity31, 0, {} :: { string }, 0, {} :: any
	local op = OverlapParams.new()
	op.FilterType, op.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, { m, (workspace :: any).Yangon1to1.Roads }
	local rp = RaycastParams.new()
	rp.FilterType, rp.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { workspace.Terrain }
	for _, q in FLOOR do
		local at, top = CFrame.new(q[1], q[2], q[3]) * CFrame.Angles(0, q[7], 0), q[2] + q[5] / 2
		for _, d in workspace:GetPartBoundsInBox(at + V(0, 12, 0), V(q[4] - 1, 18, q[6] - 1), op) do
			if not seen[d] and d.Transparency < 1 then
				seen[d] = true
				n += 1
				if n < 40 then table.insert(o, d:GetFullName()) end
			end
		end
		for x = -q[4] / 2 + 2, q[4] / 2 - 2, 6 do
			for z = -q[6] / 2 + 2, q[6] / 2 - 2, 6 do
				local p = (at * CFrame.new(x, 0, z)).Position
				local h = workspace:Raycast(V(p.X, top + 12, p.Z), V(0, -11.95, 0), rp)
				if h then t += 1 end
			end
		end
	end
	return n .. " foreign parts in the new ground, " .. t .. " places with terrain above the paving: " .. table.concat(o, "; ")
end
function M.undo(): string
	local L, f = lands(), SS:FindFirstChild(OLD)
	if L:FindFirstChild("JunctionCity31") then L.JunctionCity31:Destroy() end
	local ko = RS:FindFirstChild("YgnKit") and RS.YgnKit:FindFirstChild("KeepOut")
	for _, b in if ko then ko:GetChildren() else {} do if b.Name:sub(1, 5) == "jc31_" then b:Destroy() end end
	for _, h: any in if f then f:GetChildren() else {} do
		for _, x in h:GetChildren() do x.Parent = h.Value end
	end
	if f then f:Destroy() end
	return "old outside back"
end
function M.done() local f = SS:FindFirstChild(OLD) if f then f:Destroy() end end
return M
