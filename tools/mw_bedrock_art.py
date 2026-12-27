"""Original Mineward flat pixel UI textures and a readable pixel typeface."""
from pathlib import Path
from PIL import Image,ImageDraw,ImageOps,ImageEnhance
from fontTools.fontBuilder import FontBuilder
from fontTools.pens.ttGlyphPen import TTGlyphPen
import unicodedata
root=Path(__file__).resolve().parents[1]
pack=root/'engine/textures/base/pack'
fonts=root/'engine/fonts'
# Draw a consistent beveled surface for formspec 9-slice scaling.
def surface(name, center,hi,lo,edge='#202020'):
 im=Image.new('RGB',(16,16),edge);d=ImageDraw.Draw(im)
 d.rectangle((1,1,14,14),fill=center)
 d.rectangle((1,1,14,2),fill=hi);d.rectangle((1,1,2,14),fill=hi)
 d.rectangle((1,13,14,14),fill=lo);d.rectangle((13,1,14,14),fill=lo)
 im.save(pack/(name+'.png'))
surface('mw_gray','#474747','#636363','#333333')
surface('mw_gray_hover','#555555','#777777','#3d3d3d')
surface('mw_gray_pressed','#373737','#252525','#626262')
surface('mw_light','#c9cacc','#f8f8fa','#a4a5a8')
surface('mw_green','#397d25','#60aa3c','#286115')
surface('mw_green_hover','#4d9534','#81c35c','#2f6b22')
surface('mw_dark','#303030','#434343','#202020')
surface('mw_red','#96332b','#c75b48','#6b211d')
surface('mw_purple','#6940a4','#a27ce0','#452870')
surface('mw_light_pressed','#a9aaad','#77787a','#d9dadd')
surface('mw_green_pressed','#286115','#19490c','#60aa3c')
surface('mw_dark_hover','#3b3c3e','#55565a','#252525')
surface('mw_dark_pressed','#292a2b','#1c1c1d','#505154')
surface('mw_selected','#2e651b','#579b32','#1f4813')
surface('mw_selected_hover','#356e20','#65a13e','#285016')
surface('mw_selected_pressed','#26601a','#15470f','#63a33d')

# Rendered Mineward landscape, not an official Minecraft asset.
a=Image.open(pack/'unreal_0.png').convert('RGB')
ImageOps.fit(a,(640,360),Image.Resampling.LANCZOS,centering=(.5,.62)).save(pack/'mw_world_preview.png',optimize=True)
ImageEnhance.Brightness(ImageOps.fit(a,(1280,720),Image.Resampling.LANCZOS,centering=(.5,.6))).enhance(.29).save(pack/'mw_world_bg.png',optimize=True)
# Original 16x16 menu icons. Simple recognizable silhouettes.
def icon(name,bg,draw):
 im=Image.new('RGBA',(16,16),(0,0,0,0));d=ImageDraw.Draw(im)
 d.rectangle((0,0,15,15),fill='#1d1d1d');d.rectangle((1,1,14,14),fill=bg);draw(d)
 im.resize((64,64),Image.Resampling.NEAREST).save(pack/('mw_i_'+name+'.png'))
