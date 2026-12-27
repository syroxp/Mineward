"""Verify the Android package shape; requires the Android SDK build tools.
Usage: python3 tests/verify_android_release.py Mineward-1.26.6-ARMv7.apk /path/to/build-tools/35.0.0
"""
import io
from pathlib import Path
import struct
import re
import subprocess
import sys
import zipfile

apk = Path(sys.argv[1]).resolve()
build_tools = Path(sys.argv[2]).resolve()

def tool(executable, *args):
    p = subprocess.run([str(build_tools / executable), *map(str,args)], check=True,
                       text=True, capture_output=True)
    return p.stdout

badging = tool("aapt", "dump", "badging", apk)
pkg = re.search(r"package: name='(org\.mineward\.game(?:\.preview|\.fixed|\.ui|\.bee|\.v25|\.v26)?)'",badging).group(1)
assert f"package: name='{pkg}'" in badging
assert "versionName='1.26.6'" in badging
assert "application-label:'Mineward'" in badging
assert "native-code: 'armeabi-v7a'" in badging
assert "sdkVersion:'21'" in badging
manifest = tool("aapt", "dump", "xmltree", apk, "AndroidManifest.xml")
assert manifest.count("android:screenOrientation(0x0101001e)=(type 0x10)0x6") == 2
with zipfile.ZipFile(apk) as package:
    assert package.testzip() is None
    libs = sorted(n for n in package.namelist() if n.startswith("lib/") and n.endswith(".so"))
    assert libs == ["lib/armeabi-v7a/libc++_shared.so", "lib/armeabi-v7a/libluanti.so"]
    for name in libs:
        data = package.read(name)
        assert data[:6] == b"\x7fELF\x01\x01"
        assert struct.unpack_from("<H",data,18)[0] == 40
    native = package.read("lib/armeabi-v7a/libluanti.so")
    assert b"setStartupProgress\x00" in native
    for hook in [b"setMinewardHomeVisible",b"consumeMinewardHomeAction",b"isMinewardHomeActive"]:
        assert hook+b"\x00" in native
    dex = b"".join(package.read(n) for n in package.namelist() if n.startswith("classes") and n.endswith(".dex"))
    assert b"StartupView" in dex and b"setStartupProgress" in dex
    assert b"MenuVideoView" in dex and b"consumeMinewardHomeAction" in dex
    assert b"MenuGeometry" in dex and b"ImmersiveMode" in dex
    resources = tool("aapt", "dump", "resources", apk)
    assert f"{pkg}:drawable/aegis_community_logo" in resources
    from PIL import Image
    source_logo=Path(__file__).resolve().parents[1] / "engine/android/app/src/main/res/drawable-nodpi/aegis_community_logo.png"
    original=Image.open(source_logo).convert("RGBA")
    found=False
    for name in package.namelist():
        if name.startswith("res/") and name.endswith(".png"):
            img=Image.open(io.BytesIO(package.read(name)))
            if img.size==original.size and img.convert("RGBA").tobytes()==original.tobytes():
                found=True
                break
    assert found, "Packaged logo pixels differ"
    with zipfile.ZipFile(io.BytesIO(package.read("assets/assets.zip"))) as content:
        assert content.testzip() is None
        game = content.read("games/unreal/game.conf").decode()
        assert "title = Mineward" in game and "Mineward 1.26.6" in game
        menu = content.read("builtin/mainmenu/unreal.lua")
        assert b"mw_wordmark" in menu and b"Save & Quit" in menu
        assert content.read("sounds/mineward_click.ogg").startswith(b"OggS")
        assert content.read("sounds/mineward_click.ogg") == (Path(__file__).resolve().parents[1]/"engine/sounds/mineward_click.ogg").read_bytes()
        assert b"mineward_click\x00" in native
        assert len([n for n in content.namelist() if n.startswith("games/unreal/")]) > 9000
        import hashlib
        for height in (480,720,1080):
            name=f"textures/base/pack/mineward_menu_{height}.mp4"
            raw=content.read(name)
            original=(Path(__file__).resolve().parents[1]/"engine"/name).read_bytes()
            assert hashlib.sha256(raw).digest()==hashlib.sha256(original).digest()
        assert "textures/base/pack/mw_wordmark.png" in content.namelist()
        assert "builtin/mainmenu/mw_bedrock.lua" in content.namelist()
        assert "fonts/MinewardUI-Regular.otf" in content.namelist()
        assert "fonts/MinewardUI-Bold.otf" in content.namelist()
        assert "fonts/MinewardUI-OFL.txt" in content.namelist()
        assert "textures/base/pack/mw_pause_logo.png" in content.namelist()
        assert "textures/base/pack/mw_gray.png" in content.namelist()
        for i in range(6):
            assert "textures/base/pack/unreal_%d.png"%i in content.namelist()
sig=tool("apksigner","verify","--verbose",apk)
assert "Verified using v2 scheme" in sig and "Verified using v3 scheme" in sig
assert "Verified using v2 scheme (APK Signature Scheme v2): true" in sig
assert "Verified using v3 scheme (APK Signature Scheme v3): true" in sig
print("PASS: 1.26.6 package, landscape, ARMv7 ELF, splash JNI and DEX, bundled worlds/assets, ZIP CRC, v2/v3 signature.")
