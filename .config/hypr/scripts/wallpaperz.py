#!/usr/bin/env python3

import os
import subprocess

WALLPAPER_DIR = "/home/gabriel/media/pictures/wallpapers"
STATE_FILE = "/tmp/wallpaper_index"

EXTENSIONS = (".jpg", ".jpeg", ".png", ".webp")

def get_wallpapers():
    files = [
        f for f in os.listdir(WALLPAPER_DIR)
        if f.lower().endswith(EXTENSIONS)
    ]
    return sorted(files)

def read_index():
    if not os.path.exists(STATE_FILE):
        return 0
    try:
        return int(open(STATE_FILE).read())
    except:
        return 0

def write_index(index):
    with open(STATE_FILE, "w") as f:
        f.write(str(index))

def set_wallpaper(path):
    subprocess.run([
        "swww", "img", path,
        "--transition-type", "any",
        "--transition-fps", "60",
        "--transition-duration", "1"
    ])

def main(direction):
    wallpapers = get_wallpapers()
    if not wallpapers:
        return

    index = read_index()

    if direction == "next":
        index += 1
    elif direction == "prev":
        index -= 1

    index %= len(wallpapers)

    write_index(index)
    set_wallpaper(os.path.join(WALLPAPER_DIR, wallpapers[index]))

if __name__ == "__main__":
    import sys
    main(sys.argv[1] if len(sys.argv) > 1 else "next")

