"""Mineward original menu world, rendered offline in Blender 4.x.
Run: blender -b -t 8 -P tools/menu_scene.py
The block map is deterministic and documented in the paired map JSON.
Uses the game's bundled Pixel Perfection textures.
"""
import bpy, math, random, json, os
from pathlib import Path
from mathutils import Vector, noise
ROOT=Path(__file__).resolve().parents[1]
PACK=ROOT/'engine/textures/base/pack'
TEX=ROOT/'engine/games/unreal/mods/ITEMS/mcl_core/textures'
FLORA=ROOT/'engine/games/unreal/mods/ITEMS/mcl_flowers/textures'
OUT=Path(os.environ.get("MINEWARD_RENDER_OUTPUT",str(PACK/'mineward_lobby.png')))
rng=random.Random(62479)
bpy.ops.wm.read_factory_settings(use_empty=True)
scene=bpy.context.scene
def textured(name,path,tint=(1,1,1,1),alpha=False,bg=None):
    mat=bpy.data.materials.new(name);mat.use_nodes=True
    nd=mat.node_tree.nodes;ln=mat.node_tree.links
    p=nd.get('Principled BSDF');p.inputs['Roughness'].default_value=.88
    im=nd.new('ShaderNodeTexImage');im.image=bpy.data.images.load(str(path),check_existing=True);im.interpolation='Closest'
    mult=nd.new('ShaderNodeMixRGB');mult.blend_type='MULTIPLY';mult.inputs[0].default_value=1;mult.inputs[2].default_value=tint;ln.new(im.outputs['Color'],mult.inputs[1])
    if bg is not None:
        under=nd.new('ShaderNodeTexImage');under.image=bpy.data.images.load(str(bg),check_existing=True);under.interpolation='Closest'
        mix=nd.new('ShaderNodeMixRGB');ln.new(im.outputs['Alpha'],mix.inputs[0]);ln.new(under.outputs['Color'],mix.inputs[1]);ln.new(mult.outputs[0],mix.inputs[2]);ln.new(mix.outputs[0],p.inputs['Base Color'])
    else:
        ln.new(mult.outputs[0],p.inputs['Base Color'])
        if alpha: ln.new(im.outputs['Alpha'],p.inputs['Alpha'])
    return mat
materials=[
 textured('Grass top',TEX/'mcl_core_grass_block_top.png',(.46,.67,.30,1)),
 textured('Grass side',TEX/'mcl_core_grass_block_side_overlay.png',(.46,.67,.30,1),bg=TEX/'default_dirt.png'),
 textured('Dirt',TEX/'default_dirt.png'),
 textured('Stone',TEX/'default_stone.png'),
 textured('Sand',TEX/'default_sand.png',(.74,.79,.83,1)),
 textured('Oak bark',TEX/'default_tree.png'),
 textured('Oak end',TEX/'default_tree_top.png'),
 textured('Oak leaves',TEX/'default_leaves.png',(.37,.64,.28,1),True),
 textured('Spruce bark',TEX/'mcl_core_log_spruce.png'),
 textured('Spruce end',TEX/'mcl_core_log_spruce_top.png'),
 textured('Spruce leaves',TEX/'mcl_core_leaves_spruce.png',(.26,.52,.34,1),True),
 textured('Meadow grass',FLORA/'mcl_flowers_tallgrass.png',(.49,.75,.35,1),True),
 textured('Fern',FLORA/'mcl_flowers_fern.png',(.37,.67,.27,1),True)
]
# Map follows the block grid; lake sits at z=1 with the surrounding grassy shore.
H={}; blocks={}; bounds=(-44,49,-31,83)
def hmap(x,y):
    d=math.sqrt(((x-12)/21)**2+((y-21)/28)**2)
    n=noise.noise(Vector((x*.075,y*.075,9.31)),noise_basis='PERLIN_ORIGINAL')
    n2=noise.noise(Vector((x*.16,y*.16,6.2)),noise_basis='PERLIN_ORIGINAL')
    rim=max(0,d-.85)
    h=round(-.8+rim*7.5+n*3.1+n2*1.1)
    if y < -6: h=max(h,3+round(n*1.8+n2*.5))
    # Raised wooded banks frame the lake from both sides.
    if x < -5 and y < 12: h=max(h,3+round(n*2))
    if x > 21 and y < 18: h=max(h,4+round(n*2))
    return min(18,max(-3,h))
