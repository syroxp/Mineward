"""Original Mineward visual refresh. Regenerate deterministic UI assets.
Font: unmodified OFL typeface by Idrees Hassan, included with source/license.
All surfaces and the Mineward logo are newly drawn; no game textures copied.
"""
from pathlib import Path
from PIL import Image,ImageDraw,ImageFont,ImageFilter
root=Path(__file__).resolve().parents[1]; eng=root/'engine'
pack=eng/'textures/base/pack'; mods=eng/'games/unreal/mods/HUD'
fonts=eng/'fonts'
def font(size,bold=False):return ImageFont.truetype(str(fonts/('MinewardUI-Bold.otf' if bold else 'MinewardUI-Regular.otf')),size)
def glyph(text,size,bold=False,color='#ffffff'):
 f=font(size,bold); box=f.getbbox(text)
 im=Image.new('RGBA',(max(1,box[2]-box[0]),max(1,box[3]-box[1])))
 ImageDraw.Draw(im).text((-box[0],-box[1]),text,font=f,fill=color)
 return im
def fit(text, max_w,max_h,bold=False,start=126):
 for size in range(start,8,-9):
  a=glyph(text,size,bold)
  if a.width<=max_w and a.height<=max_h:return a
 raise ValueError(text)
# Preserve native Java and Lua home texture dimensions and anchors.
mark=Image.new('RGBA',(752,112))
g=fit('MINEWARD',750,110,True,144)
mark.alpha_composite(g,(0,(112-g.height)//2));mark.save(pack/'mw_wordmark.png')
labels={'play_en':'Play','settings_en':'Settings','market_en':'Marketplace','quit_en':'Save & Quit','play_es':'Jugar','settings_es':'Ajustes','market_es':'Contenido','quit_es':'Salir'}
for name,label in labels.items():
 for active in (False,True):
  a=Image.new('RGBA',(504,96));g=glyph(label,36,False,'#ffffff' if active else '#e8e9e9')
  shade=Image.new('RGBA',g.size,(0,0,0,144));shade.putalpha(g.getchannel('A').point(lambda x: x*3//5))
  y=(96-g.height)//2
  a.alpha_composite(shade,(2,y+2));a.alpha_composite(g,(0,y))
  a.save(pack/('mw_'+name+('_active' if active else '')+'.png'))
# Keep exact native version aspect; original pixel mark is now consistent.
for filename in ['mw_version.png','mw_version_active.png']:
 a=Image.new('RGBA',(144,32));g=glyph('1.26.6',27)
 a.alpha_composite(g,(0,(32-g.height)//2));a.save(pack/filename)
# Original dimensional stone title specific to pause, fixed 4:1 canvas.
a=Image.new('RGBA',(768,192));g=fit('MINEWARD',718,122,True,144)
mask=g.getchannel('A');x=(768-g.width)//2;y=(192-g.height-18)//2
# Sharp outline and extrusion; no blur.
padded=Image.new('L',(768,192));padded.paste(mask,(x,y))
outline=padded.filter(ImageFilter.MaxFilter(13))
for dy in range(16,0,-1):
 shifted=Image.new('L',a.size);shifted.paste(outline,(0,dy))
 layer=Image.new('RGBA',a.size,(19,20,23,255));layer.putalpha(shifted);a.alpha_composite(layer)
 shifted=Image.new('L',a.size);shifted.paste(padded,(0,dy))
 layer=Image.new('RGBA',a.size,(95+dy//2,97+dy//2,99+dy//2,255));layer.putalpha(shifted);a.alpha_composite(layer)
layer=Image.new('RGBA',a.size,(23,24,26,255));layer.putalpha(outline);a.alpha_composite(layer)
front=Image.new('RGBA',a.size);d=ImageDraw.Draw(front)
for yy in range(192):
 v=245 if yy<y+g.height*.40 else 206
 d.line((0,yy,767,yy),fill=(v,v,min(v+2,255),255))
front.putalpha(padded);a.alpha_composite(front)
a.save(pack/'mw_pause_logo.png')
# New neutral stone surfaces for the Play/Settings and inventory family.
def bevel(size,center,hi,lo,border,raised=True,edge=1):
 w,h=size;im=Image.new('RGBA',size,border);d=ImageDraw.Draw(im)
 d.rectangle((edge,edge,w-1-edge,h-1-edge),fill=center)
 if not raised:hi,lo=lo,hi
 d.line((edge,edge,w-1-edge,edge),fill=hi)
 d.line((edge,edge,edge,h-1-edge),fill=hi)
 d.line((w-1-edge,edge+1,w-1-edge,h-1-edge),fill=lo)
 d.line((edge+1,h-1-edge,w-1-edge,h-1-edge),fill=lo)
 return im
surfaces={
 'gray':('#48494b','#77787a','#303133','#222325',True),
 'gray_hover':('#555658','#949597','#393a3c','#252627',True),
 'gray_pressed':('#37383a','#77787a','#202123','#1a1b1d',False),
 'light':('#d0d1d3','#f7f7f8','#939597','#262728',True),
 'light_pressed':('#b0b1b4','#eeeeef','#77787a','#262728',False),
 'green':('#398329','#72bb4c','#225a17','#20351a',True),
 'green_hover':('#4c9733','#8acb63','#2b671c','#20351a',True),
 'green_pressed':('#28691c','#72bb4c','#194b13','#20351a',False),
 'dark':('#313233','#666769','#1d1e20','#212223',True),
 'dark_hover':('#3d3e40','#77787a','#262729','#212223',True),
 'dark_pressed':('#28292b','#525355','#1a1b1d','#1c1d1f',False),
 'selected':('#327622','#6db34b','#204e16','#1f321a',True),
 'selected_hover':('#327622','#6db34b','#204e16','#1f321a',True),
 'selected_pressed':('#28691c','#6db34b','#1b4813','#1f321a',False),
 'red':('#963d37','#c76c65','#672620','#272323',True),
 'purple':('#6e489d','#a789ce','#442b66','#2c2339',True),
}
for n,(c,hi,lo,b,r) in surfaces.items():
 bevel((16,16),c,hi,lo,b,r).save(pack/('mw_'+n+'.png'))
# Preserve original texture names, dimensions and 9-slice borders, so all
# formspecs remain interactive and slot coordinates are untouched.
inv=mods/'mcl_inventory/textures';base=mods/'mcl_base_textures/textures';forms=mods/'mcl_formspec/textures'
for folder,prefix in [(inv,'mcl_inventory'),(base,'mcl_base_textures')]:
 bevel((6,6),'#c5c7c9','#ffffff','#77797b','#343537').save(folder/(prefix+'_button9.png'))
 bevel((6,6),'#a6a8aa','#e6e7e8','#66686a','#343537',False).save(folder/(prefix+'_button9_pressed.png'))
for n in ['mcl_base_textures_background9.png','mcl_base_textures_background.png']:
 im=Image.new('RGBA',(42,42),'#242426');d=ImageDraw.Draw(im)
 d.rectangle((2,2,39,39),fill='#dbdcdd')
 d.line((2,2,39,2),fill='#ffffff',width=2);d.line((2,2,2,39),fill='#ffffff',width=2)
 d.line((39,3,39,39),fill='#777879',width=2);d.line((3,39,39,39),fill='#777879',width=2)
 im.save(base/n)
bevel((10,10),'#77797b','#c9cbcc','#4c4e50','#454647',False).save(inv/'mcl_inventory_background9.png')
bevel((22,22),'#8d8f91','#d9dadb','#595b5d','#77797a',False).save(forms/'mcl_formspec_itemslot.png')
# Hotbar: native 9 slots, subtle translucent fill, white selected outline.
bar=Image.new('RGBA',(182,22),(24,25,27,232));d=ImageDraw.Draw(bar)
d.rectangle((1,1,180,20),fill=(97,99,101,200))
for i in range(9):
 x=1+i*20
 d.rectangle((x,1,x+19,20),fill=(49,51,53,195))
 d.line((x,1,x+19,1),fill=(32,33,35,230));d.line((x,1,x,20),fill=(32,33,35,230))
 d.line((x+19,2,x+19,20),fill=(145,147,149,185));d.line((x+1,20,x+19,20),fill=(145,147,149,185))
bar.save(inv/'mcl_inventory_hotbar.png')
selection=Image.new('RGBA',(24,24));d=ImageDraw.Draw(selection)
d.rectangle((0,0,23,23),outline='#242527',width=1)
d.rectangle((1,1,22,22),outline='#f7f7f7',width=2)
d.rectangle((3,3,20,20),outline='#a9aaac',width=1)
selection.save(inv/'mcl_inventory_hotbar_selected.png')
# XP and recipe progress assets.
for n,fill in [('mcl_inventory_bar.png','#353738'),('mcl_inventory_bar_fill.png','#8ed446')]:
 im=Image.new('RGBA',(164,4),'#28292a');dr=ImageDraw.Draw(im);dr.rectangle((1,1,162,2),fill=fill);im.save(inv/n)
# Compact icons for sidebar. 24px base pixels, no emoji or stock icon art.
def icon(name,ink,draw):
 im=Image.new('RGBA',(24,24));d=ImageDraw.Draw(im);draw(d,ink);im.save(pack/('mw_s_'+name+'.png'))
icon('touch','#333638',lambda d,c:(d.rounded_rectangle((5,2,18,21),radius=2,outline=c,width=2),d.rectangle((10,17,13,18),fill=c),d.rectangle((8,5,15,14),outline=c,width=1)))
icon('keyboard','#333638',lambda d,c:(d.rectangle((2,5,21,18),outline=c,width=2),[d.rectangle((x,y,x+2,y+2),fill=c) for x in (5,9,13,17) for y in (8,12)],d.line((7,16,16,16),fill=c,width=1)))
icon('controller','#333638',lambda d,c:(d.polygon([(4,6),(19,6),(22,17),(19,20),(15,15),(9,15),(5,20),(2,17)],outline=c,width=2),d.line((5,11,11,11),fill=c,width=2),d.line((8,8,8,14),fill=c,width=2),d.rectangle((16,9,18,11),fill=c),d.rectangle((19,12,21,14),fill=c)))
icon('general','#333638',lambda d,c:(d.rectangle((9,2,14,21),fill=c),d.rectangle((2,9,21,14),fill=c),d.rectangle((5,5,18,18),fill=c),d.rectangle((9,9,14,14),fill='#dedfe0')))
icon('video','#333638',lambda d,c:(d.rectangle((2,4,21,17),outline=c,width=2),d.line((11,17,11,20),fill=c,width=2),d.line((6,21,17,21),fill=c,width=2)))
icon('audio','#333638',lambda d,c:(d.rectangle((3,9,7,15),fill=c),d.polygon([(7,9),(12,5),(12,19),(7,15)],fill=c),d.arc((10,5,21,19),-65,65,fill=c,width=2),d.arc((12,8,17,16),-65,65,fill=c,width=1)))
icon('accessibility','#333638',lambda d,c:(d.rectangle((10,3,14,7),fill=c),d.line((4,10,20,10),fill=c,width=2),d.line((12,8,12,16),fill=c,width=2),d.line((12,15,6,21),fill=c,width=2),d.line((12,15,18,21),fill=c,width=2)))
print('Original home, pause, inventory, HUD and settings artwork regenerated.')
for p in pack.glob('mw_s_*.png'):
 if p.stem.endswith('_active'):continue
 a=Image.open(p).convert('RGBA')
 # Replace icon ink; keep alpha and retain tiny inner highlight contrast.
 pixels=[]
 for r,g,b,alpha in a.getdata():
  if alpha and max(r,g,b)<110:pixels.append((226,227,228,alpha))
  elif alpha:pixels.append((54,56,58,alpha))
  else:pixels.append((0,0,0,0))
 a.putdata(pixels);a.save(p.with_name(p.stem+'_active.png'))
for n,c,border in [('u_quick.png','#858789','#5c5d60'),('u_result.png','#a0a2a4','#4a4c4e')]:
 im=Image.new('RGBA',(22,22),border);dr=ImageDraw.Draw(im)
 dr.rectangle((1,1,20,20),fill=c)
 dr.line((1,1,20,1),fill='#535557');dr.line((1,1,1,20),fill='#535557')
 dr.line((20,2,20,20),fill='#e0e1e2');dr.line((2,20,20,20),fill='#e0e1e2')
 im.save(inv/n)
# Health icons read clearly against both a bright sky and a dark cave.
# Same dimensions as the statbar contract; original new pixel silhouettes.
heart = [
 ".oo.oo...",
 "orhorro..",
 "orhrrrr.o",
 "orrrrrro.",
 ".orrrro..",
 "..orro...",
 "...oro...",
 "....o....",
 ".........",
]
# Symmetric, two-lobed 9x9 heart.
heart=[
 ".oo...oo.",
 "orho.orro",
 "orhroorro",
 "orrrrrrro",
 ".orrrrro.",
 "..orrro..",
 "...oro...",
 "....o....",
 ".........",
]
pal={'.':(0,0,0,0),'o':'#361517','r':'#e73d42','h':'#ffb0a3'}
empty={'.':(0,0,0,0),'o':'#191b1c','r':'#535557','h':'#6b6e70'}
for colors,n in [(pal,'hudbars_icon_health.png'),(empty,'hudbars_bgicon_health.png')]:
 im=Image.new('RGBA',(9,9));dr=ImageDraw.Draw(im)
 for j,row in enumerate(heart):
  for i,ch in enumerate(row):dr.point((i,j),fill=colors[ch])
 im.save(mods/'hudbars/textures'/n)
