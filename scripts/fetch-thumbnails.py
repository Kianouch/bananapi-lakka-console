#!/usr/bin/env python3
"""Download box art, title screens and snapshots for every game of storage/playlists/*.lpl from
libretro-thumbnails (GitHub), resized to 512 px wide max, into storage/thumbnails/<playlist>/Named_*/<label>.png.

Usage: python3 scripts/fetch-thumbnails.py [overrides.json]
  - one GitHub API listing per folder (≈ 4 calls per system, fine for the 60/h anonymous limit), then raw files;
  - tolerant matching on the playlist label (region tags, "The", punctuation ignored; then a close match ≥ 0.88);
    the best region is preferred (USA > World > Europe > Japan), hacks/protos/bootlegs avoided;
  - existing files are never replaced; what is not found is listed, never guessed;
  - overrides.json (optional): {"<playlist>|<label>": "<regex on the libretro file name>"} for hand fixes.
Then set menu_thumbnails = "3" (box art) and menu_left_thumbnails = "1" (snapshots) in retroarch.cfg."""
import concurrent.futures as cf
import difflib
import glob
import io
import json
import os
import re
import sys
import urllib.parse
import urllib.request
from PIL import Image

BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
KINDS = ("Named_Boxarts", "Named_Snaps", "Named_Titles")
OVR = json.load(open(sys.argv[1])) if len(sys.argv) > 1 else {}
UA = {"User-Agent": "fetch-thumbnails"}


def get(url, js=False):
    data = urllib.request.urlopen(urllib.request.Request(url, headers=UA), timeout=60).read()
    return json.loads(data) if js else data


def norm(s):
    s = re.sub(r"\.png$", "", s.lower())
    s = re.sub(r"\([^)]*\)|\[[^\]]*\]", "", s).replace("&", "and")
    s = re.sub(r",\s*the\b", "", s)
    s = re.sub(r"^the\s+", "", s)
    return re.sub(r"[^a-z0-9]", "", s)


def score(fn):
    f, sc = fn.lower(), 0
    for i, r in enumerate(["(usa", "(world", "(europe", "(japan"]):
        if r in f:
            sc += 10 - i
    for bad in ["beta", "proto", "demo", "hack", "bootleg", "pirate", "virtual console", "collector", "(unl"]:
        if bad in f:
            sc -= 20
    return sc


def listing(repo):
    info = get(f"https://api.github.com/repos/libretro-thumbnails/{repo}", True)
    root = get(f"https://api.github.com/repos/libretro-thumbnails/{repo}/git/trees/{info['default_branch']}", True)
    out = {"branch": info["default_branch"]}
    for e in root["tree"]:
        if e["path"] in KINDS:
            out[e["path"]] = [x["path"] for x in get(e["url"], True)["tree"]]
    return out


def fetch(job):
    repo, branch, kind, src, dst = job
    url = f"https://raw.githubusercontent.com/libretro-thumbnails/{repo}/{branch}/{kind}/" + urllib.parse.quote(src)
    data = get(url)
    for _ in range(3):  # git symlinks come back as the target path
        if data[:4] == b"\x89PNG" or len(data) > 400:
            break
        url = urllib.parse.urljoin(url, urllib.parse.quote(data.decode().strip()))
        data = get(url)
    im = Image.open(io.BytesIO(data))
    im.load()
    im = im.convert("RGBA") if im.mode in ("P", "LA", "RGBA") else im.convert("RGB")
    if im.width > 512:
        im = im.resize((512, round(im.height * 512 / im.width)), Image.LANCZOS)
    os.makedirs(os.path.dirname(dst), exist_ok=True)
    im.save(dst, optimize=True)


jobs, missing = [], []
for lpl in sorted(glob.glob(os.path.join(BASE, "storage/playlists/*.lpl"))):
    pl = os.path.basename(lpl)[:-4]
    repo = pl.replace(" ", "_")
    try:
        tree = listing(repo)
    except Exception as e:
        print(f"{pl}: no libretro-thumbnails repo ({e})")
        continue
    for it in json.load(open(lpl))["items"]:
        label = it["label"]
        for kind in KINDS:
            dst = os.path.join(BASE, "storage/thumbnails", pl, kind, re.sub(r'[&*/:`<>?\\|"]', "_", label) + ".png")
            if os.path.exists(dst):
                continue
            files = tree.get(kind, [])
            key = f"{pl}|{label}"
            if key in OVR:
                cands = [f for f in files if re.search(OVR[key], f)]
            else:
                idx = {}
                for f in files:
                    idx.setdefault(norm(f), []).append(f)
                cands = idx.get(norm(label))
                if not cands:
                    close = difflib.get_close_matches(norm(label), idx.keys(), n=1, cutoff=0.88)
                    cands = idx[close[0]] if close else []
            if cands:
                jobs.append((repo, tree["branch"], kind, max(cands, key=score), dst))
            else:
                missing.append(f"{pl} / {kind} / {label}")


def safe(job):
    try:
        fetch(job)
    except Exception as e:
        return f"{job[3]}: {e}"


with cf.ThreadPoolExecutor(8) as ex:
    errors = [r for r in ex.map(safe, jobs) if r]
print(f"downloaded {len(jobs) - len(errors)}, errors {len(errors)}, not found {len(missing)}")
for line in errors + missing:
    print("  " + line)
print("Check the 'close' matches by eye: a near name can be another game (e.g. a sequel).")
