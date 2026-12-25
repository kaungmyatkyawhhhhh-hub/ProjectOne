-- test only: the step order of Config.Onboarding in v5026 (the steps between are shortened, the logic is the real text)
local Onboarding = {}
Onboarding.Steps = {
	{ id = "GoBench" }, { id = "FirstLift" }, { id = "FillBar" }, { id = "StopBench" }, { id = "GoSquat" }, { id = "GrowthSpurt1" }, { id = "BeatBenny" },
	{ id = "ShopBar", waitGrow = true, text = "Buy the POWER BAR at Coach Dex's shop!", onMachineText = "{LEAVE}, then go to Coach Dex's shop.",
		target = "Coach", name = "SHOP", label = "GO TO SHOP", goForge = true, done = { type = "barOwned" }, guides = { "PumpShop" } },
	{ id = "BeatNed", waitGrow = true, text = "Beat NOODLE NED in a lift-off!", onMachineText = "{LEAVE}, then find Noodle Ned.",
		target = "Ned", name = "NOODLE NED", label = "GO TO NED", done = { type = "beatNed" } },
}
for index, step in ipairs(Onboarding.Steps) do
	if step.id == "StopBench" then Onboarding.BenchEndStep = index end
	if step.id == "GrowthSpurt1" then Onboarding.FirstGrowthStep = index Onboarding.StripFromStep = index end
	if step.id == "ShopBar" then Onboarding.ShopStep = index end -- (16 Dec)
end
Onboarding.Done = 100

function Onboarding.NextStep(current: number, spurts: number): number
	if current >= Onboarding.BenchEndStep and current < Onboarding.FirstGrowthStep then
		return Onboarding.FirstGrowthStep
	end
	if Onboarding.ShopStep and current == Onboarding.FirstGrowthStep and spurts >= 1 then return Onboarding.ShopStep end
	if Onboarding.ShopStep and current >= Onboarding.ShopStep then
		return if current < #Onboarding.Steps then current + 1 else Onboarding.Done
	end
	if current >= Onboarding.FirstGrowthStep and spurts >= 1 then
		return Onboarding.Done
	end
	return if current < #Onboarding.Steps then current + 1 else Onboarding.Done
end
return Onboarding
