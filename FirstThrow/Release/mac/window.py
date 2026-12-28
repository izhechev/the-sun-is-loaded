"""Makes the two files that give the Mac file its window: background.tiff, a photo of window.html, and DS_Store, which tells
Finder how big the window is and where the icons go. build.sh puts both into the .dmg. You only need this to change the window.

  pip install playwright pillow ds_store mac_alias && playwright install chromium
  python3 window.py [/path/to/chrome]
"""
import datetime, io, os, sys
from ds_store import DSStore
from mac_alias import ALIAS_EJECTABLE_DISK, ALIAS_KIND_FILE, ALIAS_NO_CNID, Alias, TargetInfo, VolumeInfo
from PIL import Image
from playwright.sync_api import sync_playwright

here = os.path.dirname(os.path.abspath(__file__))
DISK = "The Sun Is Loaded"      # the name of the disk, by which Finder finds the picture
SIZE = (660, 440)
WINDOW = ((240, 160), (640, 440))      # with the bar at the top, which takes about 30
ICON = 128
PLACES = {DISK+".app": (124, 166), "Applications": (516, 166)}      # the middle of each icon

# One picture for ordinary screens and one with twice the pixels.
shots = []
with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=sys.argv[1] if len(sys.argv) > 1 else None, args=["--allow-file-access-from-files"]+(["--no-sandbox"] if os.geteuid() == 0 else []))
    for sharp in (1, 2):
        page = browser.new_page(viewport={"width": SIZE[0], "height": SIZE[1]}, device_scale_factor=sharp)
        page.goto("file://"+os.path.join(here, "window.html"))
        page.evaluate("document.fonts.ready")
        shots.append(Image.open(io.BytesIO(page.screenshot())).convert("RGB"))
    browser.close()
for shot, dots in zip(shots, (72, 144)):
    shot.encoderinfo = {"dpi": (dots, dots), "compression": "tiff_adobe_deflate"}
shots[0].save(os.path.join(here, "background.tiff"), save_all=True, append_images=shots[1:], dpi=(72, 72), compression="tiff_adobe_deflate")

day = datetime.datetime(2026, 12, 28, tzinfo=datetime.timezone.utc)
picture = Alias(
    volume=VolumeInfo(DISK, day, b"H+", ALIAS_EJECTABLE_DISK, 0, b"\0\0", posix_path="/Volumes/"+DISK),
    target=TargetInfo(ALIAS_KIND_FILE, "background.tiff", ALIAS_NO_CNID, ALIAS_NO_CNID, day, b"\0\0\0\0", b"\0\0\0\0", folder_name=".background",
        carbon_path=DISK+":.background:\0background.tiff", posix_path="/.background/background.tiff"))
with DSStore.open(os.path.join(here, "DS_Store"), "w+") as store:
    store["."]["vSrn"] = ("long", 1)
    store["."]["icvl"] = ("type", b"icnv")
    store["."]["bwsp"] = {
        "WindowBounds": "{{%d, %d}, {%d, %d}}" % (WINDOW[0]+WINDOW[1]),
        "ContainerShowSidebar": False, "ShowSidebar": False, "SidebarWidth": 0, "PreviewPaneVisibility": False,
        "ShowStatusBar": False, "ShowTabView": False, "ShowToolbar": False, "ShowPathbar": False,
    }
    # Finder leaves all of this out if one of the three colors is missing, even though the picture covers them.
    store["."]["icvp"] = {
        "viewOptionsVersion": 1, "backgroundType": 2, "backgroundImageAlias": picture.to_bytes(),
        "backgroundColorRed": 1., "backgroundColorGreen": .98, "backgroundColorBlue": .94,
        "arrangeBy": "none", "gridOffsetX": 0., "gridOffsetY": 0., "gridSpacing": 100., "iconSize": float(ICON), "textSize": 13.,
        "labelOnBottom": True, "showIconPreview": False, "showItemInfo": False, "scrollPositionX": 0., "scrollPositionY": 0.,
    }
    for name, middle in PLACES.items():
        store[name]["Iloc"] = middle
for name in ("background.tiff", "DS_Store"):
    print(name, os.path.getsize(os.path.join(here, name)), "bytes")
