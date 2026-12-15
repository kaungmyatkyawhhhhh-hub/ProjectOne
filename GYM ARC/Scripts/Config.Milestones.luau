-- Milestones (15 Dec 2026, money-system): one-time coins for a new player's first steps (Server/Milestones).
-- ChatGPT's table (250/500/750/1000/1000/1500) scaled so the first real upgrade (POWER BAR 600, onboarding) costs ~80%
-- of a free player's first 5 min (without the arm win: 50+100+150+250+200 = 750). No cleaning needed.
local Milestones = {}
Milestones.Coins = { reps10 = 50, set = 100, rank = 150, growth = 250, exercises = 200, armwin = 400 }
Milestones.Text = {
	reps10 = "First 10 reps", set = "First full set", rank = "First rank up", growth = "First Growth Spurt",
	exercises = "3 different exercises", armwin = "First arm-wrestle win",
}
Milestones.Reps = 10
Milestones.SetReps = 20 -- (reps in a row on one machine)
Milestones.SetGap = 6   -- (seconds between reps that still count as the same set)
Milestones.ExercisesNeeded = 3
return Milestones
