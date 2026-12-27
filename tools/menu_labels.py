"""Original small pixel letterforms for the Mineward lobby (CC0 artwork)."""
from pathlib import Path
from PIL import Image,ImageDraw
pack=Path(__file__).resolve().parents[1]/'engine/textures/base/pack'
# 5x7 glyphs, encoded as seven rows of five bits.
rows={
'M':'17,1B,15,15,11,11,11','I':'1F,04,04,04,04,04,1F','N':'11,19,15,13,11,11,11','E':'1F,10,10,1E,10,10,1F','W':'11,11,11,11,15,1B,11','A':'0E,11,11,1F,11,11,11','R':'1E,11,11,1E,14,12,11','D':'1E,11,11,11,11,11,1E',
'P':'1E,11,11,1E,10,10,10','S':'0F,10,10,0E,01,01,1E','Q':'0E,11,11,11,15,12,0D','J':'07,02,02,02,12,12,0C','C':'0F,10,10,10,10,10,0F',
'a':'00,00,0E,01,0F,11,0F','l':'0C,04,04,04,04,04,06','y':'00,00,11,11,0F,01,0E','e':'00,00,0E,11,1F,10,0F','t':'04,04,1F,04,04,04,03','i':'04,00,0C,04,04,04,0E','n':'00,00,1E,11,11,11,11','g':'00,00,0F,11,0F,01,0E','s':'00,00,0F,10,0E,01,1E','r':'00,00,16,19,10,10,10','k':'10,10,12,14,18,14,12','p':'00,00,1E,11,1E,10,10','c':'00,00,0F,10,10,10,0F','v':'00,00,11,11,11,0A,04','u':'00,00,11,11,11,11,0F','o':'00,00,0E,11,11,11,0E','d':'01,01,0F,11,11,11,0F','m':'00,00,1A,15,15,15,15','j':'02,00,06,02,02,12,0C','h':'10,10,1E,11,11,11,11','b':'10,10,1E,11,11,11,1E','f':'03,04,04,0E,04,04,04',
'&':'0C,12,14,08,15,12,0D','1':'04,0C,04,04,04,04,0E','2':'0E,11,01,02,04,08,1F','3':'1E,01,01,0E,01,01,1E','4':'02,06,0A,12,1F,02,02','5':'1F,10,10,1E,01,01,1E','6':'06,08,10,1E,11,11,0E','.':'00,00,00,00,00,00,04',' ':'00,00,00,00,00,00,00'
}
glyphs={k:[int(v,16) for v in s.split(',')] for k,s in rows.items()}
def bitmap(text,size=1,color=(244,246,250,255),shadow=True):
    w=(len(text)*6-1)*size; h=7*size
    im=Image.new('RGBA',(w+(size if shadow else 0),h+(size if shadow else 0)))
    d=ImageDraw.Draw(im)
    for offset,c in ([(size,(0,0,0,125)),(0,color)] if shadow else [(0,color)]):
        for i,ch in enumerate(text):
            for j,bits in enumerate(glyphs[ch]):
                for x in range(5):
                    if bits & (16>>x):
                        xx=(i*6+x)*size+offset;yy=j*size+offset
                        d.rectangle((xx,yy,xx+size-1,yy+size-1),fill=c)
    return im
bitmap('MINEWARD',16,shadow=False).save(pack/'mw_wordmark.png')
# Texture includes generous transparent tap target; typography remains a flat left-aligned label.
labels={'play_en':'Play','settings_en':'Settings','market_en':'Marketplace','quit_en':'Save & Quit','play_es':'Jugar','settings_es':'Ajustes','market_es':'Contenido','quit_es':'Salir','version':'1.26.5'}
for key,text in labels.items():
    for pressed in (False,True):
        glyph=bitmap(text,4,color=(255,255,255,255) if pressed else (224,227,229,255))
        im=Image.new('RGBA',(504,96))
        im.alpha_composite(glyph,(0,(96-glyph.height)//2))
        im.save(pack/('mw_'+key+('_active' if pressed else '')+'.png'))

bitmap('1.26.5',4).save(pack/'mw_version.png')
