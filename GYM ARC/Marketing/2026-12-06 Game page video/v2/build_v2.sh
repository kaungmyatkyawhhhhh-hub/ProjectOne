#!/bin/sh
# Rebuild GYM ARC game-page video v2 (+ the 15 s / 6 s video ads) from the raw recording.
# Needs: ffmpeg, Python 3 with numpy, opencv-python, Pillow. Music: "110 Percent E" (Roblox catalog 9046270168), see credits.json.
RAW="D:/Medal/Clips/Roblox/GYMARC_2026-12-06_live_rec_for_page_video.mkv"
MUSIC="${MUSIC:-110_percent_E.mp3}"  # the game's own track, see credits.json for where it comes from
TMP="${TMP:-./_tmp}"; mkdir -p "$TMP"
cd "$(dirname "$0")"
python make_shots.py                      # shots_v2.json: 8 shots, 51 beats at 133 BPM
python render_v2.py "$RAW" "$TMP/v2_video.mp4"   # zooms, punches, shake, flashes, captions
python make_audio.py "$MUSIC" "$TMP"            # code-made SFX + music, ducked
mux(){ ffmpeg -hide_banner -loglevel error -y -i "$TMP/v2_video.mp4" -i "$TMP/$1.wav" -map 0:v -map 1:a -c:v copy \
  -af "loudnorm=I=$3:TP=-1.5:LRA=11,alimiter=limit=0.84:level=disabled,aresample=48000" -c:a aac -b:a 192k -shortest -movflags +faststart "$2"; }
mux mix_music_sfx "GYM ARC - game page video v3 graded (game music + sfx, 1920x1080).mp4" -16
mux mix_sfx_only  "GYM ARC - game page video v2 (sfx only, page-safe, 1920x1080).mp4" -18
# Ads (beat ranges of the v2 timeline, 1 beat = 0.4511 s): 15 s = 0-7, 43-51, 28-35, 13-20, 20-25; 6 s = 0-7, 43-51.
