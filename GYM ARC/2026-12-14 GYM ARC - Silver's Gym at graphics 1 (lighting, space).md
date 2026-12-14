# Silver's Gym at graphics 1: why it looks bright and open (14 Dec 2026)

**Video:** youtube.com/watch?v=vAa2-Kmo3n0, "Trying to get max level (40) in Silver Gym [Part 1]", 15 min, phone, graphics 1.
- The frames were downloaded with yt-dlp (video only). The audio download was blocked, so the sound was not studied.
- Sheets are in [[refs_2026-12-14_silvers_g1]].

## What the frames show
- **Floor:** mid-tone warm grey concrete with a texture, clearly lighter than the walls (e.g. 0:15-1:15, 2:45-4:55, 8:05-10:35). Orange-brown wood lifting platforms sit on it, and yellow/black hazard lines mark the edges.
- **Walls and ceiling:** dark grey with black machines, but the light floor carries the frame, so nothing reads as a black hole.
- **Lamps:** white ceiling strip lights show as bright shapes (11:45). There are no lamp pools at graphics 1, and the room doesn't need them.
- **Space:** wide open floor, few props between machines, daylight through windows (5:05, 13:15 wide views).
- **Camera:** mostly close over the shoulder on the lift, with the floor filling the bottom half of the screen.

## What we changed (v3847)
- **Why ours looked dark:** near-black floors (25272a tile, 1d1f22 zone mats), dark walls (3a3c40) and a near-black ceiling (17191c). It only worked with lamp pools, which graphics 1 never draws.
- **Also:** Studio's graphics slider does NOT change UserGameSettings.SavedQualityLevel, which stayed at 10. So the owner never saw the low-end fix in Studio Play. Judge low graphics by changing surfaces, not only through the low-end script.
- **Surfaces, for everyone,** inside Gym/ProGym (old colour kept in the `Was14DecColor` attribute on each part):
  - GA_GymFloorTile floors → b9b5ae. The tile texture is dark, so the base colour must be light.
  - ZoneMats → 4f4d4a.
  - Concrete walls 3a3c40 → 6b6a67 (79 parts).
  - Ceiling 17191c → 34363a.
  - Beams, machines and the brass accent stay black/brass.
- **Low end:** phoneAmbient 190,187,182, phoneExposure +0.15. PhoneGrade contrast 0.12, saturation 0.1, tint 255,252,248. The low-end floor lift is switched off (`if false and`), since the floors are lighter now.
- **Checked:** in Edit at Studio graphics 1, same views before/after (owner's PR Bell view, the hall and the Pro machines). Not checked at max graphics with all lamps: may look brighter there.
- **Rule change:** the "matte black floor" part of the late-night look is replaced by "light concrete floor, dark machines" (owner: Silver's Gym is the benchmark, "i feel suffocated").

## Not done here
- Gym ambience sounds (the owner likes Silver's: the gym feels alive, but no screaming sounds).
- Lifting visuals (owner: Silver's lifting visuals look clean, premium, vibey, chill, addictive). Both handed to their own sessions.
