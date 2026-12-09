#!/bin/bash
# grab NAME: move the newest Gemini download (<3 min old) to g_NAME.jpg
f=$(ls -t "C:/Users/kaung/Downloads"/Gemini_Generated_Image_*.* 2>/dev/null | head -1)
if [ -n "$f" ] && [ -n "$(find "$f" -mmin -3)" ]; then mv "$f" "g_$1.jpg"; echo "ok $1"; else echo "NO DOWNLOAD for $1"; fi
