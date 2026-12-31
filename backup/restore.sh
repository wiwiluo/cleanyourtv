#!/usr/bin/env bash
# SY900Pro (192.168.31.201) — undoes the CleanYourTV changes made on 2026-12-30.
#
# 1) re-enables the 4 telecom packages frozen by hand before the repo list existed
#    (they are not in tools/disable.sh's recovery record)
# 2) tools/restore.sh for the repo list: uses the record in ~/.cleanyourtv/ — re-enables the
#    12 recorded packages INCLUDING 当贝桌面, sets Home back to it, restores animation scales
# 3) disables the CleanYourTV launcher (com.gathin.tvhome), so Home is 当贝桌面 again
#
# Needs ADB on the box (ZNAdbSettings tile on the new Home after a reboot).
# Usage:  ./backup/restore.sh        (TV_HOST defaults to 192.168.31.201)
set -euo pipefail
cd "$(dirname "$0")/.."
export TV_HOST="${TV_HOST:-192.168.31.201}"
PY=tools/venv/bin/python

echo "== 1) telecom packages frozen before the list"
for p in com.staryea.sclauncher com.android.amt.setupwizard com.changhong.selfupdate com.amt.itms; do
  "$PY" -I tools/tv.py "pm enable --user 0 $p"
done

echo "== 2) debloat list (recorded state: re-enables 当贝桌面, Home back to it, animation scales)"
tools/restore.sh work/debloat.txt

echo "== 3) take the CleanYourTV launcher out"
"$PY" -I tools/tv.py "pm disable-user --user 0 com.gathin.tvhome"
echo "Done. Home should be 当贝桌面 again (reboot the box if the picture does not change)."
