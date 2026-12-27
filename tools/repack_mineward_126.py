"""Package Mineward 1.26.6 with a freshly compiled native engine and existing Java shell.

Only the owner's 1.26.5 APK is accepted. No Gradle network access is needed
for unchanged Java/resources. New package ID isolates the independently signed
build from existing worlds. This script produces an unsigned APK.
"""
import argparse
import hashlib
import io
import struct
import zipfile
import zlib
from pathlib import Path

BASE_SHA = "bd3db494eddd569fb47f044e85f5b70d9273f4e04be78a997b29627392c38134"
OLD_PACKAGE = "org.mineward.game.v25"
NEW_PACKAGE = "org.mineward.game.v26"
OLD_VERSION, NEW_VERSION = "1.26.5", "1.26.6"
OLD_CODE, NEW_CODE = 1260500, 1260600
ROOT = Path(__file__).resolve().parents[1] / "engine"

def exact_replace(data, old, new, expected):
    assert len(old) == len(new), "Fixed-width substitutions only"
    assert data.count(old) == expected, f"Unexpected base structure {old!r}"
    return data.replace(old, new)

def manifest(data):
    data = exact_replace(data, OLD_PACKAGE.encode("utf-16le"), NEW_PACKAGE.encode("utf-16le"), 4)
    data = exact_replace(data, OLD_VERSION.encode("utf-16le"), NEW_VERSION.encode("utf-16le"), 1)
    return exact_replace(data, struct.pack("<I", OLD_CODE), struct.pack("<I", NEW_CODE), 1)

def resources(data):
    return exact_replace(data, OLD_PACKAGE.encode("utf-16le"), NEW_PACKAGE.encode("utf-16le"), 1)

def dex(data):
    data = exact_replace(data, OLD_PACKAGE.encode(), NEW_PACKAGE.encode(), 1)
    data = exact_replace(data, OLD_VERSION.encode(), NEW_VERSION.encode(), 1)
    # Base disassembly: exactly two const instructions in MainActivity and two
    # VALUE_INT static fields (MainActivity and BuildConfig).
    old, new = struct.pack("<I", OLD_CODE), struct.pack("<I", NEW_CODE)
    for prefix in (b"\x14\x02", b"\x14\x03"):
        data = exact_replace(data, prefix+old, prefix+new, 1)
    data = exact_replace(data, b"\x44"+old[:3], b"\x44"+new[:3], 2)
    data = bytearray(data)
    data[12:32] = hashlib.sha1(data[32:]).digest()
    data[8:12] = struct.pack("<I", zlib.adler32(data[12:]) & 0xffffffff)
    return bytes(data)

def asset_update(raw):
    payload = io.BytesIO()
    prefixes = ("builtin/", "games/unreal/", "fonts/", "sounds/", "textures/base/pack/")
    additions = []
    changed = []
    with zipfile.ZipFile(io.BytesIO(raw)) as archive, zipfile.ZipFile(payload, "w", zipfile.ZIP_DEFLATED, compresslevel=6) as out:
        names = set(archive.namelist())
        for item in archive.infolist():
            name = item.filename
            original = archive.read(name)
            path = ROOT / name
            data = path.read_bytes() if not item.is_dir() and name.startswith(prefixes) and path.is_file() else original
            if data != original:
                changed.append(name)
            out.writestr(item, data)
        for prefix in prefixes:
            for p in sorted((ROOT / prefix).rglob("*")):
                if not p.is_file():
                    continue
                name = p.relative_to(ROOT).as_posix()
                if name not in names:
                    # Match Gradle's original font inclusion rules.
                    if prefix == "fonts/" and p.suffix not in (".ttf",".otf") and not p.name.endswith("-OFL.txt"):
                        continue
                    out.writestr(name, p.read_bytes())
                    additions.append(name)
    with zipfile.ZipFile(payload) as archive:
        assert archive.testzip() is None
        assert len(archive.namelist()) == len(set(archive.namelist()))
    print("Changed/new asset entries:", len(changed), len(additions))
    for name in changed+additions:
        print(" ", name)
    return payload.getvalue()

def elf32_arm(data):
    assert data[:6] == b"\x7fELF\x01\x01" and struct.unpack_from("<H", data, 18)[0] == 40

def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("base", type=Path)
    ap.add_argument("native", type=Path)
    ap.add_argument("libcxx", type=Path)
    ap.add_argument("output", type=Path)
    args = ap.parse_args()
    assert hashlib.sha256(args.base.read_bytes()).hexdigest() == BASE_SHA
    lib = args.native.read_bytes(); cxx = args.libcxx.read_bytes()
    elf32_arm(lib);elf32_arm(cxx)
    assert b"mineward_touch_scheme\x00" in lib and b"MinewardUI-Regular.otf\x00" in lib and b"mw_pause_logo.png\x00" in lib, "New engine UI code not present"
    with zipfile.ZipFile(args.base) as apk, zipfile.ZipFile(args.output,"w") as out:
        for item in apk.infolist():
            name = item.filename
            if name.startswith("META-INF/") and (name.upper().endswith((".RSA",".SF",".DSA",".EC")) or name.upper()=="META-INF/MANIFEST.MF"):
                continue
            data = apk.read(item)
            if name == "AndroidManifest.xml":
                data = manifest(data)
            elif name == "resources.arsc":
                data = resources(data)
            elif name == "classes.dex":
                data = dex(data)
            elif name == "assets/assets.zip":
                data = asset_update(data)
            elif name == "lib/armeabi-v7a/libluanti.so":
                data = lib
            elif name == "lib/armeabi-v7a/libc++_shared.so":
                data = cxx
            out.writestr(item,data)
    with zipfile.ZipFile(args.output) as apk:
        assert apk.testzip() is None
    print(args.output)
if __name__=="__main__":
    main()
