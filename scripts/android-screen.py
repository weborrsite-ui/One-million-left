"""Check rendered game UI on a disposable, freshly installed emulator."""
import io
import subprocess
import sys
import time
from pathlib import Path

from PIL import Image


def adb(*args):
    return subprocess.check_output(["adb", *args], timeout=30)


def capture(name):
    data = adb("exec-out", "screencap", "-p")
    Path(name + ".png").write_bytes(data)
    image = Image.open(io.BytesIO(data)).convert("RGB")
    if image.width < image.height:
        return None
    return image.resize((1280, 720))


def orange(image, rect):
    if image is None:
        return False
    pixels = list(image.crop(rect).getdata())
    return sum(r > 185 and 45 < g < 150 and b < 117 for r, g, b in pixels) > len(pixels) * 0.39


def wait_for(name, ready):
    deadline = time.monotonic() + 220
    while time.monotonic() < deadline:
        frame = capture(name)
        if ready(frame):
            print(name, "rendered")
            return
        windows = adb("shell", "dumpsys", "window", "windows").decode(errors="replace")
        focus = next((line for line in windows.splitlines() if "mCurrentFocus" in line), "")
        print(name, focus, flush=True)
        if "Application Not Responding" in focus or "Not Responding:" in windows:
            adb("shell", "input", "keyevent", "BACK")
        if "ImmersiveModeConfirmation" in windows and frame is not None and frame.getpixel((640, 210))[0] > 200:
            adb("shell", "input", "tap", "1160", "521")
        time.sleep(4)
    sys.exit("Expected game UI missing: " + name)


wait_for("launch", lambda img: orange(img, (100, 362, 390, 387)))
adb("shell", "input", "tap", "219", "376")
# The orange jacket and the key button must both be in the first preview.
wait_for("creation", lambda img: orange(img, (100, 634, 417, 670)) and orange(img, (729, 223, 853, 319)))
adb("shell", "input", "tap", "291", "543")


def new_jacket(frame):
    if frame is None:
        return False
    pixels = frame.crop((688, 217, 887, 370)).getdata()
    return sum(b > 66 and b > r + 16 and b > g + 6 for r, g, b in pixels) > 4000


wait_for("outfit", new_jacket)
adb("shell", "input", "tap", "362", "183")
time.sleep(2)
adb("shell", "input", "tap", "235", "423")
time.sleep(2)
adb("shell", "input", "tap", "1196", "77")


def pet_view(frame):
    if frame is None:
        return False
    # In dog close-up the former jacket area is replaced by the dog's face.
    pixels = frame.crop((723, 165, 1024, 463)).getdata()
    return (not new_jacket(frame) and
            sum(r > 86 and r > g + 24 and g > b + 8 for r, g, b in pixels) > 17500)


wait_for("companion", pet_view)


def trail_visible(frame):
    if frame is None:
        return False
    # Check the gameplay HUD too, since the golden retriever can fill this region in the intro.
    hearts = frame.crop((205, 28, 318, 80))
    if sum(r > 180 and g < 70 and b < 100 for r, g, b in hearts.getdata()) < 350:
        return False
    # Look for several separate gold floor markers in the aisle below the crosshair.
    rows = 0
    active = False
    for y in range(365, 595):
        gold = 0
        for x in range(540, 740):
            r, g, b = frame.getpixel((x, y))
            gold += int(r > 160 and g > 120 and r > b + 62 and g > b + 29)
        if gold > 8 and not active:
            rows += 1
        active = gold > 8
    return rows >= 3


# Take the keys. The intro also finishes on its own if the skip tap is too early.
adb("shell", "input", "tap", "236", "651")
time.sleep(7)
adb("shell", "input", "tap", "1120", "633")
wait_for("tutorial", trail_visible)


def pistol_visible(frame):
    if frame is None:
        return False
    # The orange sights appear to the right of the gold trail after drawing.
    sights = frame.crop((724, 414, 1002, 660))
    return sum(r > 165 and 32 < g < 155 and b < 89 and r > g + 65
               for r, g, b in sights.getdata()) > 440


adb("shell", "input", "tap", "484", "651")
time.sleep(3)
wait_for("equipped", pistol_visible)
