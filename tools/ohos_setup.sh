#!/bin/bash
# OpenHarmony API 9 SDK + Node 16 + JDK 17 under ~/ohos (no sudo). Only for compile-checking the G7 watch app.
set -euo pipefail
D=~/ohos; mkdir -p $D/dl && cd $D/dl
[ -f node.tar.xz ] || curl -sSLo node.tar.xz https://nodejs.org/dist/v16.20.2/node-v16.20.2-linux-x64.tar.xz
[ -f jdk.tar.gz ] || curl -sSLo jdk.tar.gz 'https://api.adoptium.net/v3/binary/latest/17/ga/linux/x64/jdk/hotspot/normal/eclipse'
[ -f sdk.tar.gz ] || curl -sSLo sdk.tar.gz https://repo.huaweicloud.com/openharmony/os/3.2-Release/ohos-sdk-windows_linux-public.tar.gz
cd $D
[ -d node ] || { mkdir node && tar -xJf dl/node.tar.xz -C node --strip-components=1; }
[ -d jdk ] || { mkdir jdk && tar -xzf dl/jdk.tar.gz -C jdk --strip-components=1; }
if [ ! -d sdk9/js ]; then
  mkdir -p sdk9 x && tar -xzf dl/sdk.tar.gz -C x --wildcards '*linux/js-*' '*linux/toolchains-*'
  for z in $(find x -name 'js-*.zip' -o -name 'toolchains-*.zip'); do unzip -q -o "$z" -d sdk9; done
  rm -rf x
fi
ls sdk9
export PATH=$D/node/bin:$D/jdk/bin:$PATH
cd sdk9/js/build-tools/ace-loader && [ -d node_modules/webpack ] || npm install --no-audit --no-fund --loglevel=error
echo SETUP_OK
