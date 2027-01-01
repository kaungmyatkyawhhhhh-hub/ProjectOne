"""Our own map pictures: shapes below -> one sheet map_icons.png, 128 px cells, 8 across. python make_sheet.py
Each picture: full colour, dark outline round its silhouette, no tile. Robberies also in red (being robbed) and grey with a clock (closed)."""
import os, subprocess, json, tempfile
import numpy as np, cv2
from PIL import Image
H = os.path.dirname(os.path.abspath(__file__)).replace("\\", "/")
CHROME = "C:/Program Files/Google/Chrome/Application/chrome.exe"
K = "#1b2029"
def g(a, b, i): return f'<linearGradient id="{i}" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="{a}"/><stop offset="1" stop-color="{b}"/></linearGradient>'
def r(x, y, w, h, f, rx=0, e=""): return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{rx}" fill="{f}" {e}/>'
def p(d, f, e=""): return f'<path d="{d}" fill="{f}" {e}/>'
def c(x, y, q, f, e=""): return f'<circle cx="{x}" cy="{y}" r="{q}" fill="{f}" {e}/>'
def l(d, s, w, e=""): return f'<path d="{d}" fill="none" stroke="{s}" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round" {e}/>'
LN = f'stroke="{K}" stroke-width="4" stroke-linejoin="round"'
def note(x, y, w, h, a=0): return f'<g transform="rotate({a} {x+w/2} {y+h/2})">' + r(x, y, w, h, "#6fd36a", 2, LN) + c(x+w/2, y+h/2, h*.24, "#eafbe0") + '</g>'
def car(body, dark, top=""):
    return (top + p("M25 46 L33 24 Q35 19 41 19 H59 Q65 19 67 24 L75 46 Z", dark, LN) + p("M33 43 L39 27 H61 L67 43 Z", "#bfe6ff") + p("M33 43 L39 27 H47 L41 43 Z", "#eef9ff")
        + r(15, 74, 17, 14, "#14171d", 4) + r(68, 74, 17, 14, "#14171d", 4) + r(9, 43, 82, 36, body, 11, LN) + r(13, 45, 74, 6, "#ffffff", 3, 'opacity=".38"')
        + r(15, 54, 17, 11, "#fff6c4", 4, LN) + r(68, 54, 17, 11, "#fff6c4", 4, LN) + r(38, 57, 24, 12, "#20252f", 3))
