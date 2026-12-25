-- Plants.luau (26 Dec 2026): faults put in on purpose, to prove that CityCheck.luau catches them. They live only inside the run:
-- a script fault goes into the copy for the test and is put back with everything else, a place fault is undone before the Play.
-- Go(kit, "SHORT", { plant = "six" })   each one must turn its own row (row = ...) to FAIL
local P = {}
P.faults = {
	leftover = { row = "place", place = function() workspace:SetAttribute("PreviewHour", 21) end, undo = function() workspace:SetAttribute("PreviewHour", nil) end },
}
P.lists = { six = { "leftover" } }
return P
