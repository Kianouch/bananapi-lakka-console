#!/usr/bin/env python3
"""Convert SDL_GameControllerDB (Linux entries) into RetroArch udev autoconfig profiles.

Usage: sdl2retroarch.py gamecontrollerdb.txt OUTDIR [EXISTING_DIR ...]
  - only "platform:Linux" entries whose GUID carries a USB/Bluetooth vendor:product are used;
  - a vendor:product that already has a profile in one of EXISTING_DIR (or appears twice in the DB) is skipped,
    so the official RetroArch profiles always win;
  - files are named sdl_VVVV_PPPP.cfg (hex ids).

Mapping (SDL names a positional "Xbox" layout, RetroArch a positional "SNES" layout):
  SDL a (bottom) -> RA b, SDL b (right) -> RA a, SDL x (left) -> RA y, SDL y (top) -> RA x,
  back -> select, start, guide -> menu toggle, shoulders -> l/r, triggers -> l2/r2, sticks -> l3/r3,
  d-pad from hat / buttons / axes; if the pad has no d-pad entry, the left stick axes drive the d-pad.
SDL and RetroArch's udev driver number buttons and axes the same way on Linux (evdev key order,
hats not counted as axes), so indexes are kept as is.
"""
import os
import re
import sys

FACE = {"a": "b", "b": "a", "x": "y", "y": "x", "back": "select", "start": "start",
        "leftshoulder": "l", "rightshoulder": "r", "lefttrigger": "l2", "righttrigger": "r2",
        "leftstick": "l3", "rightstick": "r3", "guide": "menu_toggle"}
DPAD = {"dpup": "up", "dpdown": "down", "dpleft": "left", "dpright": "right"}
HAT = {"1": "up", "2": "right", "4": "down", "8": "left"}
STICKS = {"leftx": ("l_x_minus", "l_x_plus"), "lefty": ("l_y_minus", "l_y_plus"),
          "rightx": ("r_x_minus", "r_x_plus"), "righty": ("r_y_minus", "r_y_plus")}
LABELS = {"b": "B", "a": "A", "y": "Y", "x": "X", "l": "L", "r": "R", "l2": "L2", "r2": "R2",
          "select": "Select", "start": "Start"}


def guid_ids(guid):
    if len(guid) != 32:
        return None
    bus = int(guid[2:4] + guid[0:2], 16)
    vid = int(guid[10:12] + guid[8:10], 16)
    pid = int(guid[18:20] + guid[16:18], 16)
    if bus not in (0x03, 0x05) or vid == 0 or pid == 0:
        return None
    return vid, pid


def bind(name, src):
    """One SDL element -> list of (retroarch key, value)."""
    m = re.fullmatch(r"([+-]?)a(\d+)(~?)", src)
    if m:
        sign, axis, inv = m.groups()
        if name in STICKS:
            lo, hi = STICKS[name]
            if inv:
                lo, hi = hi, lo
            return [(lo + "_axis", "-" + axis), (hi + "_axis", "+" + axis)]
        if not sign:
            sign = "+"
        if inv:
            sign = "-" if sign == "+" else "+"
        target = DPAD.get(name) or FACE.get(name)
        return [(target + "_axis", sign + axis)] if target else []
    m = re.fullmatch(r"b(\d+)", src)
    if m:
        target = DPAD.get(name) or FACE.get(name)
        return [(target + "_btn", m.group(1))] if target else []
    m = re.fullmatch(r"h(\d+)\.(\d+)", src)
    if m and name in DPAD and m.group(2) in HAT:
        return [(DPAD[name] + "_btn", "h%s%s" % (m.group(1), HAT[m.group(2)]))]
    return []


def convert(name, fields):
    binds = {}
    for f in fields:
        if ":" not in f:
            continue
        k, v = f.split(":", 1)
        for rk, rv in bind(k, v):
            binds.setdefault(rk, rv)
    if not any(k.startswith(("up_", "down_", "left_", "right_")) for k in binds):
        for d, k in (("left", "l_x_minus_axis"), ("right", "l_x_plus_axis"),
                     ("up", "l_y_minus_axis"), ("down", "l_y_plus_axis")):
            if k in binds:
                binds[d + "_axis"] = binds[k]
    if "a_btn" not in binds or "b_btn" not in binds:
        return None
    return binds


def existing_ids(dirs):
    ids = set()
    for d in dirs:
        for root, _, files in os.walk(d):
            for fn in files:
                if not fn.endswith(".cfg"):
                    continue
                txt = open(os.path.join(root, fn), errors="replace").read()
                v = re.search(r'^input_vendor_id\s*=\s*"?(\d+)', txt, re.M)
                p = re.search(r'^input_product_id\s*=\s*"?(\d+)', txt, re.M)
                if v and p:
                    ids.add((int(v.group(1)), int(p.group(1))))
    return ids


def main():
    db, out, exist = sys.argv[1], sys.argv[2], sys.argv[3:]
    have = existing_ids(exist)
    seen, dup, entries = {}, set(), []
    for line in open(db, errors="replace"):
        line = line.strip()
        if not line or line.startswith("#") or "platform:Linux" not in line:
            continue
        parts = line.rstrip(",").split(",")
        ids = guid_ids(parts[0])
        if not ids:
            continue
        if ids in seen:
            dup.add(ids)
        seen[ids] = (parts[1], parts[2:])
    os.makedirs(out, exist_ok=True)
    written = skipped_have = skipped_dup = bad = 0
    for ids, (name, fields) in sorted(seen.items()):
        if ids in have:
            skipped_have += 1
            continue
        if ids in dup:   # same ids, different pads in the DB: ambiguous, leave it to the fallback
            skipped_dup += 1
            continue
        binds = convert(name, fields)
        if not binds:
            bad += 1
            continue
        vid, pid = ids
        lines = ["# Generated from SDL_GameControllerDB (zlib licence) by sdl2retroarch.py",
                 "# %s (%04x:%04x)" % (name, vid, pid), "",
                 'input_driver = "udev"',
                 'input_device_display_name = "%s"' % name.replace('"', "'"),
                 'input_vendor_id = "%d"' % vid, 'input_product_id = "%d"' % pid, ""]
        for k in sorted(binds):
            lines.append('input_%s = "%s"' % (k, binds[k]))
        lines.append("")
        for k in ("b", "a", "y", "x", "l", "r", "l2", "r2", "select", "start"):
            if k + "_btn" in binds or k + "_axis" in binds:
                lines.append('input_%s_btn_label = "%s"' % (k, LABELS[k]))
        with open(os.path.join(out, "sdl_%04x_%04x.cfg" % (vid, pid)), "w") as f:
            f.write("\n".join(lines) + "\n")
        written += 1
    print("written %d, already covered %d, ambiguous %d, unusable %d" %
          (written, skipped_have, skipped_dup, bad))


if __name__ == "__main__":
    main()
