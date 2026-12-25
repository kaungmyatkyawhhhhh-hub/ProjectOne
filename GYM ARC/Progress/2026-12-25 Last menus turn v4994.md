# Last short menus turn, v4994 (25 Dec, gui-modern)
Saved, not published. Play-tested on temporary data, phone and PC size.

| What | Before (v4993) | After (v4994) |
|---|---|---|
| Word BOOSTS on its open tab, PC | 2 px from the edge | 6 px free; phone 7 to 8 px; Items tabs clean |
| Hidden button "Free 1,000 coins" rewrites its own width | jumped 169 / 170 px without end; 16 times after one size change, then Roblox cut it off | 0 at rest |
| "Can't open this" in the Christmas Pass and Starter Pack | already there (real refusals from the server, PC; Christmas Pass on phone too) | nothing changed |

- **Resize error:** "Maximum event re-entrancy depth exceeded" itself never came up in my Plays, before or after. What I measured is the loop in the same function money's error names (Dress 79). It had two causes: a rounding error, and a word and its button that grow with each other.
- My first fix only hid the loop: it ran once a frame, 204 times in 5 s. The count at rest showed it. The real fix: a button does not shrink by 1 to 5 px.
- InviteFriends still changes about 2 times a second at rest. It is bounded, and nobody sees it.
- Changed live: `UI.IconMenus`, `UI.IconMenus.Dress`. No switch. Way back: v4993, or the old lines in patches 18 and 19.

**Open: the Trainers window runs off the screen on PC** (seen at 739 x 596: X half cut on the right, bottom buttons cut). Not from this turn: also on a fresh Play, and the code is older. `TrainerClient` line 531 puts the window's corner back to top-left after `Dress` centred it, so it grows from the corner. Fix: `Dress.grow` sets the middle again inside its `fit`. Waiting for the coordinator's yes.
