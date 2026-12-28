"""Lexis LFA Circuit (the track package of 2012, left-hand drive): the same inside as designs/lexis_lfa.py with the real car's differences. Studied 28 Dec 2026 (links in the vault note "inside lexis_lfa_circuit").
Black suede on the dash, the spine and the seats, orange-red thread, carbon rails beside the console, darker bronze-grey metal, black grips, black carpet."""
import lexis_lfa as L
ID = 'lexis_lfa_circuit'
INK, THREAD = (30, 30, 32), (188, 50, 26)
def build(car, side=1):
    return L.build(car, side, id=ID, move=(0, .0026, .0064), seat=INK, grip=(27, 27, 29), pull=(30, 30, 32), carpet=(22, 22, 24), dash='Suede', dashcol=(33, 33, 35), seatpart='Suede', trim=(118, 111, 104), frame=(112, 104, 97), rail='Gloss', thread=THREAD, night=(20, 62, 126), look='lfaCircuit')
