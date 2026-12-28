#!/bin/sh
# deliver.sh <gun>: checked files -> imports/sync/guns28
o=build/guns28/$1; t=imports/sync/guns28; mkdir -p $t
cp $o/$1.glb $o/$1_far.glb $o/$1_color.png $o/$1_normal.png $o/$1_roughness.png $o/$1_metalness.png $o/icon_$1.png $t/; cp $o/points.json $t/$1_points.json; ls -la $t
