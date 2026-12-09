#!/bin/bash
# grab NAME: move Downloads/gem_NAME.jpg (saved by the page-side <a download> trick) to g_NAME.jpg
for i in 1 2 3 4 5; do [ -f "C:/Users/kaung/Downloads/gem_$1.jpg" ] && break; sleep 1; done
if [ -f "C:/Users/kaung/Downloads/gem_$1.jpg" ]; then mv "C:/Users/kaung/Downloads/gem_$1.jpg" "g_$1.jpg"; echo "ok $1"; else echo "NO DOWNLOAD for $1"; fi
