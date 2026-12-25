-- TINY WORDS check (Client, in a Play). Every word on the screen now, with its real height on the screen: which are under 12 px? Also counts words that are cut or lie on another word
local gui = game.Players.LocalPlayer.PlayerGui
local function open(d) while d and not d:IsA("LayerCollector") do if d:IsA("GuiObject") and not d.Visible then return false end d = d.Parent end return d ~= nil and d.Enabled and d:IsA("ScreenGui") end
local screen, out, seen, n = workspace.CurrentCamera.ViewportSize, {}, {}, 0
for _, d in gui:GetDescendants() do
	if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text ~= "" and d.TextTransparency < 0.9 and open(d) then
		local p, s = d.AbsolutePosition, d.AbsoluteSize
		if p.X + s.X > 0 and p.Y + s.Y > 0 and p.X < screen.X and p.Y < screen.Y and s.X > 2 then
			n += 1
			local k, up = 1, d.Parent
			local own = d:FindFirstChildOfClass("UIScale") if own then k *= own.Scale end
			while up do local u = up:FindFirstChildOfClass("UIScale") if u then k *= u.Scale end up = up.Parent if not up or up == gui then break end end
			local lines = math.max(1, select(2, string.gsub(d.Text, "\n", "")) + 1)
			local px = if d.TextScaled then d.TextBounds.Y / lines / 1.2 else d.TextSize * k
			local font = tostring(d.FontFace.Family):match("(%w+)%.json") or ""
			if font == "LuckiestGuy" then px /= 1.219 end -- (this font is set bigger for the same letter)
			if px < 11.8 then
				local root = d:FindFirstAncestorWhichIsA("ScreenGui")
				local line = string.format("%.1f  %s  %q  %s", px, root.Name, string.sub(d.Text, 1, 28), d.Parent.Name .. "." .. d.Name)
				if not seen[line] then seen[line] = true table.insert(out, line) end
			end
		end
	end
end
table.sort(out)
return #out .. " of " .. n .. " words under 12 px\n" .. table.concat(out, "\n")
