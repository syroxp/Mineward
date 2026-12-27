"""Generate the same on-screen arrangement as the native portrait-safe landscape UI.
Uses the actual production Lua formspec, not a manually placed screenshot.
Outputs a silent MP4 with motion as a visual preview (not a phone recording)."""
import re,subprocess,sys
from pathlib import Path
from PIL import Image,ImageOps
import numpy as np
root=Path(__file__).resolve().parents[1]
pack=root/'engine/textures/base/pack'
out=Path(sys.argv[1]).resolve()
w,h=1560,720
formspec=subprocess.check_output(['texlua','tests/menu_layout.lua',str(w),str(h),'en'],text=True,cwd=root)
fw,fh=map(float,re.search(r'size\[([^,]+),([^\]]+)\]',formspec).groups())
# identical left scrim to MenuVideoView
x=np.arange(w)/(.55*w)
alpha=np.interp(x,[0,.55,1],[136,65,0],right=0).astype(np.uint8)
a=np.zeros((h,w,4),dtype=np.uint8);a[:,:,3]=alpha
overlay=Image.fromarray(a,'RGBA')
for m in re.finditer(r'(image_button|image)\[([^;]+);([^;]+);([^;\]]+)(?:;[^\]]*)?\]',formspec):
 typ,pos,geom,src=m.groups();x,y=map(float,pos.split(','));ww,hh=map(float,geom.split(','))
 x,y=round(x*w/fw),round(y*h/fh);ww,hh=round(ww*w/fw),round(hh*h/fh)
 asset=Image.open(root/src).convert('RGBA').resize((ww,hh),Image.Resampling.NEAREST)
 overlay.alpha_composite(asset,(x,y))
ol=out.with_suffix('.overlay.png');overlay.save(ol)
subprocess.run(['ffmpeg','-hide_banner','-loglevel','error','-y','-i',str(pack/'mineward_menu_720.mp4'),'-i',str(ol),
 '-filter_complex_threads','2','-filter_complex','[0:v]scale=1560:878:flags=lanczos,crop=1560:720[v];[v][1:v]overlay=0:0:format=auto,format=yuv420p',
 '-an','-c:v','libx264','-threads','4','-preset','medium','-crf','21','-pix_fmt','yuv420p','-movflags','+faststart',str(out)],check=True)
ol.unlink()
print("Preview created:",out)
