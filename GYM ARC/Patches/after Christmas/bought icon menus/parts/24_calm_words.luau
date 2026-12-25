-- NOT IN THE GAME YET (26 Dec): waits for the turn after the final checks.
-- (25 Dec, after v5011) a guide whose button is only hidden for a moment waits for it (it was finished and paid without its arrow). With 0_modules: the bar says "Train legs".
local PATCH = {
	{ C.GuideClient, {
		{ "		if not onScreen(button) then finish(\"done\") return end\n", "		while calm and running == run and not onScreen(button) do task.wait(0.3) button = tileButton(guide.tile) end -- (25 Dec, calm screen: the time limit still ends it)\n		if running ~= run then return end\n		if not onScreen(button) then finish(\"done\") return end\n" },
	} },
}
