"""Unreal 0.1 original UI sprites. Optional offline build tool (Pillow). CC0-1.0."""
from pathlib import Path
from PIL import Image, ImageDraw
from random import Random
engine=Path(__file__).resolve().parents[1]/'engine'
pack=engine/'textures/base/pack'
game=engine/'games/unreal'
hud=game/'mods/HUD'
inv=hud/'mcl_inventory/textures'
rng=Random(41721)
ink='#101c2c'
def canvas(x,y):
    global im,d
    im=Image.new('RGBA',(x,y))
    d=ImageDraw.Draw(im)
def save(file):
    im.save(file)
def rect(box,c):
    d.rectangle(box,fill=c)
def frame(w,h,outline,light,shadow,inside,n=1):
    canvas(w,h)
    for i,c in enumerate([outline,shadow,inside]):
        rect((i*n,i*n,w-1-i*n,h-1-i*n),c)
    rect((n,n,w-1-n,2*n-1),light)
    rect((n,n,2*n-1,h-1-2*n),light)
# Letterforms are defined in a 7x9 modular grid, then bevelled and extruded.
letters=[
    ['1100011', '1110111', '1111111', '1101011', '1100011', '1100011', '1100011', '1100011', '1100011'],
    ['11111', '11111', '00100', '00100', '00100', '00100', '00100', '11111', '11111'],
    ['1100011', '1110011', '1110011', '1111011', '1101111', '1100111', '1100111', '1100011', '1100011'],
    ['111111', '111111', '110000', '110000', '111110', '111110', '110000', '111111', '111111'],
    ['1100011', '1100011', '1100011', '1100011', '1100011', '1101011', '1111111', '1110111', '1100011'],
    ['0111110', '1111111', '1100011', '1100011', '1111111', '1111111', '1100011', '1100011', '1100011'],
    ['1111110', '1111111', '1100011', '1100011', '1111110', '1111100', '1101110', '1100111', '1100011'],
    ['1111100', '1111110', '1100111', '1100011', '1100011', '1100011', '1100111', '1111110', '1111100']
]
cells=set()
base=6
for glyph in letters:
    for y,row in enumerate(glyph):
        for x,c in enumerate(row):
            if c=='1':
                for u in range(4):
                    for v in range(4):
                        cells.add((base+x*4+u,5+y*4+v))
    base+=4*len(row)+5
canvas(base+2,56)
for x,y in cells:
    rect((x-3,y-3,x+3,y+12),ink)
for dy,c in [(9,'#133545'),(7,'#20515a'),(5,'#2b7979'),(3,'#4ca89a')]:
    for x,y in cells:
        d.point((x,y+dy),c)
for x,y in sorted(cells):
    c=['#fffbed','#f9f5e6','#eceadf','#d7dddb','#c0cfcc'][(y-5)//8]
    if (x,y-1) not in cells or (x-1,y) not in cells: c='#ffffff'
    elif (x+1,y) not in cells or (x,y+1) not in cells: c='#75899a'
    elif (x,y+2) not in cells: c='#96acb7'
    elif (x//2*17 + (y//2)*23)%71==0:c='#becdc8'
    d.point((x,y),c)
save(pack/'unreal_title.png')
save(game/'menu/header.png')
# Menu buttons are nine-sliced by formspec.
for name,high,mid,low in [('slate','#8aa7b8','#425972','#213248'),
                          ('jade','#9ae7b1','#28785e','#134638'),
                          ('hover','#b3f9ee','#368f8a','#1c5261'),
                          ('down','#255261','#244052','#143244'),
                          ('rust','#eda38b','#9f514d','#652f39')]:
    frame(24,24,ink,high,low,mid,2)
    rect((2,18,21,19),low)
    rect((2,2,4,3),'#d8f1df')
    save(pack/('u_'+name+'.png'))
# Grass and stone cube, with an inset luminous crystal.
canvas(32,32)
d.polygon([(1,8),(15,1),(30,8),(30,24),(16,31),(1,24)],fill=ink)
d.polygon([(3,10),(15,16),(15,28),(3,22)],fill='#a97349')
d.polygon([(17,16),(28,10),(28,22),(17,28)],fill='#604439')
for x,y in [(4,18),(7,21),(11,19),(10,24),(20,21),(26,18)]:
    rect((x,y,x+1,y+1),'#745137' if x<16 else '#986741')
d.polygon([(3,9),(15,14),(15,20),(3,14)],fill='#4d9957')
d.polygon([(17,14),(28,9),(28,14),(17,20)],fill='#296256')
d.polygon([(3,8),(15,3),(28,8),(16,14)],fill='#91da63')
rect((10,7,12,8),'#c3ee76');rect((19,9,21,10),'#6eb957')
rect((21,19,23,21),'#52e2cb');rect((21,19,21,19),'#edffef')
save(pack/'u_cube.png');save(game/'menu/icon.png')
im.resize((256,256),Image.Resampling.NEAREST).save(pack/'u_app.png')
im.resize((192,192),Image.Resampling.NEAREST).save(engine/'android/app/src/main/res/mipmap/ic_launcher.png')
im.resize((1024,1024),Image.Resampling.NEAREST).save(engine/'misc/luanti-icon.icns')
# Dedicated slot textures separate the crafting result and the quick bar.
frame(22,22,'#53636a','#53636a','#fff7da','#a2afa9')
save(hud/'mcl_formspec/textures/mcl_formspec_itemslot.png')
frame(22,22,'#216054','#358773','#efffd1','#a9c9ad')
save(inv/'u_quick.png')
frame(22,22,'#885727','#cb853e','#ffe3a0','#efd19c')
save(inv/'u_result.png')
frame(42,42,ink,'#fff7df','#908b7c','#e3dfcb',2)
rect((4,4,37,5),'#faf1d7')
save(hud/'mcl_base_textures/textures/mcl_base_textures_background9.png')
frame(10,10,'#162b35','#233944','#8ba89b','#395763')
save(inv/'mcl_inventory_background9.png')
for name,light,shadow,body in [('','#8ebdaf','#213e4a','#486b71'),('_pressed','#193746','#749a91','#254750')]:
    frame(6,6,ink,light,shadow,body)
    save(inv/('mcl_inventory_button9'+name+'.png'))
for active in (True,False):
    for lower in (True,False):
        frame(32,32,ink,'#f9e9c0' if active else '#8ba9ae','#496368','#e3dfcb' if active else '#738990',2)
        rect((4,26 if lower else 2,27,29 if lower else 5),'#fbb35c' if active else '#496368')
        save(inv/('crafting_creative_'+('active' if active else 'inactive')+('_down' if lower else '')+'.png'))
canvas(182,22)
rect((0,0,181,21),'#0d1a25ee')
for i in range(9):
    x=2+i*20
    rect((x,2,x+17,19),'#213342ce')
    rect((x,2,x+17,2),'#66818a')
save(inv/'mcl_inventory_hotbar.png')
canvas(24,24)
for i,c in enumerate([ink,'#ffbb55','#ffe29a']):
    d.rectangle((i,i,23-i,23-i),outline=c)
save(inv/'mcl_inventory_hotbar_selected.png')
