-- TILT (switch Tilt3D): the flat row at the top right would lie over a tilted window and take the taps of its X, so it steps away. The rest is in Shared/UI/IconMenus/Tilt.
local PATCH = { { S.UI.TopBar, {
	{ "	if game:GetService(\"GuiService\").MenuIsOpen then return end -- (Roblox's own menu", "	on = on and game:GetService(\"Players\").LocalPlayer:GetAttribute(\"MenuTilted\") ~= true -- (after Christmas, switch Tilt3D)\n	if game:GetService(\"GuiService\").MenuIsOpen then return end -- (Roblox's own menu" },
	{ "game:GetService(\"Players\").LocalPlayer:GetAttributeChangedSignal(\"LiftHud\"):Connect(function() refreshVisible() end)\n", "game:GetService(\"Players\").LocalPlayer:GetAttributeChangedSignal(\"LiftHud\"):Connect(function() refreshVisible() end)\ngame:GetService(\"Players\").LocalPlayer:GetAttributeChangedSignal(\"MenuTilted\"):Connect(function() refreshVisible() end)\n" },
} } }
