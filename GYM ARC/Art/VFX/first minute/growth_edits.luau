-- edits to ReplicatedStorage.Shared.VFX.GrowthFX for the first growth (26 Dec 2026). { old, new }: each old text must be there
-- EXACTLY once; written against the copy of 24 Dec, so check the fit on the live source first (all or nothing).
-- Without hooks.first, or with the switch off, nothing changes for anyone.
return {
	{ "\trunning = true\n\tlastShown = false\n", "\trunning = true\n\tlastShown = false\n\t-- (26 Dec, new first minute) the first growth: no text, your grey old self beside the new you (FirstMinuteFX; its switch decides)\n\tlocal firstFX = if hooks.first then require(script.Parent:WaitForChild(\"FirstMinuteFX\")) else nil\n\tif firstFX and not firstFX.On() then firstFX = nil end\n" },
	{ "\t\tholder.Parent = gui\n\t\tlocal holderSize", "\t\tholder.Parent = gui\n\t\tif firstFX then holder.Visible = false end\n\t\tlocal holderSize" },
	{ "\t\tlocal figure = goldCopy(character)\n", "\t\tif firstFX then st.first = firstFX.Before(goldCopy(character)) end\n\t\tlocal figure = goldCopy(character)\n" },
	{ "\t\t\tAlterFX.Burst(character, THEME, true)\n", "\t\t\tlocal lookTime = if st.first then st.first:Reveal({ base = base, height = bodyH * ratio, camera = camera, font = AlterFX.TitleFont }) else nil\n\t\t\tif not lookTime then AlterFX.Burst(character, THEME, true) end\n" },
	{ "\t\t\twait_(RESULT_TIME + (if tier >= 4 then 0.6 else 0))\n", "\t\t\twait_(lookTime or RESULT_TIME + (if tier >= 4 then 0.6 else 0))\n" },
	{ "\t\t-- 5. back\n", "\t\t-- 5. back\n\t\tif st.first then st.first:Destroy() end\n" },
	{ "{ \"rim\", \"figure\", \"shell\", \"ring\", \"cc\", \"gui\" }", "{ \"rim\", \"figure\", \"shell\", \"ring\", \"cc\", \"gui\", \"first\" }" },
}
