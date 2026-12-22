-- (23 Dec, rating of look E: "two things ask for the click at once") ONEPROMPT: the timing bar and the push meter are never on
-- screen together. Lift on a machine with the timing bar (or TestActiveReps) while this watches opts.seconds (default 12).
function D.OnePrompt(opts)
	local gui = Players.LocalPlayer.PlayerGui
	local bars, both, t0 = 0, 0, os.clock()
	while os.clock() - t0 < ((opts and opts.seconds) or 12) do
		local bar = gui:FindFirstChild("ActiveRep") and gui.ActiveRep:FindFirstChild("Track", true)
		local meter = gui:FindFirstChild("RepFeel") and gui.RepFeel:FindFirstChild("Meter")
		if bar and bar.Visible then
			bars += 1
			if meter and meter.Visible then both += 1 end
		end
		task.wait()
	end
	if bars == 0 then out("SKIP", "ONEPROMPT", "ActiveRep", "no timing bar seen: do some reps while it watches") return end
	out(if both == 0 then "PASS" else "FAIL", "ONEPROMPT", "ActiveRep + RepFeel", both .. " of " .. bars .. " frames with the timing bar and the push meter both asking for a click")
end
-- PHONETEXT: on a phone no word on screen is under 12 px (letters, not the line; a TestPhoneSize screen counts as that phone)
function D.PhoneText(opts)
	local screen = require(ReplicatedStorage.Shared.UI.Glow).Screen()
	local blow, small, seen = screen.scale / screen.unit, 0, 0
	for _, label in ipairs(Players.LocalPlayer.PlayerGui:GetDescendants()) do
		if not (label:IsA("TextLabel") or label:IsA("TextButton")) or label.Text == "" or label.TextTransparency > 0.9 or not label:FindFirstAncestorWhichIsA("ScreenGui") then continue end
		local up, shown, k = label, true, 1
		while up and shown and up ~= Players.LocalPlayer.PlayerGui do
			if up:IsA("GuiObject") and not up.Visible or up:IsA("LayerCollector") and not up.Enabled or up:IsA("CanvasGroup") and up.GroupTransparency > 0.9 then shown = false end
			local grow = up:FindFirstChildOfClass("UIScale")
			if grow then k *= grow.Scale end
			up = up.Parent
		end
		if not shown or label.TextBounds.Y <= 0 then continue end
		local _, lines = string.gsub(label.Text, "\n", "")
		-- (a TextScaled label's TextBounds are before its UIScales, a plain one's are after)
		local px = label.TextBounds.Y / (lines + 1) / 1.219 / blow * (if label.TextScaled then k else 1)
		seen += 1
		if px < 11.95 then
			small += 1
			out("FAIL", "PHONETEXT", label:GetFullName():gsub("^Players%.[^.]+%.PlayerGui%.", ""), string.format("\"%s\" is %.1f px", string.sub(label.Text, 1, 30), px))
		end
	end
	if small == 0 then out("PASS", "PHONETEXT", "screen", seen .. " words, none under 12 px") end
end
