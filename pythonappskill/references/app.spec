# -*- mode: python ; coding: utf-8 -*-

import sys
from pathlib import Path

APP_NAME = "YourApp"
PACKAGE_DIR = "yourapp"  # top-level package folder, not src/app
ENTRYPOINT = "main.py"
VERSION = Path("VERSION").read_text(encoding="utf-8").strip()

IS_MACOS = sys.platform == "darwin"
IS_WINDOWS = sys.platform.startswith("win")

# Update datas to include any bundled assets or native helpers.
a = Analysis(
    [ENTRYPOINT],
    pathex=[],
    binaries=[],
    datas=[
        (f"{PACKAGE_DIR}/icon.png", "."),
        ("CHANGELOG.md", "."),
        # ("native/bin/helper", "native"),
    ],
    hiddenimports=[],
    hookspath=[],
    hooksconfig={},
    runtime_hooks=[],
    excludes=[],
    noarchive=False,
    optimize=0,
)
pyz = PYZ(a.pure)

exe_options = dict(
    exclude_binaries=True,
    name=APP_NAME,
    debug=False,
    bootloader_ignore_signals=False,
    strip=False,
    upx=True,
    console=False,
    disable_windowed_traceback=False,
    argv_emulation=False,
    target_arch=None,
    codesign_identity=None,
)

if IS_MACOS:
    exe_options["entitlements_file"] = "entitlements.plist"
    exe_options["icon"] = "icon.icns"
elif IS_WINDOWS:
    exe_options["icon"] = "icon.ico"

exe = EXE(
    pyz,
    a.scripts,
    [],
    **exe_options,
)
coll = COLLECT(
    exe,
    a.binaries,
    a.datas,
    strip=False,
    upx=True,
    upx_exclude=[],
    name=APP_NAME,
)

if IS_MACOS:
    app = BUNDLE(
        coll,
        name=f"{APP_NAME}.app",
        icon="icon.icns",
        bundle_identifier="com.yourorg.yourapp",
        info_plist={
            "CFBundleName": APP_NAME,
            "CFBundleDisplayName": APP_NAME,
            "CFBundleShortVersionString": VERSION,
            "CFBundleVersion": VERSION,
            "NSHighResolutionCapable": True,
        },
    )
else:
    app = coll
