# The owner's big list, 26 Dec 2026, night

Four messages in one evening. The words are kept whole; the table says where each part stands.

> "Do a full sound audit of my entire game. Rebuild the sounds in my game using real recordings from the Pro Sound Effects library on roblox. Use them by ID, no uploads. Stack 7 layers: Shot(3): a sharp snap, a body that fits the theme, a sub thump. Hit(4): A big impact, a texture, and a spray and one signature sound that matches the {guns theme} ( fire = crackle, ice = crunch, slime = splat). Keep the shot short if it fires fast. Then have a second AI Blind-test old vs new and keep the winner. Research how the best Roblox games make their maps feel alive, study environmental animations, ambient sounds, particle effects and small details that react to players then apply those same techniques to my games without hurting the performance. Swarm tasks [...] one lead agent orchestrate the work and integrate everything. Research how Pixar uses color to guide attention. Apply those techniques whenever my Roblox game needs visual improvement like my map, UI or VFX. Stop my sounds from getting annoying. Have it randomize the pitch of every hit , footstep, and pickup between 0.92 and 1.08. so the same sound never plays exactly the same way twice. For 30 second cinematic trailer, have it build custom character animations, scripted camera movements and cinematic shots, showcasing my game's best features and open my browser and use suno ai to generate a custom soundtrack for my roblox trailer. and lastly, this is the invisible tutorial test. temporarily remove every tutorial popup, directional arrow, and instruction from my game, then have three sonnet subagents independently analyse my spawn and determine where theyre supposed to go, then adjust the lighting, pathways and landmarks, and environmental cues until they all agree."

> "Also for sounds, do not replace the custom car sounds since they were was handpicked. Also if a sound is from real life, then find the real life audio, then get it into the game because ai-produced-audio is inaccurate and bad quality."

> "1. Upgrade the entire rendering pipeline to AAA standards. Implement HDRI-based image lighting, physically based materials with normal and roughness maps, realistic contact shadows, atmospheric depth, physically accurate reflections, cinematic tone mapping, subtle bloom, temporal anti-aliasing, velocity-based motion blur, and any other relevant post processing techniques. Apply these consistently across every object in the scene. Preserve gameplay and optimise for real-time performance."

> "can PBR Textures make our game better"

> "Find high quality github repos and professional techniques related to whatever workflow we're trying to build, then have it combine the best methods into a custom workflow then one project and one reference to test that workflow and good feedback everytime a output falls short. the first session might take a while but we're training a reuseable workflow that improves the quality of every future project."

| Part | Note | Stands at (27 Dec, early) |
|---|---|---|
| Sound: audit, real recordings, layers, pitch, blind test | [[2026-12-26 Sound - the plan]], `tools/sound/README.md` | 39 events from real recordings, repaired after two checks, **all still switched off** until heard. Blind test tool ready (`tools/sound/blind.py`, 25 pairs, tested with a made-up recording). Next: Studio |
| Map feels alive | [[2026-12-26 Living map - study and build list]] | code, crow and leaf models done and checked by somebody else outside Studio (a hiccup now costs 0.2 s, was 3.7 s). Not seen in Studio |
| Colour that guides the eye | [[2026-12-26 Colour that guides the eye - Pixar study]] | changes built and tested outside Studio: one green for the goal, one green button per page, quieter city lights. Pictures old and new to come |
| Light, reflections, post effects | [[2026-12-26 Rendering - what Roblox can do and what we do]] | `Look27` built and switched by one attribute, not seen in Studio yet. Two real skies need the owner's yes |
| Real materials on the famous places | [[2026-12-26 Real materials on the famous places]] | tool ready for 405 sure pieces; Bogyoke Market first |
| Invisible tutorial test | [[2026-12-26 Invisible tutorial - test]] | ready, waits for a Studio turn |
| Trailer, 30 seconds | [[2026-12-26 Trailer - storyboard 30 seconds]], `tools/trailer/README.md` | filming tool done: 14 shots, 5 own animations, tested outside Studio. Shots 6 and 7 need a version newer than 2987. Music: "Night drive", chosen by Claude on autopilot, 27 Dec; the song for the advert needs Suno's paid plan (the owner's step) |
| Reusable workflow: reference, judge, feedback, lesson | skill `Brain/Skills/reach-the-reference` | tested on The Central's shop corner, three rounds: the colours now match the photo, round 3 against 2 was a tie. Four new lessons in the skill. The model is uploaded, not in the game yet |

Fixed rules out of this: handpicked car sounds are never touched; real things get real recordings; pitch of hits, footsteps and pickups 0.92 to 1.08, never the same twice.