for x in range(bounds[0],bounds[1]):
 for y in range(bounds[2],bounds[3]):
    h=hmap(x,y);H[x,y]=h
    for z in range(-4,h):
        blocks[x,y,z]='sand' if h<=2 and z==h-1 else 'grass' if z==h-1 else 'dirt' if z>=h-3 else 'stone'
# Clearing to camera's left, foreground frame on the right, dense distant woods.
trees=[]
def plant(x,y,kind,height=None):
    if not (bounds[0]+4<x<bounds[1]-4 and bounds[2]+4<y<bounds[3]-4):return
    z=H[x,y]; 
    if z<2:return
    height=height or rng.randint(6,10)
    trees.append((x,y,z,kind,height))
    bark='spruce_log' if kind=='spruce' else 'oak_log'
    leaf='spruce_leaf' if kind=='spruce' else 'oak_leaf'
    for k in range(height):blocks[x,y,z+k]=bark
    if kind=='spruce':
        for k in range(3,height+2):
            remaining=height+1-k
            rad=0 if remaining<=0 else min(3,1+remaining//3)
            if k%2==0:rad=max(1,rad-1)
            for dx in range(-rad,rad+1):
                for dy in range(-rad,rad+1):
                    if abs(dx)==rad and abs(dy)==rad and rng.random()<.78:continue
                    if abs(dx)+abs(dy)>rad*1.7+1:continue
                    blocks.setdefault((x+dx,y+dy,z+k),leaf)
    else:
        for k in range(height-3,height+2):
            rad=2 if k<height else 1 if k==height+1 else 2
            for dx in range(-rad,rad+1):
                for dy in range(-rad,rad+1):
                    if abs(dx)==rad and abs(dy)==rad and rng.random()<.65:continue
                    blocks.setdefault((x+dx,y+dy,z+k),leaf)
# frame left margin with dark foliage and right with trunks, keep lake vista open
for x,y,kind,h in [(-13,-13,'oak',7),(-18,-9,'spruce',10),(-14,-5,'oak',8),(1,-17,'spruce',10),(7,-11,'oak',9),(12,-5,'spruce',10),(13,-5,'oak',8),(23,0,'spruce',11),(26,8,'oak',9),(-21,-16,'spruce',10),(-24,-2,'spruce',10)]:
 plant(x,y,kind,h)
for x in range(bounds[0]+5,bounds[1]-5,5):
 for y in range(bounds[2]+5,bounds[3]-5,5):
    xx=x+rng.randint(-2,2);yy=y+rng.randint(-2,2)
    if H.get((xx,yy),0)<3 or (xx+10)**2+(yy+17)**2<55:continue
    if -10<xx<15 and -17<yy<0:continue
    if any((xx-t[0])**2+(yy-t[1])**2<16 for t in trees):continue
    if rng.random()<.92:plant(xx,yy,'spruce' if rng.random()<.65 else 'oak')
# Merge exposed block surfaces into one mesh. UVs map one full pixel texture per face.
faces_def=[
 ((1,0,0),[(1,0,0),(1,1,0),(1,1,1),(1,0,1)]),
 ((-1,0,0),[(0,1,0),(0,0,0),(0,0,1),(0,1,1)]),
 ((0,1,0),[(1,1,0),(0,1,0),(0,1,1),(1,1,1)]),
 ((0,-1,0),[(0,0,0),(1,0,0),(1,0,1),(0,0,1)]),
 ((0,0,1),[(0,0,1),(1,0,1),(1,1,1),(0,1,1)]),
 ((0,0,-1),[(0,1,0),(1,1,0),(1,0,0),(0,0,0)])
]
verts=[];polys=[];mids=[]
def addface(points,i):
 n=len(verts);verts.extend(points);polys.append((n,n+1,n+2,n+3));mids.append(i)
for (x,y,z),b in blocks.items():
 if z==-4:continue
 for direction,points in faces_def:
    dx,dy,dz=direction
    if (x+dx,y+dy,z+dz) in blocks:continue
    if b=='grass':m=0 if dz==1 else 2 if dz==-1 else 1
    elif b=='oak_log':m=6 if dz else 5
    elif b=='spruce_log':m=9 if dz else 8
    else:m={'dirt':2,'stone':3,'sand':4,'oak_leaf':7,'spruce_leaf':10}[b]
    addface([(x+u,y+v,z+w) for u,v,w in points],m)
# Crossed cutout grass and fern surfaces, real foliage sprites.
for (x,y),z in H.items():
 if z<2 or (x+9)**2+(y+18)**2<9 or (x,y,z) in blocks or rng.random()>.22:continue
 if abs(x)>34 or y>47:continue
 height=rng.uniform(.43,.82);m=11 if rng.random()<.73 else 12
 addface([(x+.12,y+.12,z),(x+.88,y+.88,z),(x+.88,y+.88,z+height),(x+.12,y+.12,z+height)],m)
 addface([(x+.88,y+.12,z),(x+.12,y+.88,z),(x+.12,y+.88,z+height),(x+.88,y+.12,z+height)],m)
mesh=bpy.data.meshes.new('Mineward exposed block faces');mesh.from_pydata(verts,[],polys);mesh.update()
ob=bpy.data.objects.new('Lake world — blocks',mesh);scene.collection.objects.link(ob)
for m in materials:mesh.materials.append(m)
uv=mesh.uv_layers.new(name='Block UV')
for p,idx in zip(mesh.polygons,mids):
 p.material_index=idx
 for i,loop in enumerate(p.loop_indices):uv.data[loop].uv=[(0,0),(1,0),(1,1),(0,1)][i]
# Water surface is a single merged mesh clipped to the lake, reflecting the real trees and moon.
water=bpy.data.materials.new('Moonlit water');water.use_nodes=True
nodes=water.node_tree.nodes;links=water.node_tree.links;bs=nodes.get('Principled BSDF')
bs.inputs['Base Color'].default_value=(.025,.105,.13,1);bs.inputs['Roughness'].default_value=.21
bs.inputs['IOR'].default_value=1.333;bs.inputs['Metallic'].default_value=.16;bs.inputs['Transmission Weight'].default_value=.19
n=nodes.new('ShaderNodeTexNoise');n.inputs['Scale'].default_value=4;n.inputs['Detail'].default_value=2
bump=nodes.new('ShaderNodeBump');bump.inputs['Strength'].default_value=.15;bump.inputs['Distance'].default_value=.06
links.new(n.outputs['Fac'],bump.inputs['Height']);links.new(bump.outputs['Normal'],bs.inputs['Normal'])
wv=[];wf=[]
for (x,y),z in H.items():
 if z>=1:continue
 i=len(wv);wv.extend([(x,y,.97),(x+1,y,.97),(x+1,y+1,.97),(x,y+1,.97)]);wf.append((i,i+1,i+2,i+3))
me=bpy.data.meshes.new('Water surface');me.from_pydata(wv,[],wf);me.update();wo=bpy.data.objects.new('Still lake',me);scene.collection.objects.link(wo);me.materials.append(water)
# Sky and lighting.
world=bpy.data.worlds.new('Indigo midnight');scene.world=world;world.use_nodes=True
bg=world.node_tree.nodes.get('Background');bg.inputs['Color'].default_value=(.018,.035,.095,1);bg.inputs['Strength'].default_value=.44
def light(name,typ,loc,target,energy,color,size=None):
 data=bpy.data.lights.new(name,typ);data.energy=energy;data.color=color
 if typ=='SUN':data.angle=.08
 if size is not None and typ=='AREA':data.shape='DISK';data.size=size
 o=bpy.data.objects.new(name,data);scene.collection.objects.link(o);o.location=loc;o.rotation_euler=(Vector(target)-o.location).to_track_quat('-Z','Y').to_euler()
 return o
light('Moon rays','SUN',(40,45,38),(0,0,0),2.1,(.56,.72,1))
light('Reflected sky','AREA',(-11,-22,15),(0,12,0),2200,(.46,.62,1),23)
# camera: left shore, look diagonally across the lake
cx,cy=-12,-19
cz=H[cx,cy]+1.9
bpy.ops.object.camera_add(location=(cx+.5,cy+.5,cz))
cam=bpy.context.object;cam.name='Lobby view';cam.rotation_euler=(Vector((10,19,5.4))-cam.location).to_track_quat('-Z','Y').to_euler();cam.data.lens=23;cam.data.clip_end=250;scene.camera=cam
# Blocky moon positioned far beyond the bank, facing the camera.
def emission(name,color,strength):
 m=bpy.data.materials.new(name);m.use_nodes=True;nt=m.node_tree;nd=nt.nodes;nd.clear();em=nd.new('ShaderNodeEmission');em.inputs['Color'].default_value=(*color,1);em.inputs['Strength'].default_value=strength;out=nd.new('ShaderNodeOutputMaterial');nt.links.new(em.outputs[0],out.inputs['Surface']);return m
moonmat=bpy.data.materials.new('Moon phase from game');moonmat.use_nodes=True
nt=moonmat.node_tree;nd=nt.nodes;nd.clear()
uvn=nd.new('ShaderNodeTexCoord');sc=nd.new('ShaderNodeVectorMath');sc.operation='MULTIPLY';sc.inputs[1].default_value=(.25,.5,1);nt.links.new(uvn.outputs['UV'],sc.inputs[0])
off=nd.new('ShaderNodeVectorMath');off.operation='ADD';off.inputs[1].default_value=(0,.5,0);nt.links.new(sc.outputs[0],off.inputs[0])
im=nd.new('ShaderNodeTexImage');im.image=bpy.data.images.load(str(ROOT/'engine/games/unreal/mods/ENVIRONMENT/mcl_moon/textures/mcl_moon_moon_phases.png'));im.interpolation='Closest';nt.links.new(off.outputs[0],im.inputs['Vector'])
em=nd.new('ShaderNodeEmission');em.inputs['Strength'].default_value=3.4;nt.links.new(im.outputs['Color'],em.inputs['Color'])
trans=nd.new('ShaderNodeBsdfTransparent');mix=nd.new('ShaderNodeMixShader');nt.links.new(im.outputs['Alpha'],mix.inputs[0]);nt.links.new(trans.outputs[0],mix.inputs[1]);nt.links.new(em.outputs[0],mix.inputs[2]);out=nd.new('ShaderNodeOutputMaterial');nt.links.new(mix.outputs[0],out.inputs['Surface'])
mooncenter=Vector((72,96,42))
bpy.ops.mesh.primitive_plane_add(size=12.4,location=mooncenter)
moon=bpy.context.object;moon.name='Square moon';moon.rotation_euler=(cam.location-moon.location).to_track_quat('Z','Y').to_euler();moon.data.materials.append(moonmat)
# Thin low-density blue fog across the lake. Light scattering creates depth, not a heavy blur.
fog=bpy.data.materials.new('Lake mist');fog.use_nodes=True;nt=fog.node_tree;nt.nodes.clear();v=nt.nodes.new('ShaderNodeVolumePrincipled');v.inputs['Density'].default_value=.0035;v.inputs['Color'].default_value=(.45,.57,.8,1);v.inputs['Anisotropy'].default_value=.28;o=nt.nodes.new('ShaderNodeOutputMaterial');nt.links.new(v.outputs['Volume'],o.inputs['Volume'])
bpy.ops.mesh.primitive_cube_add(size=2,location=(5,19,5))
mist=bpy.context.object;mist.name='Atmosphere';mist.scale=(52,63,7);mist.data.materials.append(fog)
# Render with Cycles on CPU; final is a lightweight static image on the phone.
scene.render.engine='CYCLES';scene.cycles.device='CPU';scene.cycles.samples=int(os.environ.get('MINEWARD_SAMPLES','96'));scene.cycles.use_denoising=False;scene.cycles.max_bounces=6;scene.cycles.transparent_max_bounces=8;scene.cycles.volume_bounces=1
scene.render.resolution_x=1600;scene.render.resolution_y=900;scene.render.resolution_percentage=int(os.environ.get('MINEWARD_SCALE','80'))
scene.view_settings.view_transform='AgX';scene.view_settings.look='AgX - Medium High Contrast';scene.view_settings.exposure=.65
scene.render.image_settings.file_format='PNG';scene.render.image_settings.color_mode='RGB';scene.render.filepath=str(OUT)
scene.use_nodes=True;nt=scene.node_tree;nt.nodes.clear();rl=nt.nodes.new('CompositorNodeRLayers');glow=nt.nodes.new('CompositorNodeGlare');glow.glare_type='FOG_GLOW';glow.threshold=1.3;glow.quality='MEDIUM';glow.size=8;out=nt.nodes.new('CompositorNodeComposite');nt.links.new(rl.outputs['Image'],glow.inputs['Image']);nt.links.new(glow.outputs['Image'],out.inputs['Image'])
if os.environ.get('MINEWARD_SAVE_BLEND'):
 bpy.ops.wm.save_as_mainfile(filepath=os.environ['MINEWARD_SAVE_BLEND'])
(ROOT/'tools/menu_scene_map.json').write_text(json.dumps({'seed':62479,'bounds':bounds,'heights':[[x,y,z] for (x,y),z in H.items()],'trees':trees,'water':.97,'camera':list(cam.location),'look_at':[10,19,5.4]},separators=(',',':')))
bpy.ops.render.render(write_still=True)
