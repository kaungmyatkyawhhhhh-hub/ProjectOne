--!strict
-- THE FIRST MINUTE, ORDER OF THE STEPS (onboarding, 26 Dec; offline, not in the game). Goes to ReplicatedStorage.Shared.FirstMinuteFlow.
-- Only decides: where a player starts or comes back, and what comes next. No screen, no save, no Roblox call.
-- WHO gets it is money's: Config.FirstMinute.Assign / Fresh / Is (one split, one share: FirstMinute_Share).
local Flow = {}
Flow.Steps = { "Bench", "Ready", "Grow", "Ned", "Race", "Walk", "Coins", "Shop", "Done" }
-- menus' FirstButtons when a step begins. The coin counter is money's (HideCoins), not a button here
Flow.Buttons = { Bench = "", Ready = "", Grow = "", Ned = "", Race = "", Walk = "", Coins = "", Shop = "Store", Done = "Store,Muscles,Inventory,Menu,Bar,Boosts" }
-- a step that only plays a scene goes on by itself after this many seconds. Steps the CHILD must do have no limit
Flow.Limit = { Grow = 9, Ned = 6, Coins = 5 } :: { [string]: number }
Flow.RaceReps = 8 -- (FirstRace.Goal: a check compares them)

-- isNew = FirstMinute.Is(data): new start, not grown. fresh = FirstMinute.Fresh(data): brand-new player of the new start
export type Save = { isNew: boolean, fresh: boolean, spurts: number, reps: number, needReps: number, ned: boolean, bar: boolean, over: boolean? }

-- where a player starts, new or coming back
function Flow.Start(save: Save): string
	if save.over then return "Done" end
	if save.spurts == 0 then
		if not save.isNew then return "Done" end
		return if save.reps >= save.needReps then "Ready" else "Bench"
	end
	-- an old save in the new start only gets the 10-rep bar and the growth. Ned pays them the old 250, so the shop would be too early
	if not save.fresh or save.spurts > 1 or save.bar then return "Done" end
	return if save.ned then "Shop" else "Ned"
end

-- what comes next. An event that doesn't belong to the step changes nothing (a late or double message)
local NEXT: { [string]: { [string]: string } } = {
	Bench = { full = "Ready" },
	Ready = { grow = "Grow" },
	Ned = { shown = "Race", timeout = "Race" },
	-- got off: Ned calls again. No free bench beside: the arrow leads to the real Ned (F, always a win). Never straight to
	-- the shop: without his 1,000 coins a new child has 0 and can't pay the POWER BAR
	Race = { won = "Coins", noBench = "Walk", left = "Ned" },
	Walk = { won = "Coins" },
	Coins = { counted = "Shop", timeout = "Shop" },
	Shop = { bought = "Done", closed = "Done", lifted = "Done" }, -- (lifted: back on a machine without buying; SHOP stays on the screen)
}
function Flow.Next(step: string, event: string, save: Save): string
	if step == "Grow" and (event == "grown" or event == "timeout") then
		if save.spurts < 1 then return "Ready" end -- the growth never came: GROW is there again
		return if save.fresh then "Ned" else "Done"
	end
	local row = NEXT[step]
	return row and row[event] or step
end

return Flow
