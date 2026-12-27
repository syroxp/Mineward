"""Finish the rendered game texture: subtle edge-preserving noise reduction and
menu readability grade. No title, controls, or text are baked into the backdrop.
"""
import sys
from pathlib import Path
from PIL import Image
import numpy as np
root=Path(__file__).resolve().parents[1]
raw=Image.open(sys.argv[1]).convert('RGB')
a=np.array(raw,np.float32)/255
# Small bilateral pass preserves the square block edges and actual texture pixels.
r=2
pad=np.pad(a,((r,r),(r,r),(0,0)),mode='edge')
h,w,_=a.shape
acc=np.zeros_like(a);weights=np.zeros((h,w,1),np.float32)
for j in range(-r,r+1):
 for i in range(-r,r+1):
  b=pad[r+j:r+j+h,r+i:r+i+w]
  color=np.mean((a-b)**2,axis=2,keepdims=True)
  weight=np.exp(-(i*i+j*j)/2.8-color/(2*.038**2))
  acc+=b*weight;weights+=weight
filtered=acc/weights
x=np.linspace(0,1,w,dtype=np.float32)[None,:]
y=np.linspace(0,1,h,dtype=np.float32)[:,None]
left=.17*np.exp(-((x)/.35)**2)
vignette=.10*np.clip(((x-.52)/.78)**2+((y-.50)/.83)**2,0,1)
f=filtered*(1-left-vignette)[:,:,None]
out=Image.fromarray(np.clip(f*255,0,255).astype('uint8'))
out.save(root/'engine/textures/base/pack/mineward_lobby.png',optimize=True)
print('Backdrop:',out.size,'RGB', 'one texture')
