# Boss / rival win feel (16 Dec, v4241)
Owner via Replan: polish the core loop's FEEL, no new features. This pass covers beating a boss, a rival or Noodle Ned. Saved in Team Create as **v4241**. Not published. Checked in Edit only: compile check over 780 scripts with 0 failures, and WinMoment loads by require. No Play test and no screenshots (owner rule).

The arm wrestle itself (tension, slam, ladder card) was done in v4239 by the arm-ladder session (`Shared.VFX.ArmFX`). This pass adds what story bosses, rivals and Ned were missing, using the same LOADLINE card (`ArmFX.ShowCard`) so there's one look.

| Moment | Tier | Effects | Sound |
|---|---|---|---|
| Noodle Ned lift-off | 0 | gold + ember sparks off you, light pulse; first win: a card "Beat Noodle Ned", +250 coins, Next boss | RivalWin |
| Rival beaten | 1 | sparks; LOADLINE card (quote, coins, title earned, Next) replaces the old small panel | RivalWin |
| Story boss (Benny 1 … Onyx 6) | 1–6 | more and bigger sparks per boss; tier 4+ (Hank, Magnus, Onyx) a soft gold wash | HofCheer (+HofBoom at 4+); on a first win, his fall plays the cheer |
| Boss card | | "Beat Hank": gym / strength line, reward in brass, worn reward in green, **Next boss: Magnus · Growth Spurt 20 · 3,000 lb total** (last boss: "The Hall of Fame is next") | |
| Rematch | | he says his defeated line, card "Beat Hank again" + who's next | |
| Loss / draw | | card "Lost to Hank": "So close: 12 more strength." (≥85% of his strength) / "He's stronger: N more strength to go." / "You were stronger. Tap faster and hit the circles." + Next step "Train your arms, then rematch any time." Replaces the old red toast. | RivalLose (as before) |

- New module: `ReplicatedStorage.Shared.VFX.WinMoment`: `Play(tier, {cheer})`, `BossTier(Story, id)`.
- **No FOV punch and no camera kick** (owner rule): WinMoment never touches the camera.
- Throttles: Reduced Motion gives half the sparks and no wash; phones get half the sparks; one moment per 1.5 s; one card at a time (ArmFX replaces its card). Your own BossBanner no longer shows on your screen, because the card already says it (`BossGateServer` sends `userId`). Everyone else still sees "X BEAT HANK!".
- Server: StoryService's loss Result now carries `you` and `him` (strength).
- Changed scripts: StoryClient, BossGateClient, RivalClient, StoryService, BossGateServer. Backups are in `ServerStorage.BossWinFeel_Before16Dec`.

## Owner should test (Play)
1. Beat Benny the first time: his fall, then sparks on you, then the card with "Next boss: Coral · Growth Spurt 5 · 300 lb total". Check that no "YOU BEAT BENNY" banner shows on your own screen.
2. Lose to a boss: the card says how close it was, and the next step.
3. Ned's first lift-off and a rival win: sparks plus the card.
4. Hank or later: the gold wash shows under the card. Turn on Reduced Motion and check there's no wash.

## One name tag per NPC (v4245, 16 Dec)
Owner, on Benny: "There is 2 nametags texts too, just keep the one in 2nd pic". Each boss, rival and Noodle Ned now has only the single italic NameTag (NpcService's).
- **Story bosses:** the "BENNY / THE NEW KID / LOCKED · …" tag stack (StoryClient) is gone. His state is now on the Arm Wrestle prompt: "Locked · Growth Spurt 5", "Locked · 300 lb to go", or "Arm Wrestle" when open. The taunt bubble is still there within 12 studs, and the next boss's gold outline is unchanged.
- **Noodle Ned:** his tag stack (BossGateClient) is gone, and he gets a copy of the standard NameTag, "Noodle Ned" (he had none before). The prompt reads "Noodle Ned · always weaker than you" with "Lift-off · free win", or "Rematch" once he's beaten.
- **Rivals:** the small "RIVAL" tag (RivalClient) is no longer shown, since their prompt already says "<name> (rival)".
- Compile check: 780 scripts, 0 failures. Saved as v4245; not published.
- **Owner should test:** walk up to Benny (one name only; the prompt shows the lock), Ned, and a rival.
