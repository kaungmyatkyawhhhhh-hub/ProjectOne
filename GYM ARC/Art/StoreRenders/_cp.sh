# usage: _cp.sh NAME blobB blobW blobBB blobBW   (blob ids = the part after "blob-")
T="C:/Users/kaung/.claude/projects/D--ObsidianOne-Claude-Obsidian/c775b0a2-c93f-4cab-a3a9-97b85e5e60c5/tool-results/mcp-Roblox_Studio-blob-"
cp "${T}$2.jpg" raw7/$1_b.jpg; cp "${T}$3.jpg" raw7/$1_w.jpg; cp "${T}$4.jpg" raw7/$1_bb.jpg; cp "${T}$5.jpg" raw7/$1_bw.jpg
