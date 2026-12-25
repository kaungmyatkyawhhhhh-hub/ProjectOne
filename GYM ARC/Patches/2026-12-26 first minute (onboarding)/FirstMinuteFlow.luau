--!strict
-- THE FIRST MINUTE, ORDER OF THE STEPS (onboarding, 26 Dec; offline, not in the game). Goes to ReplicatedStorage.Shared.FirstMinuteFlow.
-- Only decides: who gets it, where a player comes back, what comes next. No screen, no save, no Roblox call: server and client both use it.
local Flow = {}
Flow.Reps = 10 -- the first bar, on any machine
Flow.Steps = { "Bench", "Ready", "Grow", "Ned", "Race", "Coins", "Shop", "Done" }
-- the buttons a player has met when a step begins (menus' FirstButtons)
Flow.Buttons = { Bench = "", Ready = "", Grow = "", Ned = "", Race = "", Coins = "Coins", Shop = "Coins,Store", Done = "Coins,Store,Muscles,Inventory,Menu,Bar,Boosts" }
-- a step that only plays a scene goes on by itself after this many seconds. Steps the CHILD must do have no limit
Flow.Limit = { Grow = 9, Ned = 6, Coins = 5 } :: { [string]: number }

export type Save = { spurts: number, reps: number?, ned: boolean?, bought: boolean?, group: string?, over: boolean? }

-- "new" or "old" start. Rolled once from the user id and then saved, so changing the share never moves a player who has one
function Flow.Group(userId: number, share: number): string
	return if (math.abs(userId) * 7919 + 13) % 100 < share then "new" else "old"
end

-- does this player get the first minute? Never after the first growth, except to finish what they began (Ned, the shop)
function Flow.On(save: Save): boolean
	if save.group ~= "new" or save.over then return false end
	return save.spurts == 0 or (save.spurts == 1 and not save.bought)
end

-- where a player starts, new or coming back
function Flow.Start(save: Save): string
	if not Flow.On(save) then return "Done" end
	if save.spurts == 0 then return if (save.reps or 0) >= Flow.Reps then "Ready" else "Bench" end
	return if save.ned then "Shop" else "Ned"
end

-- what comes next. An event that doesn't belong to the step changes nothing (a late or double message)
local NEXT: { [string]: { [string]: string } } = {
	Bench = { full = "Ready" },
	Ready = { grow = "Grow" },
	Grow = { grown = "Ned" }, -- (timeout: see below, only when the server really grew)
	Ned = { shown = "Race", timeout = "Race" },
	Race = { won = "Coins", noBench = "Shop", left = "Ned" }, -- got off: Ned calls again; no free bench beside: his turn comes in the story
	Coins = { counted = "Shop", timeout = "Shop" },
	Shop = { bought = "Done", closed = "Done" },
}
function Flow.Next(step: string, event: string, save: Save): string
	if step == "Grow" and event == "timeout" then return if save.spurts >= 1 then "Ned" else "Ready" end -- the growth never came: GROW is there again
	local row = NEXT[step]
	return row and row[event] or step
end

return Flow
