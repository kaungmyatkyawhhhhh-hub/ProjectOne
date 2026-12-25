# bash test/all.sh <folder of copies without the patch> <folder for the patched ones>
L=${LUNE:-/c/Users/kaung/.rokit/tool-storage/lune-org/lune/0.10.4/lune.exe}
cp "$1"/* "$2"/ && $L run test/patch "$1" "$2" && $L run test/run "$2" 2>&1 | cut -c1-300 > test/result_with_patch.txt
grep "FAIL\|PASS," test/result_with_patch.txt
$L run test/run "$1" 2>&1 | cut -c1-250 > test/result_without_patch.txt; tail -1 test/result_without_patch.txt
python test/build.py
