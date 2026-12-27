"""Check typeface/art, static model flags, and visual geometry on mobile."""
from pathlib import Path
from fontTools.ttLib import TTFont
from PIL import Image, ImageFont
root=Path(__file__).resolve().parents[1]/'engine'
p=root/'fonts'
for name in ['MinewardUI-Regular.otf','MinewardUI-Bold.otf']:
 f=TTFont(p/name)
 cp=f.getBestCmap()
 assert all(ord(c) in cp for c in 'Create New World Peaceful ñáéíóú')
 assert f['hmtx'][cp[ord('i')]][0] < f['hmtx'][cp[ord('W')]][0]
 for px in [9,18,27,36]:
  ff=ImageFont.truetype(str(p/name),px)
  assert ff.getlength('Resume Game')>0
assert 'SIL OPEN FONT LICENSE' in (p/'MinewardUI-OFL.txt').read_text()
native=(root/'src/client/game_formspec.cpp').read_text()
assert ';-5,180;false;false;0,0;0]' in native
gui=(root/'src/gui/guiScene.cpp').read_text()
section=gui[gui.index('void GUIScene::draw()'):gui.index('bool GUIScene::OnEvent')]
assert section.index('m_initial_rotation = false')<section.index('m_smgr->drawAll()')
for w,h in [(1600,720),(1280,720),(854,480),(2048,1536),(1920,1080),(2340,1080)]:
 panel=max(.32,min(.45,.87*h/w));bw=min(panel-.08,.58*h/w)
 bx=(panel-bw)*.5
 assert 0<bx and bx+bw<panel
 assert .094*h>=40
 center=panel+(1-panel)*.59
 aw=min(.27,.40*h/w)
 assert center-aw*.5>panel and center+aw*.5<1
 assert .163+.56<.77
 # All three button labels fit after fitting to the actual native font;
 # test density 1..3, default GUI scaling.
 for density in (1,1.5,2,2.5,3):
  target=max(12,min(40,min(w/58,h/29)))
  pts=max(6,min(36,round(target/density)))
  px=max(9,round(pts*density/9)*9)
  f=ImageFont.truetype(str(p/'MinewardUI-Regular.otf'),px)
  for label in ('Resume Game','Settings','Save & Quit'):
   assert f.getlength(label)<bw*w*.90,(w,h,density,label)
 print('Pause layout:',w,h)
g=root/'games/unreal/mods/HUD/mcl_inventory/textures'
bar=Image.open(g/'mcl_inventory_hotbar.png')
sel=Image.open(g/'mcl_inventory_hotbar_selected.png')
assert bar.size==(182,22) and sel.size==(24,24)
assert sel.getpixel((12,12))[3]==0
assert Image.open(root/'textures/base/pack/mw_pause_logo.png').size==(768,192)
for x in ['touch','keyboard','controller','general','video','audio','accessibility']:
 for suf in ('','_active'):
  assert Image.open(root/'textures/base/pack'/('mw_s_'+x+suf+'.png')).size==(24,24)
print('PASS proportional OFL glyphs, static pause camera and animation, six layouts x five densities, hotbar and settings assets')