icon('world','#99c8f0',lambda d:(d.rectangle((2,10,13,13),fill='#4e8d38'),d.polygon([(2,11),(6,6),(10,10),(13,8),(13,13),(2,13)],fill='#558a44'),d.rectangle((8,3,11,5),fill='#fff6cf'),d.rectangle((2,12,5,13),fill='#4c84c5')))
icon('realm','#342441',lambda d:(d.rectangle((3,2,12,13),fill='#8d66cf'),d.rectangle((5,4,10,11),fill='#6c28ac'),d.rectangle((5,4,7,5),fill='#b88ae5'),d.rectangle((9,9,10,11),fill='#aa67dd')))
icon('server','#2a628e',lambda d:(d.ellipse((2,2,13,13),fill='#57a5dd'),d.polygon([(4,3),(8,3),(9,6),(7,8),(5,7)],fill='#79b85a'),d.polygon([(10,6),(13,7),(11,11),(8,13),(8,10)],fill='#7dc663')))
icon('friends','#5b4679',lambda d:(d.rectangle((2,3,7,8),fill='#c98c65'),d.rectangle((8,7,13,12),fill='#bd895f'),d.rectangle((2,2,7,3),fill='#594039'),d.rectangle((8,6,13,7),fill='#51342d'),d.point((3,5),fill='#272222'),d.point((6,5),fill='#272222'),d.point((9,9),fill='#272222'),d.point((12,9),fill='#272222')))
icon('edit','#484848',lambda d:(d.line((4,12,12,4),fill='#eee',width=3),d.polygon([(3,13),(3,10),(6,13)],fill='#fff'),d.line((9,3,13,7),fill='#b8b8b8',width=2)))
icon('general','#514239',lambda d:(d.rectangle((6,2,9,13),fill='#c79860'),d.rectangle((2,6,13,9),fill='#c79860'),d.rectangle((4,4,11,11),fill='#b58044'),d.rectangle((6,6,9,9),fill='#493e34')))
icon('advanced','#565656',lambda d:(d.rectangle((3,3,12,12),fill='#a5a4a3'),d.rectangle((5,7,10,12),fill='#252525'),d.rectangle((5,10,10,11),fill='#ec9a4e')))
icon('cheats','#383e48',lambda d:(d.polygon([(8,2),(13,7),(8,13),(2,7)],fill='#4cc8b3'),d.polygon([(8,4),(10,7),(8,11),(5,7)],fill='#bfebdd')))
icon('packs','#504232',lambda d:(d.rectangle((2,4,13,12),fill='#bd914e'),d.rectangle((2,7,13,8),fill='#72532e'),d.rectangle((7,7,9,10),fill='#dad0ad')))
# Build original pixel TTF from the same modular grid as the lobby wordmark.
# Rows are five bits each, all new glyphs are manually authored.
glyphs={
'A':'0E,11,11,1F,11,11,11','B':'1E,11,11,1E,11,11,1E','C':'0F,10,10,10,10,10,0F','D':'1E,11,11,11,11,11,1E','E':'1F,10,10,1E,10,10,1F','F':'1F,10,10,1E,10,10,10','G':'0F,10,10,13,11,11,0F','H':'11,11,11,1F,11,11,11','I':'1F,04,04,04,04,04,1F','J':'07,02,02,02,12,12,0C','K':'11,12,14,18,14,12,11','L':'10,10,10,10,10,10,1F','M':'11,1B,15,15,11,11,11','N':'11,19,15,13,11,11,11','O':'0E,11,11,11,11,11,0E','P':'1E,11,11,1E,10,10,10','Q':'0E,11,11,11,15,12,0D','R':'1E,11,11,1E,14,12,11','S':'0F,10,10,0E,01,01,1E','T':'1F,04,04,04,04,04,04','U':'11,11,11,11,11,11,0E','V':'11,11,11,11,11,0A,04','W':'11,11,11,11,15,1B,11','X':'11,11,0A,04,0A,11,11','Y':'11,11,0A,04,04,04,04','Z':'1F,01,02,04,08,10,1F',
'a':'00,00,0E,01,0F,11,0F','b':'10,10,1E,11,11,11,1E','c':'00,00,0F,10,10,10,0F','d':'01,01,0F,11,11,11,0F','e':'00,00,0E,11,1F,10,0F','f':'03,04,04,0E,04,04,04','g':'00,00,0F,11,0F,01,0E','h':'10,10,1E,11,11,11,11','i':'04,00,0C,04,04,04,0E','j':'02,00,02,02,02,12,0C','k':'10,10,12,14,18,14,12','l':'0C,04,04,04,04,04,06','m':'00,00,1A,15,15,15,15','n':'00,00,1E,11,11,11,11','o':'00,00,0E,11,11,11,0E','p':'00,00,1E,11,1E,10,10','q':'00,00,0F,11,0F,01,01','r':'00,00,16,19,10,10,10','s':'00,00,0F,10,0E,01,1E','t':'04,04,1F,04,04,04,03','u':'00,00,11,11,11,11,0F','v':'00,00,11,11,11,0A,04','w':'00,00,11,11,15,15,0A','x':'00,00,11,0A,04,0A,11','y':'00,00,11,11,0F,01,0E','z':'00,00,1F,02,04,08,1F',
'0':'0E,11,13,15,19,11,0E','1':'04,0C,04,04,04,04,0E','2':'0E,11,01,02,04,08,1F','3':'1E,01,01,0E,01,01,1E','4':'02,06,0A,12,1F,02,02','5':'1F,10,10,1E,01,01,1E','6':'06,08,10,1E,11,11,0E','7':'1F,01,02,04,08,08,08','8':'0E,11,11,0E,11,11,0E','9':'0E,11,11,0F,01,02,0C',
' ':'00,00,00,00,00,00,00','.':'00,00,00,00,00,00,04',',':'00,00,00,00,00,04,08',':':'00,04,04,00,04,04,00',';':'00,04,04,00,04,04,08','!':'04,04,04,04,04,00,04','?':'0E,11,01,02,04,00,04','-':'00,00,00,1F,00,00,00','_':'00,00,00,00,00,00,1F','+':'00,04,04,1F,04,04,00','=':'00,00,1F,00,1F,00,00','/':'01,01,02,04,08,10,10','\\':'10,10,08,04,02,01,01','(':'02,04,08,08,08,04,02',')':'08,04,02,02,02,04,08','[':'0E,08,08,08,08,08,0E',']':'0E,02,02,02,02,02,0E','<':'01,02,04,08,04,02,01','>':'10,08,04,02,04,08,10','"':'0A,0A,0A,00,00,00,00',"'":'04,04,08,00,00,00,00','&':'0C,12,14,08,15,12,0D','%':'19,19,02,04,08,13,13','#':'0A,0A,1F,0A,1F,0A,0A','*':'00,15,0E,1F,0E,15,00','@':'0E,11,17,15,17,10,0F','|':'04,04,04,04,04,04,04','~':'00,00,09,16,00,00,00'}
rows={k:[int(x,16) for x in v.split(',')] for k,v in glyphs.items()}
for c in 'áéíóúÁÉÍÓÚñÑüÜ':
 b=unicodedata.normalize('NFD',c)[0];rows[c]=rows[b]
