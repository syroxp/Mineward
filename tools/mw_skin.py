#!/usr/bin/env python3
"""Generate Mineward's original wide-arm explorer skin.
The game's existing B3D UVs are legacy 64x32, so project them into a full
64x64 standard skin too. The PNG atlas can be imported in compatible editors.
No proprietary or upstream skin pixels are used.
"""
from pathlib import Path
from PIL import Image
import random

ROOT=Path(__file__).resolve().parents[1]
TARGET=ROOT/'engine/games/unreal/mods/PLAYER/mcl_skins/textures'
OUT=ROOT/'docs'
rng=random.Random(1426)
im=Image.new('RGBA',(64,32))
tones={
 'skin':(174,119,82),'hair':(61,42,28),'teal':(19,149,153),
 'pants':(57,65,125),'boots':(57,59,71),'mouth':(94,55,40)
}
def shade(rgb,delta):
    return tuple(max(0,min(255,c+delta)) for c in rgb)+(255,)
def patch(x,y,w,h,tone,light=0):
    for j in range(h):
        for i in range(w):
            delta=rng.choice((-10,-6,-3,0,0,5,9))+light
            im.putpixel((x+i,y+j),shade(tones[tone],delta))
def line(x,y,w,h,tone,light=0):
    patch(x,y,w,h,tone,light)
# Head six faces. Hair is short with distinctive diagonal fringe and sideburns.
patch(8,0,8,8,'hair',8);patch(16,0,8,8,'skin',-12)
for x in (0,8,16,24): patch(x,8,8,8,'skin',0 if x==8 else -7)
for x in (0,16,24):
    line(x,8,8,3,'hair',0);line(x,11,8,1,'hair',-3)
line(0,12,2,3,'hair',-10);line(22,12,2,3,'hair',-10)
line(24,12,8,3,'hair',-4)
line(8,8,8,2,'hair',5);line(8,10,3,1,'hair',-2);line(15,10,1,2,'hair',-2)
# Two eye whites with marine-blue pupils and a simple subtle nose/mouth.
for x in (9,13):
    im.putpixel((x,11),shade(tones['skin'],-19));im.putpixel((x+1,11),shade(tones['skin'],-19))
for x in (9,14): im.putpixel((x,12),(235,225,211,255))
for x in (10,13): im.putpixel((x,12),(45,77,125,255))
im.putpixel((11,13),shade(tones['skin'],12));im.putpixel((12,13),shade(tones['skin'],-11))
line(10,14,4,2,'mouth',10)
im.putpixel((11,14),shade(tones['skin'],-10));im.putpixel((12,14),shade(tones['skin'],-10))
line(11,15,2,1,'mouth',-12)
# Wide torso / short-sleeve shirt and an asymmetric seam at the bottom.
patch(20,16,8,4,'teal',8);patch(28,16,8,4,'teal',-16)
for x,w,light in ((16,4,-10),(20,8,5),(28,4,-8),(32,8,-4)): patch(x,20,w,12,'teal',light)
line(22,20,4,1,'skin',-6);line(23,21,2,1,'skin',-7)
line(20,30,8,2,'pants',5);line(21,30,2,1,'teal',-8);line(32,31,8,1,'pants',0)
line(16,31,4,1,'pants',-5);line(28,31,4,1,'pants',-5)
# sleeve / arm lower 9px skin.
patch(44,16,4,4,'teal',10);patch(48,16,4,4,'skin',-15)
for x,light in ((40,-10),(44,5),(48,-6),(52,-5)):
    patch(x,20,4,3,'teal',light);patch(x,23,4,9,'skin',light)
    line(x,22,4,1,'teal',light-12)
# Legs with linen trousers and charcoal footwear.
patch(4,16,4,4,'pants',7);patch(8,16,4,4,'boots',-12)
for x,light in ((0,-7),(4,5),(8,-7),(12,-4)):
    patch(x,20,4,9,'pants',light)
    patch(x,29,4,3,'boots',light)
line(4,29,4,1,'boots',12)
line(4,23,1,5,'pants',-10)
# Runtime source atlas.
im.save(TARGET/'mw_explorer_legacy.png')
# Standard 64x64 layout, with independent mirrored left limb faces on lower
# atlas. Outer layers intentionally transparent; body/head are opaque.
full=Image.new('RGBA',(64,64))
full.paste(im,(0,0))
def mirror_limb(src,dst):
    sx,sy=src;dx,dy=dst
    def copy(x,y,w,h,X,Y):
        full.paste(im.crop((x,y,x+w,y+h)).transpose(Image.Transpose.FLIP_LEFT_RIGHT),(X,Y))
    copy(sx+4,sy,4,4,dx+4,dy);copy(sx+8,sy,4,4,dx+8,dy)
    copy(sx+8,sy+4,4,12,dx,dy+4);copy(sx+4,sy+4,4,12,dx+4,dy+4)
    copy(sx,sy+4,4,12,dx+8,dy+4);copy(sx+12,sy+4,4,12,dx+12,dy+4)
mirror_limb((0,16),(16,48));mirror_limb((40,16),(32,48))
full.save(OUT/'Mineward-Explorer-64.png')
print('Wrote original 64x32 engine texture and 64x64 standard skin.')
