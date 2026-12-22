# Coach lines: every order and joke

For build sheet section 1 (`2026-12-23 Beat Power Lifters - build sheet.md`). Written by onboarding for menus. Text only: nothing is in the place yet. Read from the place's own code on 23 Dec (Config/Onboarding, TutorialClient, NextGoalClient).

**Goal in my words:** an 8 year old looks up, knows the one next thing to do, and laughs when it's done.

## Rules
1. **Order** = at most 5 words. **Small line** under it = the count. A joke takes the order's place for about 2 s when the goal is done, then the next order comes.
2. `{curly}` = filled in by the game. `{machine}` = the machine's own name.
3. A machine name with 3 words drops "do": "Hanging Leg Raise: 10 reps".
4. On the wrong machine, the order is **"Jump off, then {machine}"**. For a 3-word name: "Jump off first!".
5. **Never order something the kid can't do now.** Not enough coins, or a boss still locked: show the order that gets him there. See "Can't do it yet".
6. No line and no joke during the growth scene, a match, a story scene or an open window. The joke waits.
7. Jokes tease the bar, the machine, the coach or a made-up boss. Never a body, never "weak", never a real player.
8. Longest order to fit on a phone: "Overhead Tricep Extension: 10 reps" (34 letters).

## Tutorial (what a new player gets today)
| Step id | When | Order | Small line | Joke when done |
|---|---|---|---|---|
| GoBench | walking there | Flat Bench: do 5 reps | 0 of 5 reps | |
| FirstLift | on the bench, no rep yet | Tap! Flat Bench: 5 reps | 0 of 5 reps | |
| FillBar | after rep 1 | Flat Bench: 4 more reps | {n} of 5 reps | The bar says ouch! |
| StopBench | plates not open yet | Flat Bench: keep lifting | New plates soon | |
| StopBench | plates ready | Tap Change Weight: add plates | {pair} LB plates ready | |
| StopBench | weight window open | Tap the {pair} LB plate | It adds 2 plates | |
| StopBench | plates on, window open | Tap Done: {weight} lb loaded | | |
| StopBench | window closed | Flat Bench: lift {weight} lb | 0 of 1 rep | That bar needs a nap! |
| StopBench | heavy lift done | Jump off the Flat Bench | | |
| GrowthSpurt1 | off a machine or on it | {machine}: do 10 reps | {n} of 10 reps | see "Growing jokes" |
| GrowthSpurt1 | growth is full | Tap GROW: reach growth 1 | Ready! | Doors, watch your heads! |
| ShopBar | has 600 coins | Dex's Shop: buy POWER BAR | 600 coins | The old bar is crying! |
| BeatNed | | Noodle Ned: win 1 lift-off | 0 of 1 win | Ned blames his shoelaces! |

- FirstLift and FillBar are one goal to the kid: 1 rep + 4 reps = "5 reps". FillBar's count starts at 1, so show steps' reps + 1.
- "GROW" must be the word on the button. Today the button says TAP TO GROW.

### Only for saves that stopped on an old step
| Step id | Order | Small line | Joke when done |
|---|---|---|---|
| Pick a muscle card | Pick 1 muscle to train | | |
| GoSquat, SquatLift | Squat Rack: do 3 reps | {n} of 3 reps | Stairs are scared now! |
| GoCrunch, CrunchLift | Crunch Bench: do 3 reps | {n} of 3 reps | The bench got crunched! |
| GoPullUp, PullUpLift | Pull-Up Bar: do 3 reps | {n} of 3 reps | Gravity wants a rematch! |
| StopSquat, StopCrunch | Jump off the {machine} | | |
| BeatBenny | Sam Sulky: win 1 match | 0 of 1 win | Sam is extra sulky now! |
| BeachChest | Flat Bench: do 10 reps | {n} of 10 reps | The bar says ouch! |
| FillSpurt2 | {machine}: do 10 reps | {n} of 10 reps | see "Growing jokes" |
| Grow2 | Tap GROW: reach growth 2 | Ready! | Doors, watch your heads! |
| All other steps | no line: they end by themselves in 1 to 2 s | | |

