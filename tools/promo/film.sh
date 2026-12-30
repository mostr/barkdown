#!/bin/bash
# film.sh <take> [record]: plays film.txt in the demo app once the Mac is idle.
# Without "record" it only saves the stills, to check where the clicks land.
set -uo pipefail
kit=$(cd "$(dirname "$0")" && pwd)
export PROMO_DIR=${PROMO_DIR:-/private/tmp/barkdown-promo}
cd "$PROMO_DIR" || exit 1
mkdir -p "out/$1"
idle() { ioreg -c IOHIDSystem | awk '/HIDIdleTime/{print int($NF/1e9); exit}'; }
end=$(($(date +%s) + ${WAIT:-600}))
while [ "$(idle)" -lt "${NEED:-15}" ]; do
    sleep 1
    [ "$(date +%s)" -gt "$end" ] && { echo "The Mac was in use all the time"; exit 5; }
done
rm -rf home/Notes home/.config
cp -R notes0 home/Notes
./rec "$kit/film.txt" "out/$1" ${2:+record}
code=$?
# After a crash the demo window would stay. The path is not that of a real app.
pkill -f "$PROMO_DIR/app/Barkdown" && echo "Closed a demo window that was left"
exit $code
