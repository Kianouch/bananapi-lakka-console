#!/bin/sh
# joyauto.sh — plug and play for gamepads RetroArch has no profile for (busybox sh). Started by autostart.sh.
#
# Every 3 s, for each joystick (/dev/input/eventN with a jsM sibling): if no autoconfig profile in
# /tmp/joypads/udev knows its name, or its vendor:product with buttons/hat the pad really has, writes a generic one,
# /tmp/joypads/udev/auto_VVVV_PPPP.cfg (kept in /storage/joypads/udev), then makes RetroArch see the pad again
# (udev "remove" + "add" for that device) so it picks the new profile up. Logged in /storage/logs/joyauto.log.
# Generic layout = the most common SNES-style USB layout (DragonRise / generic HID):
#   >= 10 buttons: X=0 A=1 B=2 Y=3 L=4 R=5 L2=6 R2=7 Select=8 Start=9 ; fewer: A=0 B=1 X=2 Y=3 L=4 R=5 Select=6 Start=7
#   D-pad on every source the pad has: hat, D-pad buttons, and the first two axes.
# The layout can be wrong for an exotic pad (A/B swapped...): the D-pad, Start and the menu still work, and the
# file can be fixed or deleted by hand. Delete /storage/.config/joyauto.sh to turn this off.
# Also, once ~20 s after RetroArch has started, re-announces every joystick to RetroArch (pads whose dongle was
# plugged in at boot are not always seen).

DIR=/tmp/joypads/udev
LOG=/storage/logs/joyauto.log
mkdir -p /storage/logs

up() { read -r u _ < /proc/uptime; echo "${u%%.*}"; }
log() {
  if [ -f "$LOG" ] && [ "$(wc -c < "$LOG")" -gt 102400 ]; then mv -f "$LOG" "$LOG.1"; fi
  echo "$(date '+%Y-%m-%d %H:%M:%S') [up $(up)s] $*" >> "$LOG"
}

reannounce() {  # $1 = eventN
  udevadm trigger --action=remove --sysname-match="$1" 2>/dev/null
  sleep 1
  udevadm trigger --action=add --sysname-match="$1" 2>/dev/null
}

has_profile() {  # $1 = vendor (decimal), $2 = product (decimal), $3 = name, $4 = buttons, $5 = hat (0/1)
  # A profile with this exact name wins in RetroArch (vid/pid +3, name +2): trust it.
  [ -n "$3" ] && grep -q -F -x "input_device = \"$3\"" "$DIR"/*.cfg 2>/dev/null && return 0
  # Profiles matching only vendor:product: trust one only if it fits the real pad (another pad can share the ids,
  # e.g. 0925:8866 = a PlayStation-style box with a hat and 12 buttons, and an SNES adapter with 8 buttons and no hat).
  MISFIT=""
  while IFS= read -r f; do   # (a here-document, not a pipe: no subshell, MISFIT survives; names have spaces)
    [ -n "$f" ] || continue
    grep -q -E "^input_product_id *= *\"?$2\"? *\$" "$f" || continue
    why=$(awk -v nb="$4" -v hat="$5" -F'"' '
      /^input_(up|down|left|right|a|b|x|y|start|select|l|r)_btn *=/ {
        v = $2
        if (v ~ /^h/) { if (hat != 1) bad = bad " " v }
        else if (v ~ /^[0-9]+$/ && v + 0 >= nb + 0) bad = bad " btn" v }
      END { print bad }' "$f")
    [ -z "$why" ] && return 0
    MISFIT="$MISFIT ${f##*/}(needs$why)"
  done <<EOF
