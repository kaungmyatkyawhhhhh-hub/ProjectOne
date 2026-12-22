# Two unsaved edits, ready to run in Edit (after the owner's OK)
Neither is in the place (last save v4733). Neither has been tested in Play.
1. `1_GrowthFX_trainer_blocker.luau`: the trainer and bosses stay invisible after a Growth Spurt. The `ghosts` list is now made before `faded` hides anything. It ran and compiled once in Edit, then the place closed.
   Still open: a trainer already hidden when the growth starts (you just left a machine) would still be saved as hidden. Test also: no trainer, two spurts in a row, an interrupted growth, another player's trainer nearby.
   Check: client Doctor `Run({only={"trainer","bodies","bosses"}})`, FAIL on v4733 (onboarding), must PASS after.
2. `2_left_buttons_style_A.luau`: the five left buttons. Never ran. First add `GlowUI.TileStyle = "A"` and the ids `b_shop, b_aura, b_gift, b_more` to Config/GlowUI, which needs approved pictures.
Do not use the pictures uploaded on 23 Dec 06:12 until the owner knows what Roblox flagged.
