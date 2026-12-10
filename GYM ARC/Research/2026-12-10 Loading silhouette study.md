---
tags: [gymarc, research, loading]
---
# Loading silhouette: study (10 Dec)

Owner approved: show the player's own avatar on the loading screen.

## What I could find
- Two web searches, on 10 Dec, for top Roblox games that show your avatar while loading found no documented example. They only found tutorials and DevForum thumbnail threads. I did not join other games to check, so this is **not** a confirmed study of top games. The next live study should look at this (e.g. Adopt Me!, Brookhaven, Gym League).
- Technical facts (DevForum):
  - `rbxthumb://type=Avatar&id=<UserId>&w=420&h=420` works in ImageLabel.Image and ContentProvider:PreloadAsync.
  - Avatar thumbnails can stay "pending" (blank) for some users.
  - One unverified report says rbxthumb can fail on iOS.
  - So the avatar must only show once `IsLoaded`, never as a blank box.

## What we built (v3612)
- Your avatar stands on the right, above the %, 200 layout units.
- It starts as a dark navy silhouette (#0E2236). It fills to full colour and grows 0.88 to 1.0 as the bar fills (the game's "lift to grow" hook).
- No text, no new step, and it never waits on the load. It fades in (0.25 s) only once its picture is loaded; until then the screen is unchanged.
- It fades out with the picture when the live map shows, and with everything else in the final fade.

Sources: [New ContentId format for easy thumbnail loading](https://devforum.roblox.com/t/new-contentid-format-for-easy-thumbnail-loading/357335), [Avatar stuck on pending state](https://devforum.roblox.com/t/avatar-is-stuck-on-pending-state-for-avatar-thumbnail/4013636), [Loading screens docs](https://create.roblox.com/docs/players/loading-screens)
