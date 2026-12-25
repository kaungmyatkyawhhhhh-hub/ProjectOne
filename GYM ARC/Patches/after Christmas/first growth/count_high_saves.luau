-- READ ONLY, for Studio (Edit, server side, about 5 s): how many players have a rank counter of 10 or more = growth 14 or more = who loses the ranks' old extra.
-- Reads the numbers of the board LB2_Alters (highest rank ever, written since 28 Oct, raised by the growths since v5026). Prints counts only, no names, no ids. Writes nothing.
local store = game:GetService("DataStoreService"):GetOrderedDataStore("LB2_Alters")
local count, all, pages = {}, 0, store:GetSortedAsync(false, 100, 1)
for _ = 1, 60 do -- (at most 6,000 players)
	for _, row in ipairs(pages:GetCurrentPage()) do count[row.value] = (count[row.value] or 0) + 1 all += 1 end
	if pages.IsFinished then break end
	pages:AdvanceToNextPageAsync() task.wait(0.3)
end
local out, high = {}, 0
for a = 25, 1, -1 do local n = count[a] or 0 if a >= 10 then high += n end table.insert(out, string.format("rank %d (growth %d): %d", a, math.min(25, 6 + math.floor(a * 19 / 25 + 0.5)), n)) end
return string.format("%d players with a rank%s, %d of them rank 10 or more\n", all, if pages.IsFinished then "" else " (not all read)", high) .. table.concat(out, "\n")
