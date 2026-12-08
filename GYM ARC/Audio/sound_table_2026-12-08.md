---
tags: [gymarc, sound]
date: 2026-12-08
---
# Sound table 8 Dec 2026
Measured in Studio Play: each clip played alone at Volume 1 (after preloading), Sound.PlaybackLoudness peak inside its maxLength; level = peak x Volume x SoundGroup volume. Verdict vs the median of its kind (big moment 142, feedback 82, per-rep 83, UI 65, world 64): more than 4 dB under = too quiet (raised to the median), more than 6 dB over = too loud (lowered to about +3 dB). Backup: ServerStorage.SoundBackups.Sounds_pre8Dec.

| Sound | Where | SoundId | Volume | Group | Heard in Play | Measured (peak x vol x group) | Verdict | Fix |
|---|---|---|---|---|---|---|---|---|
| AirHorn | Strongman | 9114075649 | 0.65 | Gameplay 2D | yes | 77 (-5.4 dB vs big) | fixed: too quiet | 0.35 -> 0.65 |
| AuraBurst | aura equip | 9125484526 | 0.23 | Gameplay 2D | yes | 100 (-3.0 dB vs big) | ok | - |
| GeneticsBlessed | genetics roll | 9039637427 | 0.54 | Gameplay 2D | yes | 156 (+0.8 dB vs big) | ok | - |
| GeneticsBurst | genetics roll | 9125484526 | 0.23 | Gameplay 2D | yes | 100 (-3.0 dB vs big) | ok | - |
| GeneticsExplode | genetics roll | 1837830667 | 0.4 | Gameplay 2D | yes | 135 (-0.4 dB vs big) | ok | - |
| Grew | growth | 9125807054 | 1.35 | Gameplay 2D | yes | 238 (+4.5 dB vs big) | ok | - |
| GrowthSpurt | growth spurt | 9113421788 | 1.95 | Gameplay 2D | yes | 151 (+0.5 dB vs big) | ok | - |
| HofBoom | Hall of Fame | 9125484526 | 0.6 | UI 2D | yes | 159 (+1.0 dB vs big) | ok | - |
| HofFanfare | Hall of Fame | 1846263381 | 1.7 | UI 2D | yes | 78 (-5.2 dB vs big) | fixed: too quiet | 0.95 -> 1.7 |
| LevelUp | level up | 9126073001 | 3.76 | UI 2D | yes | 147 (+0.3 dB vs big) | ok | - |
| Maxed | max out | 9126073302 | 2.63 | UI 2D | yes | 113 (-2.0 dB vs big) | ok | - |
| PRBell | Powerlifting PR | 9113421788 | 1.95 | Gameplay 2D | yes | 151 (+0.5 dB vs big) | ok | - |
| PersonalRecord | new PR | 9039636793 | 0.56 | Gameplay 2D | yes | 172 (+1.7 dB vs big) | ok | - |
| PosingWin | posing / runway | 9113137529 | 0.51 | Gameplay 2D | yes | 138 (-0.3 dB vs big) | ok | - |
| QuestClaim | daily quests | 9113849579 | 1.48 | UI 2D | yes | 209 (+3.4 dB vs big) | ok | - |
| QuestComplete | daily quests | 1841173364 | 1.88 | UI 2D | yes | 161 (+1.1 dB vs big) | ok | - |
| RecordCheer | Powerlifting / Strongman record | 9113137529 | 0.51 | Gameplay 2D | yes | 138 (-0.3 dB vs big) | ok | - |
| RivalWin | rival | 1846248237 | 0.66 | Gameplay 2D | yes | 142 (+0.0 dB vs big) | ok | - |
| ShopBuy | Pump Shop / Coach Dex buy | 9113728049 | 2.6 | UI 2D | yes | 174 (+1.8 dB vs big) | ok | - |
| StorePurchase | Store purchase | 9126072697 | 2.6 | UI 2D | yes | 132 (-0.7 dB vs big) | ok | - |
| StoryVictory | trainer story | 83315768373322 | 0.9 | UI 2D | yes | 87 (-4.2 dB vs big) | fixed: too quiet | 0.55 -> 0.9 |
| StreakClaim | daily streak | 9039566006 | 3.39 | UI 2D | yes | 142 (-0.0 dB vs big) | ok | - |
| TierUnlocked | weight tier unlock | 9116684733 | 0.53 | Gameplay 2D | yes | 167 (+1.4 dB vs big) | ok | - |
| TitleUnlocked | title / Store purchase | 1841173364 | 1.88 | UI 2D | yes | 161 (+1.1 dB vs big) | ok | - |
| XmasBells | Advent / Winter Lifts | 9114826043 | 4 | UI 2D | yes | 97 (-3.3 dB vs big) | ok | - |
| ArmCountdown | arm wrestle | 9113939659 | 4 | Gameplay 2D | yes | 86 (+0.5 dB vs feedback) | ok | - |
| ArmGo | arm wrestle | 9117264449 | 0.72 | Gameplay 2D | yes | 84 (+0.2 dB vs feedback) | ok | - |
| ArmSlam | arm wrestle | 9119912410 | 1.04 | Gameplay 3D | yes | 126 (+3.8 dB vs feedback) | ok | - |
| BigRep | CRITICAL rep | 1837830196 | 0.44 | Gameplay 2D | yes | 147 (+5.1 dB vs feedback) | ok | - |
| CameraShutter | photo mode | 9113678227 | 4 | UI 2D | yes | 53 (-3.8 dB vs feedback) | ok | - |
| ChalkPuff | chalk | 9125964822 | 0.84 | Gameplay 2D | yes | 85 (+0.3 dB vs feedback) | ok | - |
| CrowdOoh | posing / power ring | 9120974378 | 0.5 | Gameplay 3D | yes | 81 (-0.0 dB vs feedback) | ok | - |
| DrinkShake | boost drink | 9114889936 | 4 | Gameplay 3D | yes | 101 (+1.8 dB vs feedback) | ok | - |
| ForgeHit | plate forge / Coach Dex | 9116750726 +1 | 0.43 | UI 2D | yes | 162 (+5.9 dB vs feedback) | ok | - |
| GeneticsClank | genetics roll | 9116750726 | 0.2 | Gameplay 2D | yes | 217 (+8.5 dB vs feedback) | fixed: too loud | 0.35 -> 0.2 |
| GeneticsDrumRoll | genetics roll | 1840444182 | 1.45 | Gameplay 2D | yes | 20 (-12.4 dB vs feedback) | fixed: too quiet | 0.35 -> 1.45 |
| GeneticsFlip | genetics roll | 9119239488 | 2.12 | Gameplay 2D | yes | 143 (+4.9 dB vs feedback) | ok | - |
| GeneticsPop | genetics roll | 9117183955 | 0.3 | Gameplay 2D | yes | 144 (+4.9 dB vs feedback) | ok | - |
| GeneticsShimmer | genetics roll | 9126073302 | 1.01 | Gameplay 2D | yes | 81 (-0.1 dB vs feedback) | ok | - |
| GeneticsSpin | genetics roll | 9126228629 | 0.29 | Gameplay 2D | yes | 101 (+1.8 dB vs feedback) | ok | - |
| GeneticsThud | genetics roll | 9119388384 | 0.55 | Gameplay 2D | yes | 69 (-1.4 dB vs feedback) | ok | - |
| GeneticsThudLow | genetics roll | 9113479635 | 0.5 | Gameplay 2D | yes | 143 (+4.8 dB vs feedback) | ok | - |
| GoodLift | Powerlifting / power ring | 9126073318 | 0.99 | Gameplay 2D | yes | 81 (-0.1 dB vs feedback) | ok | - |
| HofCheer | Hall of Fame | 9112766176 | 1.8 | UI 2D | yes | 29 (-9.1 dB vs feedback) | fixed: too quiet | 0.65 -> 1.8 |
| HofChoir | Hall of Fame | 1840524246 | 1.4 | UI 2D | yes | 24 (-10.7 dB vs feedback) | fixed: too quiet | 0.4 -> 1.4 |
| HofDrumRoll | Hall of Fame | 1845466694 | 1.0 | UI 2D | yes | 44 (-5.5 dB vs feedback) | fixed: too quiet | 0.55 -> 1 |
| HofRiser | Hall of Fame | 1837834284 | 1.35 | UI 2D | yes | 27 (-9.5 dB vs feedback) | fixed: too quiet | 0.45 -> 1.35 |
| HofThump | Hall of Fame | 1837830314 | 0.6 | UI 2D | yes | 117 (+3.1 dB vs feedback) | ok | - |
| MirrorOpen | mirror | 9116395179 | 7 | UI 2D | yes | 37 (-6.8 dB vs feedback) | fixed: too quiet: file weak | 4 -> 7 |
| OutOfStamina | stamina out | 9117018751 | 3.13 | Gameplay 2D | yes | 149 (+5.2 dB vs feedback) | ok | - |
| PosingCue | posing / runway | 9113936601 | 4 | UI 2D | yes | 55 (-3.4 dB vs feedback) | ok | - |
| PosingScore | posing / runway | 9125574158 | 0.86 | Gameplay 2D | yes | 146 (+5.1 dB vs feedback) | ok | - |
| PosingStart | posing / runway | 9042409054 | 0.3 | Gameplay 2D | yes | 58 (-2.9 dB vs feedback) | ok | - |
| PumpFull | pump full | 9126073011 | 1 | Gameplay 2D | yes | 82 (+0.0 dB vs feedback) | ok | - |
| RivalLose | rival | 101507156781402 | 0.76 | Gameplay 2D | yes | 79 (-0.3 dB vs feedback) | ok | - |
| SetComplete | every 10 reps | 9116750726 | 0.26 | Gameplay 2D | yes | 160 (+5.9 dB vs feedback) | ok | - |
| SpotBoostOn | spot (removed 6 Dec) | 9126072698 | 1.03 | Gameplay 2D | yes | 73 (-0.9 dB vs feedback) | ok | - |
| SpotPayout | spot (removed 6 Dec) | 9119217702 | 1.7 | Gameplay 2D | yes | 11 (-17.7 dB vs feedback) | fixed: too quiet | 0.22 -> 1.7 |
| StoryBattle | trainer story | 1848179903 | 0.42 | UI 2D | yes | 56 (-3.3 dB vs feedback) | ok | - |
| StoryCliff | trainer story | 9044405121 | 0.5 | UI 2D | yes | 61 (-2.5 dB vs feedback) | ok | - |
| StoryIntro | trainer story | 9045929839 | 0.5 | UI 2D | yes | 85 (+0.3 dB vs feedback) | ok | - |
| BarRattle | lifting | 9113757391 | 1.59 | Gameplay 3D | yes | 100 (+1.6 dB vs perrep) | ok | - |
| Breath | lifting (heavy) | 9113585730 +1 | 4 | Gameplay 3D | yes | 54 (-3.7 dB vs perrep) | ok | - |
| ChainRattle | Strongman | 9113763589 | 0.31 | Gameplay 3D | yes | 97 (+1.4 dB vs perrep) | ok | - |
| Clank | lifting (lockout) | 9116750726 +1 | 0.22 | Gameplay 3D | yes | 186 (+7.0 dB vs perrep) | fixed: too loud | 0.3 -> 0.22 |
| LiftGrunt | lifting voice | 9125572953 +3 | 0.77 | Gameplay 3D | yes | 53 (-3.9 dB vs perrep) | ok | - |
| PlateDrop | Powerlifting drop | 9116750726 +1 | 0.22 | Gameplay 3D | yes | 216 (+8.3 dB vs perrep) | fixed: too loud | 0.35 -> 0.22 |
| PlateKnock | lifting (per rep) | 9116717455 +1 | 0.59 | Gameplay 3D | yes | 68 (-1.7 dB vs perrep) | ok | - |
| PlateSlide | plates on/off | 9117681302 | 1.4 | Gameplay 3D | yes | 49 (-4.7 dB vs perrep) | fixed: too quiet | 0.87 -> 1.4 |
| ArmTap | arm wrestle | 15675059323 | 0.65 | UI 2D | yes | 76 (+1.4 dB vs ui) | ok | - |
| Click | UI tap | 15675059323 | 0.57 | UI 2D | yes | 66 (+0.2 dB vs ui) | ok | - |
| CourtBeep | the Court (1v1) | 9113938822 | 4 | UI 2D | yes | 57 (-1.1 dB vs ui) | ok | - |
| Denied | UI denied | 9113938822 | 4 | UI 2D | yes | 57 (-1.1 dB vs ui) | ok | - |
| DialogBlip | NPC talk (CoachDialog) | 15675059323 | 0.57 | UI 2D | yes | 82 (+2.1 dB vs ui) | ok | - |
| DialogClose | NPC talk (CoachDialog) | 9125715121 | 1.16 | UI 2D | yes | 63 (-0.3 dB vs ui) | ok | - |
| DialogNext | NPC talk (CoachDialog) | 15675059323 | 0.57 | UI 2D | yes | 69 (+0.6 dB vs ui) | ok | - |
| DialogOpen | NPC talk (CoachDialog) | 9117183955 | 0.22 | UI 2D | yes | 53 (-1.7 dB vs ui) | ok | - |
| RepTick | every rep | 15675059323 | 0.46 | UI 2D | yes | 54 (-1.6 dB vs ui) | ok | - |
| Select | UI tile | 15675059323 | 0.57 | UI 2D | yes | 63 (-0.3 dB vs ui) | ok | - |
| TabTick | UI tab | 15675059323 | 0.57 | UI 2D | yes | 70 (+0.6 dB vs ui) | ok | - |
| Whoosh | window open | 9125715121 | 1.16 | UI 2D | yes | 71 (+0.9 dB vs ui) | ok | - |
| CourtBlock | the Court (1v1) | 9114771792 +1 | 1.3 | Gameplay 3D | yes | 25 (-8.2 dB vs world) | fixed: too quiet | 0.5 -> 1.3 |
| CourtCheer | the Court (1v1) | 9120974378 +1 | 0.45 | Gameplay 3D | yes | 40 (-4.0 dB vs world) | fixed: too quiet | 0.28 -> 0.45 |
| CourtDribble | the Court (1v1) | 9113262444 +1 | 0.25 | Gameplay 3D | yes | 49 (-2.2 dB vs world) | ok | - |
| CourtDunk | the Court (1v1) | 9116750726 | 0.2 | Gameplay 3D | yes | 217 (+10.6 dB vs world) | fixed: too loud | 0.35 -> 0.2 |
| CourtOoh | the Court (1v1) | 9114010169 | 4 | Gameplay 3D | yes | 28 (-7.3 dB vs world) | fixed: too quiet: file weak | 1.8 -> 4 |
| CourtRattle | the Court (1v1) | 9125434836 | 0.5 | Gameplay 3D | yes | 59 (-0.6 dB vs world) | ok | - |
| CourtRim | the Court (1v1) | 9125782644 | 0.3 | Gameplay 3D | yes | 85 (+2.6 dB vs world) | ok | - |
| CourtShot | the Court (1v1) | 9126228629 | 0.33 | Gameplay 3D | yes | 178 (+8.9 dB vs world) | fixed: too loud | 0.54 -> 0.33 |
| CourtSteal | the Court (1v1) | 9119335569 | 1.4 | Gameplay 3D | yes | 59 (-0.6 dB vs world) | ok | - |
| CourtSwish | the Court (1v1) | 9125715121 | 0.45 | Gameplay 3D | yes | 44 (-3.2 dB vs world) | ok | - |
| CourtSwoosh | the Court (1v1) | 9125807054 | 0.7 | Gameplay 2D | yes | 234 (+11.3 dB vs world) | fixed: too loud | 1.37 -> 0.7 |
| CourtWhistle | the Court (1v1) | 9117259942 | 1.6 | Gameplay 3D | yes | 33 (-5.7 dB vs world) | fixed: too quiet | 0.85 -> 1.6 |
| DoorSlide | doors | 9114307558 | 0.29 | Gameplay 3D | yes | 42 (-3.5 dB vs world) | ok | - |
| FloorThud | lifting | 9113479635 | 0.35 | Gameplay 3D | yes | 100 (+3.9 dB vs world) | ok | - |
| ForgeClank | plate forge / Coach Dex | 9125782644 +1 | 0.27 | Gameplay 3D | yes | 75 (+1.4 dB vs world) | ok | - |
| HofFirework | Hall of Fame | 9114361763 | 0.22 | Gameplay 3D | yes | 168 (+8.4 dB vs world) | fixed: too loud | 0.35 -> 0.22 |
| HofSoulBreath | Hall of Fame | 9125632802 | 1.45 | Gameplay 3D | yes | 35 (-5.3 dB vs world) | fixed: too quiet | 0.8 -> 1.45 |
| HofSoulDive | Hall of Fame | 9125960015 | 0.33 | Gameplay 3D | yes | 232 (+11.2 dB vs world) | fixed: too loud | 0.6 -> 0.33 |
| HofSoulFlyBy | Hall of Fame | 9125959352 | 0.45 | Gameplay 3D | yes | 88 (+2.8 dB vs world) | ok | - |
| HofSoulPull | Hall of Fame | 9113069142 | 0.55 | Gameplay 3D | yes | 68 (+0.6 dB vs world) | ok | - |
| HofSoulRise | Hall of Fame | 9120733948 | 0.6 | Gameplay 3D | yes | 110 (+4.8 dB vs world) | ok | - |
| HofSoulShimmer | Hall of Fame | 1840525338 | 3.2 | Gameplay 3D | yes | 36 (-4.8 dB vs world) | fixed: too quiet | 1.84 -> 3.2 |
| HofSoulWind | Hall of Fame | 9040280284 | 0.25 | Gameplay 3D | yes | 138 (+6.7 dB vs world) | fixed: too loud | 0.35 -> 0.25 |
| PetCheer | pets | 9125994778 | 0.6 | Gameplay 3D | yes | 41 (-3.8 dB vs world) | ok | - |
| SkateGrind | skate | 9125956838 | 0.85 | Gameplay 2D | yes | 22 (-9.3 dB vs world) | fixed: too quiet | 0.3 -> 0.85 |
| SkateRoll | skate | 9125955674 | 0.18 | Gameplay 2D | yes | 44 (-3.1 dB vs world) | ok | - |
| StoneThud | Strongman | 9114036511 | 0.16 | Gameplay 3D | yes | 156 (+7.8 dB vs world) | fixed: too loud | 0.25 -> 0.16 |
| TruckCreak | Strongman | 9113969124 | 0.3 | Gameplay 3D | yes | 82 (+2.2 dB vs world) | ok | - |
| TreadmillLoop | treadmill belt | 81851406992524 (own synth) | 0.35 | Gameplay 3D | waiting for Roblox review | - | was MISSING (empty slot) | added |
| TreadmillStep | treadmill stride | 120528244186806 +2 (own synth) | 0.3 | Gameplay 3D | waiting for Roblox review | - | was MISSING (empty slot) | added |
| Gem Mine room loops (9) + cart wheels (3) | Gem Mine | 140114823578125 etc. | x1.2 | Ambience (new, 0.75) | - | - | ok | moved to the new Ambience group, same level |
| Music + XmasAreaMusic | every zone | Config.Sounds Music / XmasAreaMusic | 0.7 x MusicGain | Music 0.22 | yes | levelled 6 Dec (-23 dB vs SFX -18) | ok, under SFX | - |
