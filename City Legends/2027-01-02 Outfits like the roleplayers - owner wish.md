# Outfits like the roleplayers (owner, 2 Jan 2027)

"we need to make our outfits like these roleplayers, cuz they would love it" ([video](https://vt.tiktok.com/YSJaJ8F2Vu/), 18.6 s, one figure turning round).

**What makes it look good (seen in the frames):** the shirt is plain. The gear on top is real 3D:
- navy field hat with a wide brim, one side curved up, small badge in front; dark wrap-round glasses; dark red scarf at the neck
- light blue-grey shirt, sleeves to the wrist, a patch on each upper arm
- black vest with rows of pouches, a hand radio with a long aerial on the left chest; on the back a white plate POLICE
- black belt with pouches all round, a flat pouch low in front, a holster strapped to the leg with two bands
- navy trousers tucked into tall black laced boots

**Ours today:** fire, courier and police clothes are only printed shirts and trousers.

**Rules:** own design, made-up department (MM Police), our own badge: the shield in the video looks like a real force's, so never copy it. Works on the player's own avatar (gear sits over it). Ranks: more gear with each rank. First one set (police patrol), then the others.

# Icon and thumbnail click test (owner, same day)
"create and send of a bunch of agents that are on the roblox app / website, scrolling through the recommended games … dont tell them anything about our game, track what each agent clicks on first and plays, improve my icons and thumbnails based on this data. Use fresh agents and repeat until our game gets the highest play. we need the best style too". Done on copied pages with the real rivals' pictures (see the results note), never on the live site: plays by bots would be fake plays.

## Owner on the test page (2 Jan): "The others are clearly better"
He compared our live $110K / $6.4M picture with the rivals. What theirs have and ours has not:
- one moment in one real-looking place, not two halves, no money words, no cut-out figures on a flat background;
- the car big, low camera, sliding; wet road with reflections, spray, blur; people leaning out; police right behind;
- depth: haze, a sky, lights that fall on the car.
Rule: a thumbnail or icon goes to him only after it stands beside the best three rivals at tile size and holds up.

## Owner on a Yangon competitor (2 Jan): "their games suck but the best aspect of their game is the icons and thumbnails. and for us, its the opposite"
Cut-up Yangon (page showed 85% likes, 0 active). What its pictures do:
1. Photos from inside the game, not collages: what you see is what you get.
2. One Yangon moment everybody here knows: tea shop with plastic chairs under the trees, a line of parked cars, a police car at the edge, a yellow supercar squeezing through.
3. One strong light: low orange sun in beams / white workshop lamps / night with yellow street lamps.
4. The view stands IN the scene: over a bonnet, from the driver's seat, from above in the workshop. Something close, something in the middle, something far.
5. The same drawn logo in the same corner on all of them: one set.
Weak in theirs (don't copy): almost black night picture, empty workshop, small dull car, real makers' badges, "EARLY ACCESS" in red, no people, no action.
Ours: the same honesty with more: our own streets in film mode, low sun or wet night, a big car in action, people with feeling, our logo small in one corner. Never their places, words or logo.
Round 2 of the click test gets a group "photo from our game" beside the 3D renders.

# Built: the police uniform (2 Jan, in version 3691)
- Model 113926414178059, pictures 106068850921042 / 73868375372478 / 108943811551446; shirts 116504710247369 (rank 1), 119086952891361 (3), 130971948665518 (5), trousers 127445366849472. Parts in `ReplicatedStorage.WorkKit.Outfit37`, made by `tools/outfits/OutfitKit.luau`.
- Rank 1 hat, belt, vest. Rank 3 also leg holster and glasses. Rank 5 also scarf. About 6,000 triangles. Code: `shared/Outfits.lua`, `server/WorkWear.lua` (on foot), `client/DriverBody.lua` (behind the wheel: no hat, belt or holster).
- **A driving player has no character on the server** (`server/OnFoot`): the driver you see is `DriverBody`. New clothes need both places.
- Imported parts face backwards: turn them 180 degrees in the weld.
- Seen at rank 5, on foot and in the car. Not seen: ranks 1 and 3, walking legs against the holster, clothes back after quitting.
- Next in the same way: fire, courier, electrician.
