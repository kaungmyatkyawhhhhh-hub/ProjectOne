--!strict
-- THE FIRST MINUTE, ORDER OF THE STEPS (onboarding, 26 Dec; offline, not in the game). Goes to ReplicatedStorage.Shared.FirstMinuteFlow.
-- Only decides: where a player starts or comes back, and what comes next. No screen, no save, no Roblox call.
-- WHO gets it is money's: Config.FirstMinute.Assign / Fresh / Is (one split, one share: FirstMinute_Share).
local Flow = {}
Flow.Steps = { "Bench", "Ready", "Grow", "Ned", "Race", "Walk", "Coins", "Shop", "Done" }
-- a scene goes on by itself after this many seconds (Ned: only counted on the bench). Lifting has no limit. The shop card goes
-- after 30 s: nobody has to buy, the tutorial's own arrow to the shop stays
Flow.Limit = { Grow = 14, Ned = 6, Coins = 7, Shop = 30 } :: { [string]: number }

-- a first minute that isn't one any more ends (reps cost no stamina in it, gifts wait): this many reps or seconds in one visit
Flow.MaxReps, Flow.MaxSeconds = 60, 600

-- isNew = FirstMinute.Is(data): new start, not grown. fresh = FirstMinute.Fresh(data): brand-new player of the new start
export type Save = { isNew: boolean, fresh: boolean, spurts: number, reps: number, needReps: number, ned: boolean, bar: boolean, over: boolean? }

-- where a player starts, new or coming back
function Flow.Start(save: Save): string
	if save.over or (save.fresh and save.reps > Flow.MaxReps) then return "Done" end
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
	Ned = { shown = "Race", timeout = "Race", won = "Coins" }, -- (won: walked to the real Ned instead)
	-- got off: Ned calls again. No free bench beside: the arrow leads to the real Ned (F, always a win). Never straight to
	-- the shop: without his 1,000 coins a new child has 0 and can't pay the POWER BAR
	Race = { won = "Coins", noBench = "Walk", left = "Ned" },
	Walk = { won = "Coins" },
	Coins = { counted = "Shop", timeout = "Shop" },
	Shop = { bought = "Done", timeout = "Done", lifted = "Done" }, -- (lifted: back on a machine without buying; SHOP stays on the screen)
}
function Flow.Next(step: string, event: string, save: Save): string
	if step == "Grow" and (event == "grown" or event == "timeout") then
		if save.spurts < 1 then return "Ready" end -- the growth never came: GROW is there again
		return if not save.fresh then "Done" elseif save.ned then "Shop" else "Ned" -- (ned: beaten with F before the growth)
	end
	local row = NEXT[step]
	return row and row[event] or step
end

return Flow
