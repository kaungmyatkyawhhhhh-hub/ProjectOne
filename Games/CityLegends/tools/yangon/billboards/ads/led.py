"""led.py: the picture on Myanmar Plaza's wall LED (16:9), same made-up phone brand as the billboard. Run in this folder."""
import re
src = open('ads.py', encoding='utf8').read()
exec(src[:src.index('def age(')])            # the drawing helpers only
im = photo('phone').resize((2048, 1152), Image.LANCZOS)
x0 = 1080
e = put(im, latin('NAGAR', 'ariblk.ttf', 150), x0, 250, (255, 255, 255))
put(im, latin('ONE', 'bahnschrift.ttf', 158, 6), e + 36, 250, (122, 226, 232))
d = ImageDraw.Draw(im)
put(im, word('pho_b', 190), x0, 450, (255, 206, 92))
d.rectangle([x0, 690, 1950, 695], fill=(122, 226, 232))
put(im, word('pho_c', 120), x0, 740, (232, 244, 246))
im = ImageEnhance.Contrast(im.resize((1024, 576), Image.LANCZOS)).enhance(1.08)
im.save('../../../../imports/billboards/plaza_led.png'); im.save('out/plaza_led.png'); print(im.size)
