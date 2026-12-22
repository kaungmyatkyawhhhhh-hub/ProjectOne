# Publish check: the first ten minutes (v4733)

Checker: onboarding session. Studio Play on temporary data, screenshots only, nothing edited or saved.
**Verdict so far: NOT READY.** One blocker. Only the new-player run on PC with the old look is done.

## Run 1: new player, PC, new look off

| What | Result |
|---|---|
| Loading walk-in, NPCs dressed, no tutorial before PLAY | PASS (except MoneyCoach, below) |
| Camera after PLAY, body, head, clothes, guide, screen | PASS (176 PASS, 0 FAIL) |
| Reps in the tutorial | PASS: bench 12 of 12, squat rack 10 of 10 paid |
| Head after a machine | PASS |
| First growth, by normal play | Grows, but see the BLOCKER |
| Shop: POWER BAR bought for 600 coins | PASS |
| Noodle Ned | F works and he is beaten. Only tried after a Doctor-made second growth had ended the tutorial, so the tutorial's own Ned step still needs a clean run |
| Free trainer roll (Coach Lou) | PASS |
| Paid 2X EXP, money's own test | PASS: x2.03 for 898 s; the same receipt twice adds nothing |
| Lighting group in the main hall | PASS: at least half the lamps on in all 4 parts, fill 0.86 |
| Server script errors | 0 |

## Faults

| Grade | Fault | Goes to |
|---|---|---|
| **BLOCKER** | After a Growth Spurt your trainer is invisible until you next use a machine (2 of 2). Benny, the next boss, was invisible for minutes too. Cause in `GrowthFX`: it saves "hidden" as their normal look and puts that back last. Benny's link to it is read from the code, not watched | gui-modern |
| UGLY | Growth Spurt 1 is ready while you are on the squat rack, but nothing on screen says so. The card is hidden while lifting and comes back when you get off. A child who keeps lifting is not told to stop | coordinator |
| UGLY | About 5 s after the bench the tutorial line fades: no arrow, no GO button, only the small card top right | coordinator |
| UGLY | GO TO NED puts you beside Ned, but the prompt in view is a biceps machine's TRAIN (E); Ned's F was not visible in the pictures | coordinator |
| UGLY | Coach Dex's SKIP button covers the words GROWTH SPURT 3 on the card | gui-modern |
| UGLY | Squat rack: once plates are on, the plate hides the whole player | lifting |
| UGLY | After getting off the biceps machine its weight stack stands between the camera and the player | lifting |
| UGLY | The squat pit is very dark and the right wall is a flat black slab | coordinator (lighting) |
| UGLY | "UNTRAINED" over your head overlaps the bench's "Mid Chest 53%" diamond | gui-modern |
| UGLY | Neighbouring benches' plates and bars cut through your bar | lifting |
| UGLY | First spawn: the short floor arrow points left while the bench is straight ahead | onboarding (mine) |
| SMALL | MoneyCoach has no dressed body during loading; fine after PLAY | coordinator (bodies) |
| SMALL | Round floor shadows with nobody above them in the menu shots | coordinator |
| SMALL | Squat weight jumps from 45 to 255 lb within 10 reps: meant? | lifting |
| SMALL | Tap-hand stays up while the plate picker is open; "Press SPACE to leave to keep going"; music button cut at its right edge | gui-modern |
| SMALL | Ned's card says +250 coins while the counter rose by 1,000 (other rewards may have landed at the same time) | coordinator |
| SMALL | `ServerStorage` still holds 16 old backup folders; 150,172 instances in all | coordinator |

## Not checked yet
- Phone size, graphics 1 (above all the Pro side), a returning player with an old save.
- The new look, in every changed window.
- Shop texts for the Starter Pack, North Star and Saturday.
- The bosses add-on, a heavy cable machine, an arm-wrestling match, NPCs walking.
- The tutorial's Ned step in a clean run.
- Cannot be proven in Studio: thumb stick and jump button on a real phone.
