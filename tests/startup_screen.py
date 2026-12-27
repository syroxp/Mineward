"""Deterministic geometry and integration checks for the Android loading screen.
Run: python3 tests/startup_screen.py [preview-dir]
"""
from pathlib import Path
import re
import sys
from PIL import Image, ImageDraw

root = Path(__file__).resolve().parents[1]
engine = root / "engine"
main = engine / "android/app/src/main"
java = main / "java/net/minetest/minetest"

view = (java / "StartupView.java").read_text()
logo = Image.open(main / "res/drawable-nodpi/aegis_community_logo.png").convert("RGBA")
match = re.search(r'new Rect\((\d+), (\d+), (\d+), (\d+)\)', view)
crop = tuple(map(int, match.groups()))
assert logo.size == (1024, 1024)
assert logo.getpixel((0,0))[3] == 0
logo = logo.crop(crop)

def geometry(w, h):
    base = min(w, h * 16 / 9)
    lw = base * .36
    lh = lw * logo.height / logo.width
    bw = base * .50
    bh = max(3, h * .018)
    return ((w-lw)/2,h*.46-lh/2,lw,lh), ((w-bw)/2,h*.76-bh/2,bw,bh)

for w,h in [(1560,720),(1280,720),(960,540),(720,360),(1920,1080)]:
    (lx, ly, lw, lh),(bx, by, bw,bh) = geometry(w,h)
    assert 0 <= lx < lx+lw <= w and 0 <= ly < ly+lh < by
    assert 0 <= bx < bx+bw <= w and 0 <= by < by+bh <= h
    assert abs(lx+lw/2-w/2) < 1e-8 and abs(bx+bw/2-w/2) < 1e-8
    last = 0
    for pct in range(101):
        end = bx + pct/100*bw
        assert bx <= end <= bx+bw+1e-7 and end >= last
        last = end
    assert last == bx+bw
main_activity=(java/"MainActivity.java").read_text()
game=(java/"GameActivity.java").read_text()
unzip=(java/"UnzipService.java").read_text()
native=(engine/"src/client/clientlauncher.cpp").read_text()
menu=(engine/"src/gui/guiEngine.cpp").read_text()
bridge=(engine/"src/porting_android.cpp").read_text()
assert "setContentView(startup)" in main_activity
assert "progress * 80 / 100" in main_activity
assert "setInitialProgress" in game and "mLayout.addView(startupView" in game
assert "setStartupProgress(90)" in native and "setStartupProgress(95)" in native
assert menu.index("driver->endScene();") < menu.index("setStartupProgress(100)")
assert 'GetMethodID(activityClass, "setStartupProgress", "(I)V")' in bridge
assert "percent != lastPercent" in unzip
assert "canvas.drawRect(left, top, left+displayed*barW" in view
assert "postInvalidateOnAnimation()" in view
assert 'sensorLandscape' in (main/"AndroidManifest.xml").read_text()
print("PASS: five landscape dimensions, monotonic geometry, progress sources, native first-frame hook, logo and landscape manifest.")

if len(sys.argv)>1:
    out=Path(sys.argv[1]);out.mkdir(parents=True,exist_ok=True)
    w,h=1300,600
    (lx,ly,lw,lh),(bx,by,bw,bh)=geometry(w,h)
    mark=logo.resize((round(lw),round(lh)),Image.Resampling.LANCZOS)
    def draw(pct):
        canvas=Image.new("RGBA",(w,h),(8,8,8,255))
        canvas.alpha_composite(mark,(round(lx),round(ly)))
        d=ImageDraw.Draw(canvas)
        d.rectangle((round(bx),round(by),round(bx+bw),round(by+bh)),fill="#222222")
        if pct>0:
            d.rectangle((round(bx),round(by),round(bx+bw*pct),round(by+bh)),fill="#f5f5f5")
        return canvas.convert("RGB")
    draw(.87).save(out/"Mineward-inicio-preview.png")
    frames=[draw(i/40) for i in range(41)]
    frames[0].save(out/"Mineward-carga-preview.gif",save_all=True,append_images=frames[1:],duration=[60]*40+[420],loop=0,optimize=True)
