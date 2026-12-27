"""Compare Light and Balanced using identical copies of verify.py's completed v7 test."""
# SPDX-License-Identifier: GPL-3.0-or-later
import argparse
import json
from pathlib import Path
import re
import shutil
import signal
import subprocess
import time

parser = argparse.ArgumentParser()
parser.add_argument("binary", type=Path)
parser.add_argument("v7", type=Path, help="Results directory of verify.py")
parser.add_argument("out", type=Path)
args = parser.parse_args()
assert json.loads((args.v7 / "report.json").read_text())["mg"] == "v7"
args.out.mkdir(parents=True, exist_ok=False)
results = {}
for mode, distance, fps, leaves in [("Ligero", 56, 40, "simple"), ("Equilibrado", 96, 60, "fancy")]:
    d = (args.out / mode).resolve()
    shutil.copytree(args.v7 / "world", d / "world")
    conf = d / "client.conf"
    conf.write_text(f"""screen_w = 1100
screen_h = 700
fullscreen = false
window_maximized = false
server_announce = false
bind_address = 127.0.0.1
fps_max = {fps}
fps_max_unfocused = {fps}
viewing_range = {distance}
leaves_style = {leaves}
smooth_lighting = true
enable_post_processing = false
enable_dynamic_shadows = false
profiler_print_interval = 5
""")
    log = d / "client.log"
    peak = 0
    with log.open("w") as out:
        start = time.monotonic()
        proc = subprocess.Popen([str(args.binary.resolve()), "--gameid", "unreal", "--world",
            str(d / "world"), "--go", "--config", str(conf), "--logfile", "", "--info"],
            stdout=out, stderr=subprocess.STDOUT)
        try:
            while proc.poll() is None:
                if time.monotonic() - start > 100:
                    raise TimeoutError(log)
                status = Path("/proc") / str(proc.pid) / "status"
                if status.exists():
                    match = re.search(r'VmHWM:\s+(\d+)', status.read_text())
                    if match:
                        peak = max(peak, int(match[1]))
                data = log.read_text(errors="replace")
                samples = re.findall(r'Frame interval \[ms\] .*?(\d+)x\s+([\d.]+)', data)
                if len(samples) >= 5 and "UNREAL_TEST read OK" in data:
                    break
                time.sleep(.2)
        finally:
            if proc.poll() is None:
                proc.send_signal(signal.SIGINT)
            try:
                proc.wait(timeout=35)
            except subprocess.TimeoutExpired:
                proc.kill()
                proc.wait()
                raise
    assert proc.returncode == 0 and "ERROR[" not in log.read_text(errors="replace"), log
    assert len(samples) >= 5 and "UNREAL_TEST read OK" in data
    runs = [(int(n), float(ms)) for n, ms in samples[1:5]]
    interval = sum(n*ms for n, ms in runs) / sum(n for n, ms in runs)
    results[mode] = dict(peak_KiB=peak, windows_frames_ms=runs, mean_ms=round(interval, 3),
                         approx_fps=round(1000/interval, 1))
    print(mode, results[mode], flush=True)
(args.out / "report.json").write_text(json.dumps(results, indent=2) + "\n")