I = {}
# ---- robberies
I["bank"] = p("M50 9 L93 35 V42 H7 V35 Z", "url(#gold)", LN) + c(50, 30, 7, "#8a5a10") + r(13, 42, 74, 36, "#9a7448") + "".join(r(x, 43, 12, 34, "url(#cream)", 1, LN) for x in (16, 44, 72)) + r(8, 77, 84, 13, "url(#gold)", 2, LN)
I["gem"] = p("M27 16 H73 L94 42 L50 91 L6 42 Z", "#18b9ee", LN) + p("M27 16 L36 42 H6 Z", "#8be9ff") + p("M27 16 H73 L64 42 H36 Z", "#d3f8ff") + p("M73 16 L94 42 H64 Z", "#55d3fb") + p("M6 42 H36 L50 91 Z", "#22c6f6") + p("M36 42 H64 L50 91 Z", "#61dcff") + p("M64 42 H94 L50 91 Z", "#0b86c4") + l("M27 16 H73 L94 42 L50 91 L6 42 Z M6 42 H94 M27 16 L36 42 L50 91 L64 42 L73 16", K, 2.6)
I["drop"] = note(20, 17, 30, 20, -18) + note(49, 15, 30, 20, 14) + l("M33 44 Q34 23 50 23 Q66 23 67 44", "#5a3413", 7) + r(7, 38, 86, 50, "url(#bag)", 15, LN) + r(23, 39, 9, 48, "#6d3d14") + r(68, 39, 9, 48, "#6d3d14") + l("M14 48 H86", K, 3.5) + r(44, 44, 12, 13, "#ffd75a", 3, LN)
I["atm"] = r(17, 7, 66, 72, "url(#atm)", 7, LN) + r(25, 15, 50, 25, "#0d3557", 3, LN) + r(29, 19, 42, 9, "#63e0ff", 2) + "".join(c(x, y, 3.4, "#f4f8ff") for x in (31, 41, 51) for y in (48, 57)) + r(60, 46, 15, 6, "#ffd75a", 2) + r(23, 64, 54, 9, K, 2) + r(30, 68, 40, 25, "#74d86c", 2, LN) + c(50, 81, 6.5, "#eafbe0")
I["truck"] = r(5, 22, 58, 52, "url(#army)", 5, LN) + p("M63 34 H80 Q84 34 86 38 L95 55 V74 H63 Z", "#49734f", LN) + p("M69 40 H79 L86 54 H69 Z", "#bfe6ff", LN) + r(13, 31, 42, 11, "#15301d", 2) + "".join(r(x, 31, 3.4, 11, "#a9c7a0") for x in (20, 29, 38, 47)) + p("M34 47 L46 51 V58 Q46 67 34 71 Q22 67 22 58 V51 Z", "#ffcf45", LN) + "".join(c(x, 76, 11, "#14171d") + c(x, 76, 5, "#aab4c2") for x in (23, 78))
I["lights"] = p("M43 47 L60 4 Q84 11 96 40 L54 60 Z", "#ffe45c", LN) + p("M47 47 L66 17 Q78 24 84 37 L53 55 Z", "#fff8c9") + '<g transform="rotate(-45 40 60)">' + p("M45 43 L62 36 V84 L45 77 Z", "#c5ccd6", LN) + r(3, 47, 43, 26, "url(#torch)", 6, LN) + r(23, 51, 11, 8, "#ff9a3c", 3) + r(8, 66, 33, 4, "#0e1218", 2) + '</g>'
ROBS = list(I)
# ---- places
I["police"] = p("M50 5 L62 15 L79 13 L83 30 L94 43 L85 58 Q81 80 50 95 Q19 80 15 58 L6 43 L17 30 L21 13 L38 15 Z", "url(#blue)", LN) + p("M50 25 L57 41 L74 43 L61 54 L65 71 L50 62 L35 71 L39 54 L26 43 L43 41 Z", "#ffd75a", f'stroke="{K}" stroke-width="3" stroke-linejoin="round"')
I["prison"] = r(8, 23, 84, 67, "#a5adb9", 2, LN) + "".join(r(x, 11, 18, 17, "#c8cfd8", 1, LN) for x in (8, 41, 74)) + r(25, 38, 50, 39, "#1a2233", 3, LN) + "".join(r(x, 38, 6, 39, "#ff9640", 1) for x in (33, 47, 61)) + r(25, 54, 50, 5, "#ff9640")
I["hideout"] = p("M4 42 L50 10 L96 42 V90 H4 Z", "#6b4a8f", LN) + p("M4 42 L50 10 L96 42 L90 49 L50 22 L10 49 Z", "#ff7a3d", LN) + r(20, 50, 60, 40, "#15101f", 2, LN) + "".join(r(22, y, 56, 6, "#b9a7d6") for y in (52, 60)) + p("M36 90 V76 H64 V90 Z", "#ffd75a") + r(38, 73, 24, 8, "#ffe99a", 2)
I["guns"] = p("M4 26 H86 L96 31 V49 H62 Q60 62 50 62 H39 L34 87 Q33 91 29 91 H13 Q9 91 10 87 L18 50 H4 Z", "#8fa1ba", LN) + p("M20 51 H36 L29 87 H14 Z", "#c9803a", f'stroke="{K}" stroke-width="3"') + r(8, 29, 76, 7, "#dbe5f2", 2) + r(56, 40, 16, 5, K, 2) + p("M43 51 H56 Q55 57 49 57 H42 Z", K) + r(78, 19, 8, 8, "#8fa1ba", 1, LN) + r(7, 19, 9, 8, "#8fa1ba", 1, LN)
I["home"] = r(68, 14, 12, 24, "#b5623b", 1, LN) + p("M16 46 L50 18 L84 46 V90 H16 Z", "#fff0cf", LN) + p("M50 7 L97 47 L89 56 L50 24 L11 56 L3 47 Z", "#2f8cf0", LN) + r(41, 60, 18, 30, "#8a5326", 2, LN) + r(23, 56, 13, 13, "#ffd75a", 1, LN) + r(64, 56, 13, 13, "#ffd75a", 1, LN)
I["cars"] = car("#16b8a6", "#0f8577")
I["fuel"] = l("M62 41 H72 Q77 41 77 47 V69 Q77 78 83 78 Q89 78 89 70 V38 L77 26", K, 11) + l("M62 41 H72 Q77 41 77 47 V69 Q77 78 83 78 Q89 78 89 70 V38 L77 26", "#aeb8c6", 5) + r(14, 9, 50, 78, "#ff8a1f", 7, LN) + r(17, 12, 7, 72, "#ffc078", 3) + r(23, 19, 32, 24, "#e8f7ff", 3, LN) + p("M39 51 Q51 65 39 75 Q27 65 39 51 Z", "#fff") + r(7, 84, 64, 9, "#5d6878", 2, LN)
I["mall"] = l("M52 34 Q52 12 66 12 Q80 12 80 34", K, 9) + l("M52 34 Q52 12 66 12 Q80 12 80 34", "#ffe08a", 4) + p("M44 31 H88 L94 84 H40 Z", "#ffc531", LN) + l("M19 46 Q19 24 34 24 Q49 24 49 46", K, 9) + l("M19 46 Q19 24 34 24 Q49 24 49 46", "#ffd0ea", 4) + p("M11 42 H57 L63 92 H5 Z", "#f0479d", LN) + p("M11 42 H21 L17 92 H5 Z", "#ff8bc6")
I["pagoda"] = p("M50 3 L55 26 Q57 42 69 53 Q78 62 80 71 H20 Q22 62 31 53 Q43 42 45 26 Z", "url(#gold)", LN) + l("M42 35 H58 M37 46 H63 M29 58 H71", "#a86a0c", 3.5) + r(13, 69, 74, 11, "#ffd24a", 2, LN) + r(4, 79, 92, 12, "#fff3d0", 2, LN) + p("M50 8 L52 26 Q50 44 36 58 L29 66 Q36 46 46 30 Z", "#fff3b0", 'opacity=".75"')
I["bridge"] = l("M4 64 Q24 56 30 15 Q50 74 70 15 Q76 56 96 64", K, 9) + l("M4 64 Q24 56 30 15 Q50 74 70 15 Q76 56 96 64", "#ffb347", 4.5) + l("M40 41 V66 M50 47 V66 M60 41 V66", "#ffb347", 3) + "".join(r(x, 10, 11, 76, "#e9573f".replace("e9573f", "f08a3c"), 2, LN) for x in (25, 64)) + r(3, 62, 94, 12, "#dfe6ee", 2, LN) + p("M3 84 Q14 78 25 84 T47 84 T69 84 T97 84 V94 H3 Z", "#35a8f2", LN)
I["hall"] = r(40, 15, 20, 30, "#f6ead2", 1, LN) + p("M37 17 L50 2 L63 17 Z", "#3fa08a", LN) + c(50, 28, 6, "#fff", f'stroke="{K}" stroke-width="3"') + p("M6 46 L50 34 L94 46 V90 H6 Z", "#d98a5b", LN) + r(6, 45, 88, 8, "#f6ead2", 1, LN) + "".join(p(f"M{x} 90 V68 Q{x} 60 {x+7} 60 Q{x+14} 60 {x+14} 68 V90 Z", "#4a2c26") for x in (14, 34, 53, 72))
I["park"] = r(43, 58, 14, 34, "#8a5a2c", 2, LN) + p("M50 5 Q69 4 73 20 Q93 22 90 42 Q92 62 70 64 Q50 73 31 64 Q8 62 10 42 Q7 22 27 20 Q31 4 50 5 Z", "#35b04a", LN) + p("M47 12 Q33 13 32 27 Q16 28 18 42 Q34 40 47 12 Z", "#8be07c")
I["hotel"] = r(4, 17, 11, 73, "#8a5326", 2, LN) + r(86, 48, 10, 42, "#8a5326", 2, LN) + r(10, 52, 80, 25, "#7a5cf0", 4, LN) + r(18, 34, 27, 20, "#fff", 7, LN) + p("M43 54 V45 Q43 39 50 39 H78 Q88 39 88 50 V54 Z", "#a893ff", LN)
I["service"] = '<g transform="rotate(45 50 50)">' + p("M39 42 Q24 34 28 15 Q31 5 40 1 V19 L50 25 L60 19 V1 Q69 5 72 15 Q76 34 61 42 V88 Q61 99 50 99 Q39 99 39 88 Z", "#b9c4d2", LN) + r(45, 44, 5, 40, "#eef3f8", 2) + c(50, 88, 4.6, K) + '</g>'
I["customs"] = c(80, 16, 8, "#4be3ff") + c(91, 31, 5, "#ff5fc4") + c(92, 9, 4, "#ffd75a") + r(36, 10, 20, 15, "#e8edf3", 3, LN) + p("M25 37 Q27 24 46 24 Q65 24 67 37 Z", "#c6ced9", LN) + r(22, 36, 48, 57, "#e33fb0", 6, LN) + p("M22 52 L70 70 V84 L22 66 Z", "#4be3ff") + r(27, 39, 6, 50, "#fff", 3, 'opacity=".5"')
I["camera"] = r(44, 58, 12, 36, "#8d98a8", 2, LN) + r(8, 17, 84, 45, "#f4c52c", 7, LN) + r(13, 20, 74, 5, "#fff0a8", 2) + c(37, 41, 15, "#1b2029") + c(37, 41, 9, "#49c9ff") + c(33, 37, 3.5, "#fff") + r(62, 32, 20, 18, "#fff", 3, LN)
I["ramp"] = p("M4 88 L80 42 Q88 38 91 47 V88 Z", "#ff8a1f", LN) + "".join(p(f"M{x} {y} L{x+13} {y-8} V88 H{x} Z", "#fff") for x, y in ((28, 74), (54, 58))) + l("M4 88 L80 42 Q88 38 91 47 V88 Z", K, 4) + p("M22 50 L46 29 L39 21 L70 10 L62 42 L54 36 L30 58 Z", "#5be0ff", LN)
I["board"] = l("M28 22 H11 Q11 47 32 47 M72 22 H89 Q89 47 68 47", K, 12) + l("M28 22 H11 Q11 47 32 47 M72 22 H89 Q89 47 68 47", "#f2b01e", 5) + p("M25 9 H75 Q76 54 57 60 V75 H43 V60 Q24 54 25 9 Z", "url(#gold)", LN) + r(28, 74, 44, 17, "#6b4322", 3, LN) + p("M32 14 H42 Q40 40 47 55 Q32 47 32 14 Z", "#fff6c0", 'opacity=".8"')
I["crate"] = r(8, 20, 84, 68, "#b97a35", 3, LN) + r(8, 20, 84, 14, "#dda257", 2, LN) + r(8, 74, 84, 14, "#dda257", 2, LN) + p("M12 74 L78 34 H90 L24 74 Z", "#dda257", LN) + r(42, 44, 16, 17, "#566173", 2, LN)
I["race"] = r(11, 7, 9, 87, "#b0b9c6", 3, LN) + p("M20 12 Q38 3 56 12 T93 12 V60 Q74 69 56 60 T20 60 Z", "#fff", LN) + "".join(r(20 + x * 12.2, 12 + y * 12 + (1 if x % 2 else 0), 12.2, 12, "#20252f") for y in range(4) for x in range(6) if (x + y) % 2 == 0) + l("M20 12 Q38 3 56 12 T93 12 V60 Q74 69 56 60 T20 60 Z", K, 4)
I["tower"] = r(53, 33, 36, 58, "#2f6fd6", 2, LN) + r(13, 7, 46, 84, "#4fb4f5", 2, LN) + "".join(r(x, y, 10, 9, "#fff2b0", 1) for x in (20, 41) for y in (16, 32, 48, 64)) + "".join(r(x, y, 7, 8, "#cfe4ff", 1) for x in (65, 77) for y in (43, 58, 73)) + r(30, 78, 12, 13, K)
I["realty"] = r(12, 6, 9, 88, "#8a5326", 2, LN) + r(12, 15, 80, 8, "#8a5326", 2, LN) + r(29, 31, 58, 44, "#fff", 4, LN) + p("M58 36 L78 53 H72 V68 H44 V53 H38 Z", "#22a860", f'stroke="{K}" stroke-width="3" stroke-linejoin="round"') + r(54, 57, 8, 11, "#fff") + l("M38 23 V31 M78 23 V31", K, 4)
I["gift"] = r(13, 42, 74, 49, "#8b4be8", 4, LN) + r(7, 29, 86, 18, "#ab78ff", 4, LN) + r(42, 29, 16, 62, "#ffd75a", 0, LN) + p("M50 29 Q22 30 25 14 Q33 3 50 29 Q67 3 75 14 Q78 30 50 29 Z", "#ffd75a", LN)
I["pin"] = p("M50 4 Q83 4 83 37 Q83 60 50 96 Q17 60 17 37 Q17 4 50 4 Z", "#35c3ff", LN) + c(50, 37, 14, "#fff", LN)
# ---- jobs
I["parcel"] = p("M8 33 L50 14 L92 33 V75 L50 95 L8 75 Z", "#c98a48", LN) + p("M8 33 L50 14 L92 33 L50 52 Z", "#ecb877", LN) + p("M50 52 L92 33 V75 L50 95 Z", "#a86d30", LN) + p("M26 25 L68 43 V59 L79 54 V38 L37 20 Z", "#fff1c9", f'stroke="{K}" stroke-width="2.5"')
I["taxi"] = car("#ffc81e", "#e0a300", r(35, 7, 30, 15, "#fff", 4, LN) + r(40, 11, 20, 6, "#ffc81e", 2)) + "".join(r(13 + i * 10.6, 70, 5.3, 5, K) for i in range(7))
I["bus"] = r(18, 80, 15, 13, "#14171d", 3) + r(67, 80, 15, 13, "#14171d", 3) + r(12, 8, 76, 77, "#38a1f5", 9, LN) + r(19, 23, 62, 31, "#d8f1ff", 4, LN) + r(25, 12, 50, 7, "#ffe28a", 2) + r(18, 64, 15, 10, "#fff6c4", 3, LN) + r(67, 64, 15, 10, "#fff6c4", 3, LN)
I["cafe"] = l("M37 5 Q30 13 37 21 M55 5 Q48 13 55 21", K, 9) + l("M37 5 Q30 13 37 21 M55 5 Q48 13 55 21", "#fff", 4) + l("M73 41 Q92 39 91 54 Q90 69 69 67", K, 13) + l("M73 41 Q92 39 91 54 Q90 69 69 67", "#fff", 5.5) + p("M15 31 H76 V56 Q76 80 55 80 H36 Q15 80 15 56 Z", "#fff", LN) + r(18, 34, 55, 9, "#7a4420", 3) + p("M15 54 H76 Q75 66 70 72 H21 Q16 66 15 54 Z", "#ff9640") + r(6, 80, 79, 11, "#dfe6ee", 5, LN)
I["tea"] = l("M78 41 Q96 42 92 60 Q88 72 74 72", K, 13) + l("M78 41 Q96 42 92 60 Q88 72 74 72", "#9fb0c4", 5.5) + p("M22 65 Q10 61 4 36 L15 34 Q20 47 30 48 Z", "#9fb0c4", LN) + p("M30 34 H72 Q86 47 84 66 Q82 87 51 87 Q20 87 18 66 Q17 47 30 34 Z", "#cfdae6", LN) + p("M29 36 Q33 20 51 20 Q69 20 73 36 Z", "#9fb0c4", LN) + c(51, 15, 7, "#ff9640", LN) + p("M33 42 Q25 52 27 68 Q36 60 42 42 Z", "#fff")
I["epc"] = p("M61 3 L18 55 H45 L34 97 L83 39 H55 Z", "#ffd21e", LN) + p("M58 11 L28 50 H37 Z", "#fff6b0")
I["fire"] = p("M52 4 Q55 20 69 31 Q86 46 84 64 Q81 94 50 95 Q19 94 16 64 Q15 47 28 37 Q30 48 37 50 Q34 25 52 4 Z", "#ff7a1a", LN) + p("M52 42 Q55 53 63 60 Q69 68 67 76 Q63 89 50 89 Q36 89 33 76 Q32 65 41 60 Q49 54 52 42 Z", "#ffe04a")
I["janitor"] = '<g transform="rotate(16 70 40)">' + r(64, 2, 8, 62, "#c98a48", 3, LN) + p("M56 60 H80 L87 88 H49 Z", "#f2f6fa", LN) + l("M60 68 L58 85 M68 68 V86 M76 68 L79 85", "#9fb0c4", 3) + '</g>' + l("M9 50 Q31 17 53 50", K, 9) + l("M9 50 Q31 17 53 50", "#dfe6ee", 4) + p("M5 49 H57 L51 93 H11 Z", "#18a7b5", LN) + r(3, 46, 56, 10, "#5bd6e0", 4, LN) + c(20, 42, 7, "#fff", f'stroke="{K}" stroke-width="2.5"') + c(33, 40, 9, "#fff", f'stroke="{K}" stroke-width="2.5"')
I["key"] = '<g transform="rotate(-42 50 50)">' + r(36, 42, 62, 15, "#ffd24a", 3, LN) + r(72, 53, 9, 16, "#ffd24a", 2, LN) + r(87, 53, 9, 13, "#ffd24a", 2, LN) + r(-3, 28, 46, 44, "#2a3344", 13, LN) + c(9, 50, 6.5, "#d5dbe4") + r(22, 37, 12, 10, "#37d07a", 3) + r(22, 53, 12, 10, "#ffb347", 3) + '</g>'
I["valet"] = r(7, 78, 86, 13, "#7a4420", 4, LN) + p("M13 77 Q15 32 50 32 Q85 32 87 77 Z", "url(#gold)", LN) + p("M23 71 Q26 44 46 39 Q34 51 34 71 Z", "#fff6c0") + r(45, 20, 10, 13, "#d79b18", 2, LN) + r(36, 11, 28, 11, "#ffe28a", 5, LN)
DEFS = "<defs>" + g("#ffe272", "#f0a818", "gold") + g("#fffaf0", "#e9d5ab", "cream") + g("#c9803a", "#9a5a20", "bag") + g("#8da4c4", "#5b7396", "atm") + g("#6f9d6c", "#3f6b48", "army") + g("#4b5a73", "#28303f", "torch") + g("#3c8dff", "#1b50c4", "blue") + "</defs>"
NAMES = list(I); S = 512; COL = 8
rows = -(-len(NAMES) // COL)
d = tempfile.mkdtemp()
body = "".join(f'<g transform="translate({(k%COL)*S+46} {(k//COL)*S+46}) scale(4.2)">{I[n]}</g>' for k, n in enumerate(NAMES))
open(d + "/a.html", "w").write(f'<body style="margin:0;background:transparent"><svg xmlns="http://www.w3.org/2000/svg" width="{COL*S}" height="{rows*S}" style="display:block">{DEFS}{body}</svg>')
subprocess.run([CHROME, "--headless=new", "--disable-gpu", "--hide-scrollbars", "--user-data-dir=" + d + "/u", "--default-background-color=00000000", f"--window-size={COL*S},{rows*S}", "--screenshot=" + d + "/a.png", "file:///" + d.replace("\\", "/") + "/a.html"], capture_output=True, timeout=90)
big = np.array(Image.open(d + "/a.png").convert("RGBA")).astype(np.float32) / 255
def cell(im, clock=False):
    """im: 512 px, straight alpha -> 128 px with the outline"""
    a = im[..., 3]; ys, xs = np.where(a > .1); x0, x1, y0, y1 = xs.min(), xs.max() + 1, ys.min(), ys.max() + 1
    LINE = 21; room = S - 2 * LINE - 12; k = room / max(x1 - x0, y1 - y0)
    pm = im.copy(); pm[..., :3] *= a[..., None]
    w, h = round((x1 - x0) * k), round((y1 - y0) * k); part = cv2.resize(pm[y0:y1, x0:x1], (w, h), interpolation=cv2.INTER_AREA if k < 1 else cv2.INTER_CUBIC).clip(0, 1)
    o = np.zeros((S, S, 4), np.float32); ox, oy = (S - w) // 2, (S - h) // 2; o[oy:oy+h, ox:ox+w] = part
    def edge(o):
        far = cv2.distanceTransform((o[..., 3] < .5).astype(np.uint8), cv2.DIST_L2, 5); m = np.clip(LINE - far + .5, 0, 1)
        back = np.zeros_like(o); back[..., :3] = np.array([13, 16, 22]) / 255 * m[..., None]; back[..., 3] = m
        return o + back * (1 - o[..., 3:4])
    o = edge(o)
    if clock:
        q = np.zeros((S, S, 4), np.uint8); C = (372, 372)
        for rad, col in ((132, (13, 16, 22)), (108, (245, 248, 252))): cv2.circle(q, C, rad, (*col, 255), -1, cv2.LINE_AA)
        for to in ((372, 300), (424, 396)): cv2.line(q, C, to, (20, 24, 32, 255), 27, cv2.LINE_AA)
        q = q.astype(np.float32) / 255; o = q + o * (1 - q[..., 3:4])
    s = cv2.resize(o, (128, 128), interpolation=cv2.INTER_AREA); al = s[..., 3:4]
    return np.concatenate([np.where(al > .002, s[..., :3] / np.maximum(al, .002), .06), al], 2).clip(0, 1)
def tone(im, stops):
    L = (im[..., :3] * [.3, .59, .11]).sum(2); xs = [s[0] for s in stops]; o = im.copy()
    for ch in range(3): o[..., ch] = np.interp(L, xs, [s[1][ch] / 255 for s in stops])
    return o
RED = [(0, (40, 4, 8)), (.15, (74, 6, 12)), (.5, (226, 28, 34)), (.78, (255, 74, 62)), (1, (255, 226, 214))]
GREY = [(0, (16, 18, 22)), (.5, (92, 98, 108)), (1, (172, 178, 188))]
def raw(n): k = NAMES.index(n); return big[(k // COL) * S:(k // COL + 1) * S, (k % COL) * S:(k % COL + 1) * S]
cells = {n: cell(raw(n)) for n in NAMES}
for n in ROBS: cells[n + "_busy"] = cell(tone(raw(n), RED)); cells[n + "_closed"] = cell(tone(raw(n), GREY), True)
order = [x for n in ROBS for x in (n, n + "_busy", n + "_closed")] + [n for n in NAMES if n not in ROBS]
R = -(-len(order) // COL); sheet = np.zeros((R * 128, COL * 128, 4), np.float32); sheet[..., :3] = .06
for k, n in enumerate(order): sheet[k // COL * 128:(k // COL + 1) * 128, k % COL * 128:(k % COL + 1) * 128] = cells[n]
im = Image.fromarray((sheet * 255 + .5).astype(np.uint8), "RGBA"); im.save(H + "/map_icons.png", optimize=True); json.dump({n: k for k, n in enumerate(order)}, open(H + "/cells.json", "w"))
# a look: big on the map's colour, and at 26 px (shown 1:1 and 3x)
W = COL * 128; look = Image.new("RGB", (W, R * 128 + R * 32 + 20 + 7 * 90), (30, 38, 40)); look.paste(im, (0, 0), im)
small = Image.new("RGB", (len(order) * 30, 30), (30, 38, 40))
for k in range(len(order)): q = im.crop((k % COL * 128, k // COL * 128, k % COL * 128 + 128, k // COL * 128 + 128)).resize((26, 26), Image.LANCZOS); small.paste(q, (k * 30 + 2, 2), q)
y = R * 128 + 8
for k in range(0, len(order), 34): look.paste(small.crop((k * 30, 0, k * 30 + 1020, 30)), (0, y)); y += 32
for k in range(0, len(order), 11): look.paste(small.crop((k * 30, 0, k * 30 + 330, 30)).resize((990, 90), Image.NEAREST), (0, y)); y += 92
look.crop((0, 0, W, y)).save(H + "/sheet_look.png"); print(len(order), im.size, os.path.getsize(H + "/map_icons.png"))
