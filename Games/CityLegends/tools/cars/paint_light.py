"""The game's light turns every car colour. Never type a photo's colour in directly.   python tools/cars/paint_light.py 212 40 28
Prints which hue players will see for that paint at noon, and the number to type so that they see the hue you gave.
Measured 28 Dec 2026 on pictures of 31 cars in the game (13:00, front, side, rear) against their paint in Cars.lua: reds turn 8 to 10 degrees to pink,
dark orange (14 to 20) 6 to 8 to red, light orange 3 to 6 and yellow 7 to lemon, mid blue (214 to 219) 4 to 7 to cyan, dark blue 4 to 5 to violet.
Leave-one-out error: middle 1.0, worst 6.1 degrees (blues near 219, where the turn changes sides). New sky or light = measure again (note "2026-12-28 Car paints and the game's light")."""
import sys, math, colorsys
P = [(-9.9, -1.4), (-6.7, -5.1), (-3.4, -6.3), (-2.1, -7.4), (0.7, -8.7), (1.4, -8.8), (1.4, -8.5), (3.8, -9.6), (5.4, -10.4), (14.4, -7.8), (16.3, -8.5), (20.5, -6.4), (24.0, 1.2), (24.5, 2.8), (26.3, 5.0), (26.3, 5.9), (39.2, 7.6), (39.3, 6.4), (42.3, 7.6), (43.3, 6.8), (80.2, -1.7), (214.3, -6.7), (217.5, -3.6), (217.9, -7.4), (218.5, -5.6), (218.6, 1.7), (223.5, 4.4), (225.8, 4.6), (228.2, 5.4), (229.1, 3.9)]                      # (hue of the paint, how many degrees the picture is off)
def shift(h):
    h = (h+20)%360-20; w = [math.exp(-((x-h)/3.5)**2/2)+1e-9*math.exp(-abs(x-h)/20) for x, _ in P]; return sum(a*y for a, (_, y) in zip(w, P))/sum(w)
def need(seen):
    return min((abs((h+shift(h)-seen+180)%360-180), h) for h in (seen-14+i*.1 for i in range(281)))[1]%360
def fix(c):
    h, s, v = colorsys.rgb_to_hsv(*(x/255 for x in c)); return tuple(round(x*255) for x in colorsys.hsv_to_rgb(need(h*360)/360, s, v)) if s > .3 else tuple(c)
if __name__ == '__main__':
    c = tuple(int(x) for x in sys.argv[1:4]); h, s, v = colorsys.rgb_to_hsv(*(x/255 for x in c)); h *= 360
    print('grey, white or black: hue does not matter, light silver turns almost white: go darker' if s <= .3 else 'typed in as it is, players see hue %.0f instead of %.0f. To show %.0f type %s' % ((h+shift(h))%360, h, h, fix(c)))
