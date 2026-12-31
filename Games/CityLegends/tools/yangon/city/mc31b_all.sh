#!/bin/sh
# everything of round 2, one after the other; light enough for the quick lane
cd "$(dirname "$0")/../../.." && python tools/yangon/city/mc31b_cut.py && python tools/yangon/city/mc31b_field.py && python tools/yangon/city/mc31b_use.py && python tools/yangon/city/myanmar_centre31.py
