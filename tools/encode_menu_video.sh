#!/bin/sh
# The input is the user-provided source video (it may have a misleading extension).
set -eu
src="$1"
root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
pack="$root/engine/textures/base/pack"
encode() {
  height="$1"; width="$2"; crf="$3"; profile="$4"; level="$5"; maxrate="$6"; bufsize="$7"
  ffmpeg -hide_banner -loglevel error -y -ss 12 -t 17 -i "$src" \
    -filter_complex_threads 2 \
    -filter_complex "[0:v]fps=24,scale=$width:$height:flags=lanczos,setsar=1,format=yuv420p,split[a][b];[a]trim=start=0.5:end=17,setpts=PTS-STARTPTS,fps=24,settb=1/24[tail];[b]trim=start=0:end=0.5,setpts=PTS-STARTPTS,fps=24,settb=1/24[head];[tail][head]xfade=transition=fade:duration=0.5:offset=16,format=yuv420p[v]" \
    -map '[v]' -an -sn -dn -map_metadata -1 -c:v libx264 -threads 4 -preset medium \
    -profile:v "$profile" -level:v "$level" -crf "$crf" -maxrate "$maxrate" -bufsize "$bufsize" \
    -g 48 -keyint_min 24 -movflags +faststart "$pack/mineward_menu_${height}.mp4"
}
encode 720 1280 20 main 3.1 1600k 3200k
encode 480 854 22 main 3.0 850k 1700k
encode 1080 1920 20 high 4.0 2800k 5600k
# Static poster for desktop, startup and decoding fallback, generated from same source.
ffmpeg -hide_banner -loglevel error -y -i "$pack/mineward_menu_720.mp4" -frames:v 1 "$pack/mineward_lobby.png"
