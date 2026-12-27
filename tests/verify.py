"""Exercise a real client twice. Requires a writable disposable copy and DISPLAY."""
import argparse, pathlib, shutil, signal, sqlite3, subprocess, time, json, re
P=pathlib.Path
a=argparse.ArgumentParser()
a.add_argument('binary',type=P)
a.add_argument('results',type=P)
a.add_argument('--game',default='unreal')
a.add_argument('--creative',action='store_true')
a.add_argument('--mg',default='v7')
a.add_argument('--screen',action='store_true',help='Capture inventory via xdotool and ImageMagick on isolated X11')
opt=a.parse_args()
dest=opt.results.resolve()
dest.mkdir(parents=True,exist_ok=False)
world=dest/'world'
shutil.copytree(P(__file__).parent/'probe',world/'worldmods/unreal_probe')
conf=dest/'client.conf'
conf.write_text(f'''screen_w = 1100
screen_h = 700
language = es
window_maximized = false
fullscreen = false
fps_max = 60
fps_max_unfocused = 60
fixed_map_seed = 41721
mg_name = {opt.mg}
creative_mode = {str(opt.creative).lower()}
server_announce = false
bind_address = 127.0.0.1
profiler_print_interval = 5
mute_sound = false
''')
times=[]
for phase in ['write','read']:
    log=dest/(phase+'.log')
    args=[str(opt.binary.resolve()),'--config',str(conf),'--info','--go','--gameid',opt.game,'--world',str(world),'--logfile','']
    with log.open('w') as out:
        start=time.monotonic()
        p=subprocess.Popen(args,stdout=out,stderr=subprocess.STDOUT)
        join=None
        peak=0
        try:
            while p.poll() is None:
                elapsed=time.monotonic()-start
                if elapsed>200: raise TimeoutError(log)
                proc=P('/proc')/str(p.pid)/'status'
                if proc.exists():
                    for line in proc.read_text().splitlines():
                        if line.startswith('VmHWM:'): peak=max(peak,int(line.split()[1]))
                s=log.read_text(errors='replace')
                if join is None and 'UNREAL_TEST join ' in s: join=elapsed
                if 'UNREAL_TEST steps=' in s and 'UNREAL_TEST '+phase+' OK' in s:
                    if opt.screen and phase=='read':
                        windows=subprocess.check_output(['xwininfo','-root','-tree'],text=True)
                        wid=re.search(r'(0x\w+) "(?:Luanti|Unreal)',windows)[1]
                        subprocess.run(['xdotool','windowfocus',wid,'key','i'],check=True)
                        time.sleep(1.0)
                        subprocess.run(['import','-window',wid,str(dest/'inventory.png')],check=True)
                    break
                time.sleep(.1)
        finally:
            if p.poll() is None: p.send_signal(signal.SIGINT)
            try: p.wait(timeout=30)
            except subprocess.TimeoutExpired:
                p.kill()
                p.wait()
                raise
    s=log.read_text(errors='replace')
    checks=[line for line in s.splitlines() if 'UNREAL_TEST ' in line]
    print(*checks,sep='\n',flush=True)
    assert p.returncode==0 and 'ERROR[' not in s and 'UNREAL_TEST '+phase+' OK' in s and 'UNREAL_TEST steps=' in s, log
    assert 'creative='+str(opt.creative).lower() in s
    intervals=[float(ms) for ms in re.findall(r'Frame interval \[ms\] .*?\d+x\s+([\d.]+)',s)]
    times.append(dict(phase=phase,frame_intervals_ms=intervals,join_seconds=round(join,2),peak_KiB=peak,checks=checks))
meta=(world/'map_meta.txt').read_text().splitlines()
assert 'mg_name = '+opt.mg in meta and 'seed = 41721' in meta
for file in ['map','players','mod_storage','auth']:
    with sqlite3.connect(world/(file+'.sqlite')) as db:
        assert db.execute('pragma integrity_check').fetchone()[0]=='ok'
        if file=='map':
            count=db.execute('select count(*) from blocks').fetchone()[0]
            assert count>0
report=dict(game=opt.game,mg=opt.mg,creative=opt.creative,blocks=count,sessions=times)
(dest/'report.json').write_text(json.dumps(report,indent=2)+'\n')
print(report)
