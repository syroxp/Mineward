#!/bin/sh
set -eu
server=$(realpath "$1")
d=$(mktemp -d "$PWD/dimensions.XXXXXXXX")
mkdir -p "$d/world/worldmods"
cp -R "$(dirname "$0")/dimensions" "$d/world/worldmods/unreal_dimensions"
printf 'server_announce = false\nbind_address = 127.0.0.1\nfixed_map_seed = 41721\nmg_name = v7\n' >"$d/test.conf"
timeout 90 "$server" --server --port 31960 --config "$d/test.conf" --gameid unreal --world "$d/world" --logfile "" >"$d/check.log" 2>&1
grep DIMENSION_TEST "$d/check.log"
grep -q 'DIMENSION_TEST PASS' "$d/check.log"
