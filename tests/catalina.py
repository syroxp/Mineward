"""Local bundle audit. A smoke test only runs on genuine Intel Catalina."""
from pathlib import Path
import os, platform, plistlib, re, subprocess as sp, sys, tempfile

def output(*cmd):
    return sp.check_output([str(c) for c in cmd],text=True)

def check(ok, msg):
    if not ok:
        raise SystemExit(msg)

check(sys.platform == "darwin","No se ha validado Catalina. Se requiere macOS.")
contents = Path(sys.argv[1]).resolve() / 'Contents'
with (contents/'Info.plist').open('rb') as f:
    plist = plistlib.load(f)
check(plist['LSMinimumSystemVersion']=='10.15','Destino incorrecto')
exe=contents/'MacOS'/plist['CFBundleExecutable']
check(exe.is_file(),'Falta el ejecutable')
res=contents/'Resources'
check((res/'games/unreal/game.conf').is_file(),'Falta Unreal')
for idx in range(6):
    check((res/f'textures/base/pack/unreal_{idx}.png').is_file(),'Falta una cara del panorama')
for f in contents.rglob('*'):
    if f.is_symlink() or not f.is_file() or (f!=exe and not os.access(f,os.X_OK) and f.suffix!='.dylib'):
        continue
    if 'Mach-O' not in output('file','-b',f):
        continue
    check('x86_64' in output('lipo','-archs',f).split(),f'Sin Intel en {f}')
    load=output('otool','-arch','x86_64','-l',f)
    minimum=re.search(r'cmd LC_(?:BUILD_VERSION|VERSION_MIN_MACOSX)\s+cmdsize \d+\s+(?:platform \w+\s+)?(?:minos|version) (\d+)\.(\d+)',load)
    check(minimum is not None and tuple(map(int,minimum.groups())) <= (10,15), f'Destino posterior a Catalina o desconocido en {f}')
    for line in output('otool','-arch','x86_64','-L',f).splitlines()[1:]:
        dep=line.strip().split(' (compatibility')[0]
        check(dep.startswith(('@','/usr/lib/','/System/Library/')),f'Dependencia externa en {f} {dep}')
    print('x86_64',minimum.group(0).split()[-1],f.name)
check(platform.machine()=='x86_64' and platform.mac_ver()[0].startswith('10.15'),
      'Solo análisis estático. Falta ejecutar en macOS Catalina Intel.')
with tempfile.TemporaryDirectory() as temp:
    os.environ['MINETEST_USER_PATH']=temp
    print(output(exe,'--version'))
    check('unreal' in output(exe,'--gameid','list'),'Juego no detectado')
    sp.run([sys.executable, str(Path(__file__).with_name('verify.py')),str(exe),str(Path.cwd()/'qa-catalina')],check=True)
print('Catalina Intel: prueba de arranque, inventario y persistencia superada.')
