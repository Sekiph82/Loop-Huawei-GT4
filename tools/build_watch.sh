#!/bin/bash
# Builds and signs the G7 watch app in WSL (Ubuntu). Run tools/ohos_setup.sh once first.
#   wsl -d Ubuntu -- bash tools/build_watch.sh            -> signing/ must hold signing.env, key, cert, profiles/com.c8nyqf627w.g7saat.p7b
#   HUASIDELOAD_SKIP_SIGN=1 wsl -d Ubuntu -- bash tools/build_watch.sh   -> compile check only
set -euo pipefail
REPO="$(cd "$(dirname "$0")/.." && pwd)"
export PATH=~/ohos/node/bin:~/ohos/jdk/bin:$PATH
export OHOS_SDK=~/ohos/sdk9 NODE16=~/ohos/node/bin/node
export HUASIDELOAD_SIGNING_DIR="$REPO/signing" HUASIDELOAD_OUT_DIR="$REPO/out"
export HUASIDELOAD_PHONE_PACKAGE=com.C8NYQF627W.g7saat
exec "$REPO/vendor/HuaSideload/tools/build-watch-app.sh" "$REPO/watch-app"