## After the tutorial
| Goal in NextGoalClient | Order | Small line | Joke when done |
|---|---|---|---|
| Workout: buy the bar (`forge`) | Dex's Shop: buy POWER BAR | 600 coins | The old bar is crying! |
| Workout: beat Sam (`boss`) | Sam Sulky: win 1 match | 0 of 1 win | Sam is extra sulky now! |
| Workout: growth 2, 3, 4 (`grow`) | {machine}: do 10 reps | {n} of 10 reps | see "Growing jokes" |
| Workout: free roll (`agency`) | Trainer Agency: 1 free roll | Free! | Your trainer brought snacks! |
| Workout: 3 arm wins (`opponent`) | Arm Table: win 3 matches | {n} of 3 wins | The table wants a break! |
| Workout: new plates (`forge`) | Dex's Shop: {plate} LB plates | {price} coins | Dex can't lift the box! |
| Workout done | the next order at once | | Workout done! Even Dex clapped! |
| `bench` ready | Flat Bench: lift 95 lb | 0 of 1 rep | That bar needs a nap! |
| `bench` not ready | Flat Bench: do 10 reps | {n} of 10 reps | The bar says ouch! |
| `opponent` | Arm Table: win 1 match | Next: {name} | {name} wants best of 100! |
| `boss` ready | {boss}: win 1 match | 0 of 1 win | see "Boss jokes" |
| `forge`, plates | Dex's Shop: {plate} LB plates | {price} coins | Dex can't lift the box! |
| `forge`, bar | Dex's Shop: 1 new bar | {bar}, {price} coins | The old bar is crying! |
| `record` | {machine}: lift {weight} lb | Best: {best} lb | The floor felt that one! |
| `grow`, next growth | {machine}: do 10 reps | {n} of 10 reps | see "Growing jokes" |
| growth is full | Tap GROW: reach growth {n} | Ready! | Doors, watch your heads! |
| `grow`, next Alter | {machine}: do 10 reps | {n} of 10 reps | see "Growing jokes" |
| Alter is full | Tap ALTER: reach Alter {n} | Ready! | The mirror said wow! |
| `hall` | Hall of Fame: go inside | You made it! | Your statue needs dusting! |
| `stars` | the plate or growth order it needs | For Legend star {n} | The stars want your autograph! |
| `recordHome` | Flat Bench: beat {best} lb | {left} lb to {rank} | The floor felt that one! |

### Can't do it yet
| Blocked goal | Order instead | Small line |
|---|---|---|
| short of coins for a bar or plates | {machine}: do 10 reps | {coins} of {price} coins |
| short of EXP for plates | {machine}: do 10 reps | {plate} LB plates next |
| boss needs a bigger growth | {machine}: do 10 reps | {boss} at growth {n} |
| boss needs a bigger lift total | {machine}: lift {weight} lb | {left} lb to {boss} |

Single reps pay no coins, but a finished set of 10 does (`Config/SetPay`, 6 coins a rep at a working weight), and so do new records. So "do 10 reps" is also the right order when coins are short.

## Daily and weekly
Only when the kid opens Rewards and picks one, or when nothing above is open.
| Quest id | Order | Small line | Joke when done |
|---|---|---|---|
| TotalReps | Any machine: do 150 reps | {n} of 150 reps | The machines need a holiday! |
| ChestReps | Chest machines: do 60 reps | {n} of 60 reps | The bar says ouch! |
| LegReps | Leg machines: do 60 reps | {n} of 60 reps | Stairs are scared now! |
| BackReps | Back machines: do 60 reps | {n} of 60 reps | Gravity wants a rematch! |
| ArmReps | Arm machines: do 50 reps | {n} of 50 reps | The dumbbells feel dumb! |
| Chores | Gym floor: clean 10 messes | {n} of 10 clean | So shiny! Who dropped that? |
| LiftTotal | Any machine: lift {total} LB | {n} of {total} LB, all reps | That's a lot of pizza! |
| ThreeGroups | Any machines: train 4 muscles | {n} of 4 muscles | Every machine knows you now! |
| SetPR | Any machine: beat 1 record | 0 of 1 record | The old record ran away! |
| ArmWin | Arm Table: win 3 matches | {n} of 3 wins | The table wants a break! |
| RunOneK | Treadmill: run 1 km | {n} of 1,000 m | You ran 1 km to nowhere! |
| Weekly goal | Any machine: beat your record | {left} lb to go | Dex told his mum! |

## Growing jokes
Only when a muscle group is full, not after every 10 reps. In between: "Nice! 10 more!".
| Group | Joke |
|---|---|
| Chest | The bench needs a hug! |
| Back | Gravity wants a rematch! |
| Legs | Stairs are scared now! |
| Core | The bench got crunched! |
| Shoulders | High shelves fear you now! |
| Arms | Jars open when you wave! |

## Boss jokes
| Boss | Joke |
|---|---|
| Sam Sulky | Sam is extra sulky now! |
| Zazz | Zazz dropped his mirror! |
| Chris Bumsteed | He says the table cheated! |
| Arnie Strongegger | He'll be back! Maybe Tuesday! |
| Jay Cutter | Nobody stomped today! |
| Ronnie Coldman | He's gone cold, man! |

## How the numbers work
- **"do 10 reps" is the game's own set** (`SetPay.SetSize = 10`, the "set done" beat). Use that same counter, so the order, the pop and the coins land together. It counts on one machine.
- Pick the machine for the muscle group furthest behind (ProgressClient already does: `missingGroups` + `machinesFor`). The order ends early when that group is full. The growth percentage stays in the top right card.
- `{weight}`, `{pair}`, `{best}` come from the save, never typed in.

## Not proven yet (I check these in Play)
1. **Does a new player have 600 coins at ShopBar?** By the code, probably: growth marks 400, tutorial gift 100, the first record 500, plus sets. The 750 for finishing comes after Ned. If he is short, show "{machine}: do 10 reps".
2. That each joke shows once and never covers the next order.
3. That the 34-letter order fits at 844x390.

## For the owner, not changed
Two bosses are called Jay Cutter (a real bodybuilder's exact name) and Chris Bumsteed (one letter from a real one). The lines use the game's names. If a name changes, the lines follow.
