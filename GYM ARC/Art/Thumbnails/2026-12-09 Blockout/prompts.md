# Prompts (9 Dec 2026 blockout thumbnail)

## Gemini, pass 1 (attachments: 1 blockout_v2.png, 2 V2_7ft_gift.jpg = style, 3 ref_our_avatar_xmasA.jpg = our avatar)
Make a Roblox game thumbnail, 16:9, 1920x1080.
IMAGE 1 is the grey blockout: keep its EXACT camera, composition, poses and sizes. The big character on the right is pressing a giant barbell over his head; the small character on the left behind him has both hands on his cheeks.
IMAGE 2 is the STYLE to copy exactly: bright saturated blue sky with white light rays bursting from behind the hero, glossy toy-like Roblox characters, clean bold outlines, sparkles, light snow drifts, snowflakes. Same rendering, same colours, same character look.
IMAGE 3 shows our character: Roblox avatar with brown messy hair, a white tank top, black shorts, warm peach-tan skin, big smooth rounded toy-like muscles.
Make it:
- The HERO (right, big): our character, huge and muscular, a SMUG confident smirk with one eyebrow raised, looking at the camera, Santa hat. He is pressing a HUGE barbell overhead. The bar BENDS down at both ends under giant stacked black and gold weight plates (5 plates each side). Golden glow behind the plates.
- The floor under his feet CRACKS: big cracks, flying rock chunks and dust puffs.
- 3 bright gold "+1" stickers with sparkles pop around the plates (white outline). No other text, no logo, no letters anywhere else.
- The RIVAL (left, smaller, further back): same kind of Roblox avatar but slim, SHOCKED face (wide eyes, open mouth), hands on cheeks, Santa hat, two white shock marks above his head.
- Speed lines around the barbell, bright blue sky, a few clouds, white snow ground.
- Keep the top-left corner calm sky (a logo goes there later) and nothing important in the bottom 15%.
Roblox characters only, never realistic people. Not soft, not slimy: rigid things look rigid.

Result: gemini_v1.jpg kept the blockout layout, smug hero, shocked rival, cracks and +1s, but it was flat 2D with small plates and a straight bar. A "keep EXACT, change ONLY" follow-up was refused; a simpler retry lost the blockout framing (hero centred). So the finish moved to ChatGPT.

## ChatGPT pass (attachments: 1 gemini_v1.jpg, 2 V2_7ft_gift.jpg = style, 3 blockout_v2.png)
Create an image, 16:9 landscape. Remake IMAGE 1 (a Roblox game thumbnail) keeping its EXACT layout, poses, faces, camera, sky, snow, cracks, dust and the three gold "+1" stickers. Change ONLY:
1. Rendering: glossy 3D toy-like Roblox characters exactly like IMAGE 2 (soft 3D shading, shiny smooth plastic skin, rounded 3D muscles, same bright blue sky with white light rays). No flat 2D cartoon outlines.
2. The barbell is like the grey blockout IMAGE 3: GIANT. A thick stack of 5 huge black-and-gold plates on each side, the outer plates as tall as the hero's whole torso, and the bar clearly BENDING down at both ends under the weight.
3. The shocked kid on the left is smaller (about 60% size) and further back in the snow.
No other text, no logo. Keep the top-left corner as calm sky. Roblox characters only.
-> chatgpt_v1.png (first try). Logo added in code (finish.py): red xmas logo, 22% width, top-left.