for c,b in {'¿':'?','¡':'!','–':'-','—':'-'}.items():rows[c]=rows[b]
def make_font(bold=False):
 order=['.notdef']+['uni%04X'%ord(c) for c in rows]
 glyphmap={}
 def make(c,rs):
  pen=TTGlyphPen(None)
  def rect(x,y,w,h):
   pen.moveTo((x,y));pen.lineTo((x,y+h));pen.lineTo((x+w,y+h));pen.lineTo((x+w,y));pen.closePath()
  for y,bits in enumerate(rs):
   # Merge contiguous runs so adjacent squares do not create interior seams.
   x=0
   while x<5:
    if not (bits&(16>>x)):x+=1;continue
    k=x+1
    while k<5 and bits&(16>>k):k+=1
    rect(x*100+45,(6-y)*100,(k-x)*100+(12 if bold else 0),100+(10 if bold else 0))
    x=k
  if c in 'áéíóúÁÉÍÓÚ':rect(245,742,100,70);rect(345,812,90,55)
  if c in 'ñÑ':rect(145,755,100,65);rect(245,795,100,65);rect(345,755,100,65)
  if c in 'üÜ':rect(145,760,85,85);rect(345,760,85,85)
  return pen.glyph()
 glyphmap['.notdef']=make('',rows['?'])
 for c,rs in rows.items():glyphmap['uni%04X'%ord(c)]=make(c,rs)
 fb=FontBuilder(1000,isTTF=True);fb.setupGlyphOrder(order);fb.setupCharacterMap({ord(c):'uni%04X'%ord(c) for c in rows})
 fb.setupGlyf(glyphmap);fb.setupHorizontalMetrics({n:(600,0) for n in order})
 fb.setupHorizontalHeader(ascent=880,descent=-160);fb.setupNameTable({'familyName':'Mineward Pixel','styleName':'Bold' if bold else 'Regular','uniqueFontIdentifier':'MinewardPixel'+('Bold' if bold else 'Regular'),'fullName':'Mineward Pixel '+('Bold' if bold else 'Regular'),'psName':'MinewardPixel-'+('Bold' if bold else 'Regular')})
 fb.setupOS2(sTypoAscender=880,sTypoDescender=-160,usWinAscent=950,usWinDescent=160,usWeightClass=700 if bold else 400)
 fb.setupPost();fb.setupMaxp();fb.save(fonts/('MinewardPixel-Bold.ttf' if bold else 'MinewardPixel-Regular.ttf'))
make_font();make_font(True)
