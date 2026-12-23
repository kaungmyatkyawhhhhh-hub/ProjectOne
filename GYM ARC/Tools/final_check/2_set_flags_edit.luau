-- EDIT, before a Play (wait 5 s after a stop). Fill SET, run, start Play, then run 3_clear_flags_edit at once.
assert(workspace:GetAttribute("FreshPlayer") == true, "FreshPlayer is off: STOP, a Play would write the real save")
local SET = {
	-- new player, phone, graphics 1:   TestLowEnd = true
	-- returning player:                TestExisting = true, TestSpurts = 3
	-- before a boss after Sam:         TestExisting = true, TestSpurts = 5
	TestLowEnd = true,
}
for k, v in pairs(SET) do workspace:SetAttribute(k, v) end
return "set"