$(grep -l -E "^input_vendor_id *= *\"?$1\"? *\$" "$DIR"/*.cfg 2>/dev/null)
EOF
  return 1
}

bits() {  # $1 = sysfs capability bitmap (hex words, most significant first), $2 = first bit, $3 = last bit
         # -> prints how many of these bits are set (one awk, words are 32 or 64 bits wide)
  w=32; case "$(uname -m)" in *64*) w=64 ;; esac
  echo "$1" | awk -v lo="$2" -v hi="$3" -v w="$w" '{
    n = 0
    for (b = lo; b <= hi; b++) {
      i = NF - int(b / w); if (i < 1) continue
      h = tolower($i); while (length(h) < w / 4) h = "0" h
      r = b % w
      if (r >= 32) { h = substr(h, 1, length(h) - 8); r -= 32 } else h = substr(h, length(h) - 7)
      v = 0; for (k = 1; k <= length(h); k++) v = v * 16 + index("0123456789abcdef", substr(h, k, 1)) - 1
      n += int(v / 2 ^ r) % 2
    }
    print n }'
}

make_profile() {  # $1 = eventN
  d=/sys/class/input/$1/device
  vid=$(cat "$d/id/vendor" 2>/dev/null); pid=$(cat "$d/id/product" 2>/dev/null)
  name=$(cat "$d/name" 2>/dev/null)
  [ -n "$vid" ] && [ -n "$pid" ] || return 1
  v=$(printf '%d' "0x$vid"); p=$(printf '%d' "0x$pid")
  abs=$(cat "$d/capabilities/abs" 2>/dev/null); key=$(cat "$d/capabilities/key" 2>/dev/null)
  nb=$(bits "$key" 288 319)                                         # BTN_JOYSTICK..BTN_THUMBR (0x120-0x13f)
  hat=$(bits "$abs" 16 16)                                          # ABS_HAT0X
  ntot=$(bits "$key" 256 767)                                       # every button index RetroArch can see
  has_profile "$v" "$p" "$name" "$ntot" "$hat" && return 1
  xy=$(bits "$abs" 0 1)                                             # ABS_X, ABS_Y
  nlow=$(bits "$key" 288 543)                                       # buttons 0x120-0x21f (indexes before the D-pad)
  ndp=$(bits "$key" 544 547)                                        # BTN_DPAD_UP..RIGHT (0x220-0x223)
  f=$DIR/auto_${vid}_${pid}.cfg
  {
    echo "# Written by joyauto.sh on $(date '+%F %T'): generic layout, $nb buttons, hat=$hat, axes=$xy, dpad=$ndp. Fix or delete freely."
    echo 'input_driver = "udev"'
    echo "input_device = \"$name\""
    echo "input_device_display_name = \"$name (auto)\""
    echo "input_vendor_id = \"$v\""
    echo "input_product_id = \"$p\""
    if [ "$nb" -ge 10 ]; then
      echo 'input_x_btn = "0"'; echo 'input_a_btn = "1"'; echo 'input_b_btn = "2"'; echo 'input_y_btn = "3"'
      echo 'input_l_btn = "4"'; echo 'input_r_btn = "5"'; echo 'input_l2_btn = "6"'; echo 'input_r2_btn = "7"'
      echo 'input_select_btn = "8"'; echo 'input_start_btn = "9"'
    else
      echo 'input_a_btn = "0"'; echo 'input_b_btn = "1"'; echo 'input_x_btn = "2"'; echo 'input_y_btn = "3"'
      echo 'input_l_btn = "4"'; echo 'input_r_btn = "5"'; echo 'input_select_btn = "6"'; echo 'input_start_btn = "7"'
    fi
    # D-pad: on every source the pad really has (hat, first two axes, D-pad buttons), so it works whichever it uses
    if [ "$hat" = 1 ]; then
      echo 'input_up_btn = "h0up"'; echo 'input_down_btn = "h0down"'
      echo 'input_left_btn = "h0left"'; echo 'input_right_btn = "h0right"'
    elif [ "$ndp" = 4 ]; then   # BTN_DPAD_UP/DOWN/LEFT/RIGHT come after the 0x120-0x21f buttons in RetroArch's order
      echo "input_up_btn = \"$nlow\""; echo "input_down_btn = \"$((nlow + 1))\""
      echo "input_left_btn = \"$((nlow + 2))\""; echo "input_right_btn = \"$((nlow + 3))\""
    fi
    if [ "$xy" = 2 ]; then
      echo 'input_up_axis = "-1"'; echo 'input_down_axis = "+1"'; echo 'input_left_axis = "-0"'; echo 'input_right_axis = "+0"'
    fi
  } > "$f.tmp" && mv -f "$f.tmp" "$f" && sync
  [ -n "$MISFIT" ] && log "profile(s) for $vid:$pid do not fit \"$name\" ($ntot buttons, hat=$hat):$MISFIT"
  log "no profile for $vid:$pid \"$name\": wrote ${f##*/} ($nb buttons, hat=$hat, x/y axes=$xy, dpad buttons=$ndp)"
  return 0
}

JOYS=""
joysticks() {  # sets JOYS = eventN of every joystick (an input device with a jsM sibling); builtins only
  JOYS=""
  for e in /sys/class/input/event*; do
    set -- "$e"/device/js*
    [ -e "$1" ] && JOYS="$JOYS ${e##*/}"
  done
}

log "start"
boot_done=0; ra_since=-1
while :; do
  if [ "$boot_done" = 0 ]; then   # RetroArch's start is only watched until the boot re-announce is done
    if pidof retroarch > /dev/null; then
      read -r u _ < /proc/uptime; u=${u%%.*}
      [ "$ra_since" -lt 0 ] && ra_since=$u
      if [ $((u - ra_since)) -ge 20 ]; then
        boot_done=1; joysticks
        for j in $JOYS; do
          log "boot: re-announcing $j ($(cat "/sys/class/input/$j/device/name" 2>/dev/null))"; reannounce "$j"
        done
      fi
    else
      ra_since=-1
    fi
  fi
  joysticks
  for j in $JOYS; do
    [ -f "/tmp/joyauto.done.$j" ] && continue
    : > "/tmp/joyauto.done.$j"
    if [ -d "$DIR" ] && make_profile "$j"; then reannounce "$j"; fi
  done
  # forget unplugged devices, so a pad plugged back on the same eventN is looked at again
  for m in /tmp/joyauto.done.*; do
    [ -e "$m" ] || continue
    [ -e "/sys/class/input/${m##*.}" ] || rm -f "$m"
  done
  sleep 3
done
