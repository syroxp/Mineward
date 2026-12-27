#!/bin/sh
# Run inside an isolated test environment with a local display. Only local traffic.
set -eu
bin=$(realpath "$1")
d=$(realpath -m "$2")
name=$3
mkdir -p "$d"
port=31959
cat >"$d/server.conf" <<CONF
server_announce = false
bind_address = 127.0.0.1
port = $port
static_spawnpoint = (-27,10.5,-27)
mg_name = v7
fixed_map_seed = 41721
CONF
printf 'screen_w = 960\nscreen_h = 540\nfps_max = 25\nviewing_range = 64\n' >"$d/$name.conf"
"$bin" --server --world "$d/world" --gameid unreal --config "$d/server.conf" --logfile "" >"$d/$name-server.log" 2>&1 &
srv=$!
trap 'kill -INT "$srv" 2>/dev/null || true' EXIT
for i in $(seq 1 45); do
    if grep -q listening "$d/$name-server.log"; then break; fi
    sleep 1
done
grep -q listening "$d/$name-server.log"
"$bin" --go --address 127.0.0.1 --port "$port" --name "$name" --config "$d/$name.conf" --logfile "" >"$d/$name-client.log" 2>&1 &
client=$!
trap 'kill -INT "$client" "$srv" 2>/dev/null || true' EXIT
for i in $(seq 1 50); do
    if grep -q 'joins game' "$d/$name-server.log"; then break; fi
    sleep 1
done
grep -q 'joins game' "$d/$name-server.log"
sleep 19
kill -INT "$client"
wait "$client"
kill -INT "$srv"
wait "$srv"
trap - EXIT
python3 - "$d/world/players.sqlite" "$name" <<'PY'
import sqlite3,sys
with sqlite3.connect(sys.argv[1]) as db:
    row=db.execute('SELECT * FROM player WHERE name=?',(sys.argv[2],)).fetchone()
    print(row)
    assert row and row[6]==20
PY
