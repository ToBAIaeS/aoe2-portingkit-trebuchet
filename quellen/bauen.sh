#!/bin/zsh
# Baut ntdll.so, ntdll.dll, x87sidecar und kurzbefehl aus dem Quellcode nach (Ausgabe: ./bau/fertig).
# Braucht: Xcode Command Line Tools, cmake, bison >= 3 (BISON_BIN), llvm-mingw (LLVM_MINGW = Ordner der Toolchain)
set -euo pipefail
Q=${0:A:h}; : ${LLVM_MINGW:?Ordner der llvm-mingw-Toolchain angeben}; BISON_BIN=${BISON_BIN:-/opt/homebrew/opt/bison/bin}
mkdir -p bau/fertig bau/src; cd bau
[[ -f cx.tar.gz ]] || curl -fL -o cx.tar.gz https://media.codeweavers.com/pub/crossover/source/crossover-sources-26.3.0.tar.gz
print "ac99c8ca4b3848f3e81784135f023df266b61c2345726ea55a50b3e030dd6872  cx.tar.gz" | shasum -a 256 -c
if [[ ! -d src/sources/wine ]]; then
  tar -xzf cx.tar.gz -C src sources/wine
  for p in aoe2-softfault f59-release; do patch -d src/sources/wine -p1 < "$Q/crossover-26.3.0-ntdll-$p.patch"; done
fi
export PATH="$LLVM_MINGW/bin:$BISON_BIN:$PATH"
mkdir -p wine && cd wine
# Mindestversion wie im Original (macOS 12). pipe2 gibt es erst ab macOS 27.
export MACOSX_DEPLOYMENT_TARGET=12.0 ac_cv_func_pipe2=no
[[ -f Makefile ]] || CFLAGS="-g -O2 -U_FORTIFY_SOURCE -D_FORTIFY_SOURCE=0 -mmacosx-version-min=12.0 -Werror=unguarded-availability-new" LDFLAGS="-mmacosx-version-min=12.0" CC="$(xcrun -f clang) -arch x86_64 -isysroot $(xcrun --show-sdk-path)" ../src/sources/wine/configure --host=x86_64-apple-darwin --enable-win64 --without-x --without-vulkan --without-gstreamer --without-freetype
make -j"$(sysctl -n hw.ncpu)" dlls/ntdll/all; cd ..
if [[ ! -d sidecar ]]; then
  git clone https://github.com/NerRobDog/x87sidecar sidecar; git -C sidecar checkout c407ddf
  git -C sidecar apply "$Q/x87sidecar-c407ddf-trebuchet.patch"
fi
cmake -S sidecar -B sidecar/build -DCMAKE_BUILD_TYPE=Release -DCMAKE_OSX_ARCHITECTURES=arm64 -DCMAKE_OSX_DEPLOYMENT_TARGET=14.0
cmake --build sidecar/build --target x87sidecar
cp wine/dlls/ntdll/ntdll.so wine/dlls/ntdll/x86_64-windows/ntdll.dll sidecar/build/bin/x87sidecar fertig/
llvm-strip --strip-debug fertig/ntdll.dll; strip -S fertig/ntdll.so; strip -S -x fertig/x87sidecar
swiftc -O -target arm64-apple-macos12.0 "$Q/kurzbefehl.swift" -o fertig/kurzbefehl
codesign -f -s - fertig/ntdll.so fertig/x87sidecar fertig/kurzbefehl; ls -la fertig
