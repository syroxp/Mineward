"""Production menu video validation: dimensions, frame rate, codec, mute,
decoded motion and loop seam, native route and media lifecycle."""
from pathlib import Path
import subprocess,json,re
import numpy as np
root=Path(__file__).resolve().parents[1]
e=root/'engine'
pack=e/'textures/base/pack'
def frame(path,t):
    data=subprocess.check_output(['ffmpeg','-v','error','-ss',str(t),'-i',str(path),'-vf','scale=320:180','-frames:v','1','-f','rawvideo','-pix_fmt','rgb24','pipe:1'])
    return np.frombuffer(data,np.uint8).astype(np.float32)
sizes=0
for height,width in [(480,854),(720,1280),(1080,1920)]:
    p=pack/f'mineward_menu_{height}.mp4'
    meta=json.loads(subprocess.check_output(['ffprobe','-v','error','-show_streams','-show_format','-of','json',str(p)]))
    streams=meta['streams']
    assert len(streams)==1 and streams[0]['codec_name']=='h264'
    v=streams[0]
    assert (v['width'],v['height'])==(width,height) and v['r_frame_rate']=='24/1'
    assert v['pix_fmt']=='yuv420p' and float(v['duration'])==16.5
    a,b,c=frame(p,0),frame(p,4),frame(p,16.45)
    movement=np.mean(np.abs(a-b)); seam=np.mean(np.abs(a-c))
    assert movement>0.2 and seam<8, (height,movement,seam)
    sizes+=p.stat().st_size
    print(f"PASS {height}p: {p.stat().st_size:,} bytes; motion {movement:.2f}, seam delta {seam:.2f}")
assert sizes<15_000_000
java=(e/'android/app/src/main/java/net/minetest/minetest/MenuVideoView.java').read_text()
activity=(e/'android/app/src/main/java/net/minetest/minetest/GameActivity.java').read_text()
engine=(e/'src/gui/guiEngine.cpp').read_text()
bridge=(e/'src/porting_android.cpp').read_text()
formspec=(e/'src/script/lua_api/l_mainmenu.cpp').read_text()
assert 'SM-A025' in java and 'return 720' in java
assert 'p.setLooping(true)' in java and 'p.setVolume(0f,0f)' in java
assert 'slowWindows>=2' in java and 'startDecoder(480)' in java
assert 'pausePlayback()' in java and 'p.release()' in java
assert 'homeAction.getAndSet(0)' in activity
for value in ['solo','preferences','packages','exit_game']:assert f'home_field = "{value}"' in engine
assert 'render_native_menu = !startup_frame_sent || !porting::isMinewardHomeActive()' in engine
assert '"setMinewardHomeVisible", "(ZZ)V"' in bridge
assert 'formspec.find("mw_play_")' in formspec and 'formspec.find("mw_quit_")' in formspec
print('PASS: native actions, A02s 720p, adaptive fallback, silent loop, release on leaving home.')
