#!/bin/sh
# Rebuild the GYM ARC game-page video + video ads from the raw live recording (6 Dec 2026).
# Raw (not in git, 678 MB): D:/Medal/Clips/Roblox/GYMARC_2026-12-06_live_rec_for_page_video.mkv
# shots.txt: name  source_start_s  length_s  speed
RAW="D:/Medal/Clips/Roblox/GYMARC_2026-12-06_live_rec_for_page_video.mkv"
cd "$(dirname "$0")"
mkdir -p shots
while read n ss d sp; do
  ffmpeg -hide_banner -loglevel error -y -ss $ss -t $d -i "$RAW" -an \
    -vf "setpts=PTS/$sp,fps=30,eq=contrast=1.05:saturation=1.08,scale=1920:1080:flags=lanczos,setsar=1" \
    -c:v libx264 -preset slow -crf 16 -pix_fmt yuv420p "shots/$n.mp4"
done < shots.txt
ls shots/*.mp4 | sed "s/^/file '/;s/$/'/" > concat.txt
ffmpeg -hide_banner -loglevel error -y -f concat -safe 0 -i concat.txt \
  -f lavfi -i anullsrc=r=48000:cl=stereo -shortest \
  -c:v libx264 -preset slow -crf 17 -pix_fmt yuv420p -c:a aac -b:a 128k -movflags +faststart \
  "GYM ARC - game page video (6 Dec, 1920x1080).mp4"
# Video ads: see the note "Game page video + ads (6 Dec)" for the shot order (15 s: 01,04,05,02,06[1.2-4.0]; 6 s: 01,04).
