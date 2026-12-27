"""Create compact control-scheme diagrams from Mineward's original control art."""
from pathlib import Path
from PIL import Image, ImageDraw
p=Path(__file__).resolve().parents[1]/'engine/textures/base/pack'
for scheme in ('dpad','joystick','buttons'):
 im=Image.new('RGBA',(240,104),(38,39,41,255))
 d=ImageDraw.Draw(im)
 d.rectangle((3,3,236,100),outline=(96,97,100,255),width=2)
 def paste(n,x,y,sz):
  a=Image.open(p/('mw_touch_'+n+'.png')).convert('RGBA')
  a.thumbnail((sz,sz),Image.Resampling.NEAREST)
  im.alpha_composite(a,(x,y))
 for i,n in enumerate(('emotes','chat','pause','camera')):
  paste(n,94+i*14,7,13)
 paste('dpad' if scheme=='dpad' else 'joystick_idle',16,45,45)
 paste('jump',194,45,23)
 paste('sneak',194,73,23)
 if scheme=='buttons':
  paste('dig',157,46,22)
  paste('place',157,73,22)
  d.line((115,52,125,52),fill='white',width=1);d.line((120,47,120,57),fill='white',width=1)
 d.rectangle((82,84,158,96),outline=(179,180,181,255),width=1)
 for x in range(91,158,9):d.line((x,85,x,95),fill=(128,129,130,255))
 im.save(p/('mw_control_'+scheme+'.png'),optimize=True)
