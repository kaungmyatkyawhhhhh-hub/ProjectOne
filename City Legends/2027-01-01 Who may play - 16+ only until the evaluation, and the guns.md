# Who may play: 16+ only until the evaluation (1 Jan 2027)

Looked up after the rating form was answered. Source: [Roblox Kids and Select](https://create.roblox.com/docs/production/publishing/kids-and-select) (page of 18 Dec 2026), [Content ratings](https://create.roblox.com/docs/production/promotion/content-ratings), and the public rating of each game.

| Game | Label | Words | Who may play |
|---|---|---|---|
| Myanmar City | Minimal | Violence (Occasional/Mild) | **age-checked 16+ only** |
| Jailbreak | Mild | Violence (Repeated/Mild) | everybody |

**So players under 16, and everyone who never did the age check, can't see the game yet.** That explains a large part of the low player number; no icon or video changes it.

## What opens it for everybody (all of these)
1. The group owner's account: ID checked (18+) or face check (under 18), 2-step login on, in good standing.
2. Roblox Plus or Premium running for 2 months in a row, or a one-time fee that is paid back.
3. Questionnaire done: yes.
4. 100 different "highly engaged" 16+ players within 60 days (they spent something anywhere on Roblox lately and play our game for a while). Or the quick review: 50,000 Robux, paid back later.

Progress: Creator Hub > Myanmar City > Publish Settings > Manage Audience. Only the owner can see or do this.

## Guns
- Guns on = violence against people with real-world weapons, in every robbery: that is **repeated**, not occasional. Jailbreak says the same about itself.
- "Mild" is still allowed for every age, so guns cost no players.
- Rule: an update that changes an answer needs the form sent again. So: first change "how often" to repeated/frequent and send the form, then `Config.Guns.On = true`, then publish. Until then guns stay off for players.
- **2 Jan 2027, decided by the owner:** the form was sent again, a Roblox employee said the answer we have is right (Violence: Occasional/Mild), so **guns are ON** (`Config.Guns.On = true`). Jailbreak's public label says Repeated/Mild. Do not ask again.
