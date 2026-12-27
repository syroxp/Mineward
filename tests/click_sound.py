from pathlib import Path
import json, re, subprocess, numpy as np
root=Path(__file__).resolve().parents[1]
e=root/'engine'
p=e/'sounds/mineward_click.ogg'
meta=json.loads(subprocess.check_output(['ffprobe','-v','error','-show_streams','-show_format','-of','json',str(p)]))
stream=meta['streams'][0]
assert stream['codec_name']=='vorbis' and stream['channels']==1
assert 0.22<float(meta['format']['duration'])<0.25
assert p.stat().st_size<12000
samples=np.frombuffer(subprocess.check_output(['ffmpeg','-v','error','-i',str(p),'-ar','44100','-ac','1','-f','f32le','pipe:1']),np.float32)
# First press and release remain independently audible and onset is immediate.
a=np.max(np.abs(samples[:2200]));b=np.max(np.abs(samples[4400:7600]))
assert a>.1 and b>.2 and np.max(np.abs(samples))<.95
menu=(e/'src/gui/guiEngine.cpp').read_text()
forms=(e/'src/gui/guiFormSpecMenu.cpp').read_text()
assert 'm_sound_manager->playSound(0, SoundSpec("mineward_click", 0.75f));' in menu
for event in ['EGET_TAB_CHANGED','EGET_BUTTON_CLICKED','EGET_CHECKBOX_CHANGED','EGET_COMBO_BOX_CHANGED','EGET_TABLE_CHANGED']:
 assert event in forms
assert forms.count('play_ui_click(s.sound)')>=4
assert re.search(r"button == BET_LEFT \|\| button == BET_RIGHT \|\| button == BET_MIDDLE\)\s+play_ui_click\(\);",forms)
assert 'from "${projRoot}/sounds" into "${assetsFolder}/sounds"' in (e/'android/app/build.gradle').read_text()
assert "versionName \"1.26.2\"" in (e/'android/app/build.gradle').read_text()
print(f"PASS: two original transients ({a:.2f}, {b:.2f}), {len(samples)/44100:.3f}s, {p.stat().st_size:,} bytes; native GUI and asset route.")
