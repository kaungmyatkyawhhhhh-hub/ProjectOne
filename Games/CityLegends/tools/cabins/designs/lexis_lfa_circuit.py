"""Lexis LFA Circuit (the track package of 2012, left-hand drive): the same inside as designs/lexis_lfa.py with the real car's differences. Studied 28 Dec 2026 (links in the vault note "inside lexis_lfa_circuit").
Black suede on the dash, the spine and the seats, orange-red thread, carbon rails beside the console, darker bronze-grey metal, black grips, black carpet."""
import lexis_lfa as L
ID = 'lexis_lfa_circuit'
INK, THREAD = (47, 47, 50), (188, 50, 26)
def build(car, side=1):
    return L.build(car, side, id=ID, move=(0, .0026, .0064), seat=INK, grip=(27, 27, 29), pull=(30, 30, 32), carpet=(22, 22, 24), dash='Suede', dashcol=(42, 42, 45), trim=(130, 121, 113), tusk=(136, 132, 128), frame=(114, 104, 96), paddle=(196, 194, 190), rail='Gloss', thread=THREAD, night=(20, 62, 126), look='lfaCircuit')
