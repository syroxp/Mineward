"""Create an honest composition preview from production Lua formspec and textures.
Run in source root: python3 tools/menu_preview.py [W H language output.png].
This is not a real device screenshot.
"""
import re,subprocess,sys
from pathlib import Path
from PIL import Image,ImageOps
root=Path(__file__).resolve().parents[1]
pack=root/'engine/textures/base/pack'
w,h=(int(sys.argv[1]),int(sys.argv[2])) if len(sys.argv)>2 else (1560,720)
lang=sys.argv[3] if len(sys.argv)>3 else 'en'
dest=Path(sys.argv[4]) if len(sys.argv)>4 else root/'menu-preview.png'
formspec=subprocess.check_output(['texlua','tests/menu_layout.lua',str(w),str(h),lang],text=True,cwd=root)
m=re.search(r'size\[([^,]+),([^\]]+)\]',formspec)
fw,fh=map(float,m.groups())
im=ImageOps.fit(Image.open(pack/'mineward_lobby.png').convert('RGBA'),(w,h),Image.Resampling.LANCZOS)
buttons=[]
for m in re.finditer(r'(image_button|image)\[([^;]+);([^;]+);([^;\]]+)(?:;[^\]]*)?\]',formspec):
    typ,pos,geo,src=m.groups()
    x,y=map(float,pos.split(','));ww,hh=map(float,geo.split(','))
    x,y=round(x*w/fw),round(y*h/fh);ww,hh=round(ww*w/fw),round(hh*h/fh)
    assert x>=0 and y>=0 and x+ww<=w+1 and y+hh<=h+1
    src=Image.open(root/src).convert('RGBA').resize((ww,hh),Image.Resampling.NEAREST)
    im.alpha_composite(src,(x,y))
    if typ=='image_button':buttons.append((x,y,ww,hh))
assert len(buttons)==4
assert all(buttons[i][1]+buttons[i][3]<=buttons[i+1][1] for i in range(3))
im.convert('RGB').save(dest)
print(f"PASS: {lang}, {w}×{h}, four native button hitboxes, all inside screen, no overlap.")
