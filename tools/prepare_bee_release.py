"""Reuse the verified previous engine and package the icon-only assets."""
from pathlib import Path
import hashlib
import io
import sys
import zipfile

root = Path(__file__).resolve().parents[1] / "engine"
old = Path(sys.argv[1]).resolve()
expected = "334bb4e670e80339bfe21eec7a5531e795d9b74482e8dec6fb8e4e9d27d3abcd"
if hashlib.sha256(old.read_bytes()).hexdigest() != expected:
    raise SystemExit("Incorrect previous APK SHA-256")
target = root / "android/native/src/main/jniLibs/armeabi-v7a"
target.mkdir(parents=True, exist_ok=True)
assets = root / "android/app/src/main/assets"
assets.mkdir(parents=True, exist_ok=True)
updates = {
    "games/unreal/game.conf",
    "games/unreal/mods/MISC/mcl_commands/version.lua",
    "builtin/mainmenu/tab_about.lua",
    "textures/base/pack/mw_version.png",
    "textures/base/pack/mw_version_active.png",
}
with zipfile.ZipFile(old) as apk:
    for name in ("libluanti.so", "libc++_shared.so"):
        data = apk.read("lib/armeabi-v7a/" + name)
        (target / name).write_bytes(data)
    with zipfile.ZipFile(io.BytesIO(apk.read("assets/assets.zip"))) as source, zipfile.ZipFile(
        assets / "assets.zip", "w", zipfile.ZIP_DEFLATED, compresslevel=6
    ) as dest:
        assert updates <= set(source.namelist())
        for name in source.namelist():
            dest.writestr(name, (root / name).read_bytes() if name in updates else source.read(name))
with zipfile.ZipFile(assets / "assets.zip") as built:
    assert built.testzip() is None
print("Prepared verified ARMv7 native libraries and versioned assets.")
