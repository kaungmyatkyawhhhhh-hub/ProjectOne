-- (25 Dec) TRAINER AGENCY: the bottom trainers hung out of the window and the "GUARANTEED IN" bar covered their chances, on every screen size.
-- Since 14 Dec the content starts 40 px lower (the pool buttons) but kept its old height. Now its height goes with it, on both tabs.
local PATCH = {
	{ C.TrainerClient, {
		{ "		body.Position = UDim2.fromOffset(14, Kit.TitleHeight)\n", "		body.Position, body.Size = UDim2.fromOffset(14, Kit.TitleHeight), UDim2.new(1, -28, 1, -Kit.TitleHeight - 14)\n" },
		{ "		body.Position = UDim2.fromOffset(14, AGENCY_TOP)\n", "		body.Position, body.Size = UDim2.fromOffset(14, AGENCY_TOP), UDim2.new(1, -28, 1, -AGENCY_TOP - 14) -- (25 Dec: the height too; the bottom trainers hung out of the window, under the pity bar)\n" },
	} },
}
