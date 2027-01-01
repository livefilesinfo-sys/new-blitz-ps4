#!/usr/bin/env bash
# Builds New Blitz for a jailbroken PS4 from source, with the game code made from your own ROM.
#   bash scripts/build_ps4.sh "NFL Blitz 2000 (USA).zip"        (.zip, .z64, .n64 or .v64)
# Ubuntu 24.04, 64-bit (also in WSL). Result: out/New-Blitz-PS4-v<version>.pkg and its .elf (for crash logs).
# Downloads and builds go to ~/newblitz-ps4-build (WORK=<folder> for another one, without spaces). Running it again goes on
# where it stopped.
# The newest add-ons (2026 Season, leagues, weekly rosters) are downloaded first and go into the package, with your ROM and
# whatever you put in the folder "My add-ons and mods". Options, in front of the line:
#   ADDONS=no        no downloaded add-ons          ROM_INSIDE=no    leave the ROM out of the package
#   PREBUILT=no      build everything here instead of downloading the ready-made parts (PREBUILT.md; 30 minutes to 2 hours)
#   MY_ADDONS=<folder>, PC_APP=<New Blitz's settings folder on this computer, for the add-ons you put in there>
set -euo pipefail
VERSION="${VERSION:-01.10}"
BUILD=1388  # New Blitz 1.1.8's own number: add-ons say which build they need
HERE="$(cd "$(dirname "$0")/.." && pwd)"
# How: fast (the ready-made parts are downloaded, only the game's code is built), full (everything is built here), or
# make (GitHub's computer makes the ready-made parts; it has no ROM). See PREBUILT.md.
MODE=fast; [ "${PREBUILT:-yes}" != no ] && [ -f "$HERE/scripts/prebuilt.txt" ] || MODE=full
[ "${PREBUILT:-}" = make ] && { MODE=make; set -- "$HERE/LICENSE"; }
[ $# -ge 1 ] && [ -f "$1" ] || { echo "usage: bash scripts/build_ps4.sh <your NFL Blitz 2000 (USA) ROM>"; exit 1; }
ROM="$(readlink -f "$1")"
ADDONS="${ADDONS:-yes}"; MY_ADDONS="${MY_ADDONS:-$HERE/My add-ons and mods}"; PC_APP="${PC_APP:-}"
W="$(readlink -m "${WORK:-$HOME/newblitz-ps4-build}")"
case "$W" in *" "*) echo "The work folder can't have a space in its name: $W"; exit 1;; esac
ADDONS_DIR="$W"
# A computer that already built everything goes on with that: nothing is left to do but the package.
[ $MODE = fast ] && [ -f "$W/.done-mesa" ] && [ -x "$W/build/app/BlitzRecompiled" ] && [ "${PREBUILT:-}" != yes ] && MODE=full
[ $MODE = fast ] && W="$W/fast"
mkdir -p "$W"/{src,logs,build,tools}
CORES="$(nproc)"; MEM=$(( $(awk '/MemTotal/{print $2}' /proc/meminfo) / 1800000 + 1 ))
export JOBS="${JOBS:-$(( CORES < MEM ? CORES : MEM ))}"
export CLANG_VER=20 PSB="$W" PS4_KIT="$W/src/ps4-kit" OPENORBIS="$W/openorbis" PS4_SYSROOT="$W/sysroot" PS4_MESA_BUILD="$W/build/mesa"
export OO_PS4_TOOLCHAIN="$OPENORBIS" LLVM_VER=21.1.8
export DOTNET_CLI_TELEMETRY_OPTOUT=1 DOTNET_SYSTEM_GLOBALIZATION_INVARIANT=1 DOTNET_NOLOGO=1
unset CFLAGS CXXFLAGS CPPFLAGS LDFLAGS || true
S="$W/src"; OO="$OPENORBIS"; P="$W/prefix"

STEPS=8; [ $MODE = fast ] && STEPS=5; STEP=0
step() { STEP=$((STEP + 1)); echo; echo "== $STEP/$STEPS $*"; }
done_() { [ -f "$W/.done-$1" ]; }
mark() { touch "$W/.done-$1"; }
run() {  # run <log name> <command...>: quiet, with the end of the log when it fails
    local log="$W/logs/$1.log"; shift
    "$@" > "$log" 2>&1 && return
    echo "FAILED. The end of $log:"; { grep -E 'error|Error|ERROR|FAILED' "$log" || true; } | head -15; tail -15 "$log"
    { echo "New Blitz for PS4 $(cat "$HERE/VERSION"), step: $(basename "$log" .log)"; tail -400 "$log"; } > "$HERE/problem.txt" 2>/dev/null || true
    echo; echo "The details are in problem.txt, in the folder of this project. Attach it if you open an issue."; exit 1
}
get() {  # get <folder> <repo> <commit>: exactly this version
    [ -f "$S/$1/.got" ] && return
    rm -rf "${S:?}/$1"; mkdir -p "$S/$1"; echo "   $1"
    git -C "$S/$1" init -q; git -C "$S/$1" remote add origin "https://github.com/$2"
    git -C "$S/$1" fetch -q --depth 1 origin "$3"; git -C "$S/$1" -c advice.detachedHead=false checkout -q FETCH_HEAD; touch "$S/$1/.got"
}

missing=""
tools="git make curl clang-20 ld.lld-20 llvm-ar-20 zstd python3 unzip dotnet"
[ $MODE = fast ] || tools="$tools cmake ninja clang++ glslangValidator go flex bison pkg-config nasm"
[ "$ADDONS" = no ] || [ $MODE = make ] || tools="$tools xvfb-run"
for t in $tools; do
    command -v $t >/dev/null || missing="$missing $t"
done
[ $MODE = fast ] || [ -d /usr/include/libdrm ] || missing="$missing libdrm-dev"
[ "$ADDONS" = no ] || [ $MODE = make ] || ls /usr/share/vulkan/icd.d/lvp_icd*.json >/dev/null 2>&1 || missing="$missing mesa-vulkan-drivers"
python3 -c 'import ensurepip' 2>/dev/null || missing="$missing python3-venv"
[ -z "$missing" ] || { echo "Missing:$missing. Run the 'sudo apt install' line of $([ $MODE = fast ] && echo 'the install guide' || echo PREBUILT.md) first."; exit 5; }

if [ -d "$S/newblitz" ] && [ "$(cat "$W/.patches" 2>/dev/null || true)" != "$(cat "$HERE"/patches/*.patch | sha256sum)" ]; then
    echo "A newer version of this project: its changes are applied to fresh sources."
    rm -rf "$S/newblitz" "$S/.submodules" "$W/build/app" "$W/.done-patches" "$W/.done-recomp" "$W/.done-libs" "$W/.done-prebuilt"
fi
cat "$HERE"/patches/*.patch | sha256sum > "$W/.patches"

[ $MODE = make ] && echo "Making the ready-made parts, without a ROM" || step "Checking your ROM"
get newblitz blitzrecomp/newblitz bc8952c085ace9668168d3085b51588ad8ac573b
NB="$S/newblitz"
cd "$NB"
if [ $MODE != make ]; then
find "$NB/rom" -type f ! -name README.md -delete
case "${ROM,,}" in
    *.zip) python3 -I - "$ROM" "$NB/rom" <<'PY'
import sys, zipfile, pathlib
z = zipfile.ZipFile(sys.argv[1]); n = 0
for i in z.infolist():
    ext = pathlib.PurePosixPath(i.filename).suffix.lower()
    if ext in (".z64", ".n64", ".v64"):
        n += 1; (pathlib.Path(sys.argv[2]) / f"blitz{n}{ext}").write_bytes(z.read(i))
sys.exit(0 if n else "There is no .z64, .n64 or .v64 file in that zip")
PY
    ;;
    *.z64|*.n64|*.v64) cp "$ROM" "$NB/rom/blitz.${ROM##*.}" ;;
    *) echo "The ROM has to be a .zip, .z64, .n64 or .v64 file"; exit 1 ;;
esac
[ -x .venv/bin/python ] || run venv make venv
make -s rom-import > "$W/logs/rom.log" 2>&1 && make -s rom-verify || { cat "$W/logs/rom.log"; echo "This isn't a ROM New Blitz can use. You need NFL Blitz 2000 (USA), v1.0 or v1.1."; exit 1; }
fi

if [ $MODE != make ]; then
step "The newest add-ons and mods"
if [ "$ADDONS" = no ]; then echo "   left out (ADDONS=no)"; else
    bash "$HERE/scripts/get_addons.sh" "$ADDONS_DIR" || { echo "The newest add-ons couldn't be downloaded. Check the internet connection and run this again, or put ADDONS=no in front of the line to build without them."; exit 4; }
fi
addons=(--build $BUILD --out "$W/build/setup" --mine "$MY_ADDONS")
[ "$ADDONS" = no ] || addons+=(--app "$ADDONS_DIR/addons/home/.config/Blitz2026Recompiled")
[ -z "$PC_APP" ] || addons+=(--app "$PC_APP")
[ "${ROM_INSIDE:-yes}" = no ] || addons+=(--rom build/baserom.z64)
rc=0; python3 -I "$HERE/scripts/collect_addons.py" "${addons[@]}" || rc=$?
[ $rc = 0 ] || { [ $rc = 3 ] && [ "$ADDONS" = no ]; } || { echo "Not every add-on is the newest one. Run this again in a few minutes, or put ADDONS=no in front of the line to build without them."; exit 4; }

fi

if [ $MODE = fast ]; then
step "The ready-made parts"
{ read -r url; read -r sum; } < "$HERE/scripts/prebuilt.txt"
if [ "$(cat "$W/.done-prebuilt" 2>/dev/null || true)" != "$sum" ]; then
    file="$W/prebuilt.tar.zst"
    [ -f "$file" ] && echo "$sum  $file" | sha256sum -c --quiet 2>/dev/null || {
        echo "   downloading"
        curl -fsSL --retry 3 -o "$file.part" "$url" && mv "$file.part" "$file" && echo "$sum  $file" | sha256sum -c --quiet || {
            rm -f "$file" "$file.part"
            echo "The ready-made parts couldn't be downloaded. Run this again, or put PREBUILT=no in front of the line to build everything on this computer."; exit 5; }; }
    tar -I zstd -xf "$file" -C "$W"; rm -f "$file"; echo "$sum" > "$W/.done-prebuilt"
fi
else
step "Getting the sources"
if [ ! -f "$S/.submodules" ]; then run submodules git submodule update --init --recursive --depth 1; touch "$S/.submodules"; fi
get ps4-kit iHaiDeeZ/ps4-kit a59130492a134443ba7ce747e56968127fe11142
get oo OpenOrbis/OpenOrbis-PS4-Toolchain 0a1aaf9dd4a92695538bdeb09fb056d06dd11725
get pacbrew PacBrew/ps4-openorbis 16f27e38760ea21eaf1187d0edbf4342c4a44021
get musl PacBrew/ps4-openorbis-musl 140a653299ffcb1457bc63a5ab1f507d7bb37c54
get create-fself OpenOrbis/create-fself f2da6229684ce320f673c06fceac9c218f621788
get create-gp4 OpenOrbis/create-gp4 bf8e66e9e9bdd92e41e1697893bc8098a151fa24
get LibOrbisPkg maxton/LibOrbisPkg 643477263b2644e0803e0f58b8726ea4e3f3b7d4
get SDL libsdl-org/SDL fa24d868ac2f8fd558e4e914c9863411245db8fd
get freetype freetype/freetype 42608f77f20749dd6ddc9e0536788eaad70ea4b5
get zlib madler/zlib 51b7f2abdade71cd9bb0e7a373ef2610ec6f9daf
get x264 mirror/x264 b35605ace3ddf7c1a5d67a2eb553f034aef41d55
get vo-aacenc mstorsjo/vo-aacenc 41158e488b3fd4e7e0737789bfc717971ee09f10
if [ ! -f "$S/llvm/.got" ]; then
    echo "   llvm"; rm -rf "$S/llvm"
    git -c advice.detachedHead=false clone -q --depth 1 --filter=blob:none --sparse -b llvmorg-$LLVM_VER https://github.com/llvm/llvm-project "$S/llvm"
    git -C "$S/llvm" sparse-checkout set runtimes libcxx libcxxabi libunwind libc cmake llvm/cmake llvm/utils/lit llvm/utils/llvm-lit third-party compiler-rt/lib/builtins
    ln -sfn "$S/llvm" "$S/llvm-project-$LLVM_VER.src"; touch "$S/llvm/.got"
fi
if [ ! -f "$S/mesa/.git/got" ]; then
    echo "   mesa"; rm -rf "$S/mesa"
    git -c advice.detachedHead=false clone -q --depth 1 -b mesa-26.0.8 https://github.com/chaotic-cx/mesa-mirror "$S/mesa"
    [ "$(git -C "$S/mesa" rev-parse HEAD)" = 60e95b787857afbc9a00b693b91c0d9c8923a430 ] || { echo "Mesa isn't the expected version"; exit 1; }
    git -C "$S/mesa" checkout -q -b ps4-kit
    git -C "$S/mesa" -c user.name=ps4 -c user.email=ps4@localhost -c commit.gpgsign=false am -q "$PS4_KIT"/gpu/mesa-patches/*.patch; touch "$S/mesa/.git/got"
fi
STUBS="$W/tools/lib.tar.gz"
[ -f "$STUBS" ] || if [ -n "${STUBS_TAR:-}" ]; then cp "$STUBS_TAR" "$STUBS"; else
    curl -fsSL -o "$STUBS.part" https://github.com/OpenOrbis/orbis-lib-gen/releases/download/v1.3/lib.tar.gz; mv "$STUBS.part" "$STUBS"; fi
echo "050b4898510dc6836c0d14a54d740c81be9ce376b1f2f8a5e57699eb82d584cf  $STUBS" | sha256sum -c --quiet || { rm -f "$STUBS"; exit 1; }

F="--target=x86_64-pc-freebsd12-elf -D_GNU_SOURCE -D__PS4__ -D__ORBIS__ -D__OPENORBIS__ -D__BSD_VISIBLE -fPIC -funwind-tables -march=btver2 -O2 -isysroot $OO -isystem $PS4_SYSROOT/libc-overlay -isystem $OO/include -w"
step "PS4 toolchain"
if ! done_ toolchain; then
    rm -rf "$OO" "$PS4_SYSROOT" "$P"; mkdir -p "$OO"/{lib,bin/linux,cmake,usr/bin,usr/include,usr/lib} "$PS4_SYSROOT"/{lib,include} "$P"/{lib,include/SDL2} "$W/host-tools/bin"
    chmod +x "$PS4_KIT"/toolchain/*.sh "$PS4_KIT"/scripts/*.sh "$PS4_KIT"/gpu/*.sh
    for t in clang clang++ ld.lld llvm-ar llvm-ranlib llvm-strip; do ln -sf "$(command -v $t-20)" "$OO/bin/$t"; done
    ln -sf "$(command -v pkg-config)" "$OO/usr/bin/openorbis-pkg-config"
    echo "   C library"
    (cd "$S/musl"; ./configure --target=x86_64-scei-ps4 --prefix="$OO" --disable-shared CC=clang-20 AR=llvm-ar-20 RANLIB=llvm-ranlib-20 \
        CFLAGS="-fPIC -DPS4 -D_LIBUNWIND_IS_BAREMETAL=1 -DPS4_FLEXIBLE_MEMORY=1 -Wno-implicit-function-declaration -Wno-int-conversion" && make -j"$JOBS" && make install) > "$W/logs/musl.log" 2>&1 || { tail -20 "$W/logs/musl.log"; exit 1; }
    cp -r --update=none "$S/oo/include" "$S/oo/samples" "$OO/"; cp "$S/oo/link.x" "$OO/"; cp "$S/pacbrew/vars/ps4.cmake" "$OO/cmake/"
    clang-20 -w -target x86_64-scei-ps4 -c -o "$OO/lib/crtlib.o" "$S/oo/src/crt/crtlib.c"
    mkdir -p "$W/build/stubs"; tar xzf "$STUBS" -C "$W/build/stubs"; find "$W/build/stubs" -name '*.so' -exec cp {} "$OO/lib/" \;
    cp "$S/pacbrew/orbis-lib-gen/libSceLibcInternal.so" "$OO/lib/"
    for t in create-fself create-gp4; do
        mf=""; [ -f "$S/$t/cmd/$t/go-linux.mod" ] && mf="-modfile=go-linux.mod"
        (cd "$S/$t/cmd/$t"; GOFLAGS=-mod=mod run "$t" go build $mf -o "$OO/bin/$t" .); ln -sf "../$t" "$OO/bin/linux/$t"
    done
    echo "   C++ library"
    B="$W/build/rt"; rm -rf "$B"; mkdir -p "$B"
    for f in "$S"/llvm/compiler-rt/lib/builtins/*.c; do
        case "$f" in *atomic.c|*emutls.c|*enable_execute*|*gcc_personality*|*apple*|*os_version*|*bf*|*clear_cache*|*eprintf*) continue;; esac
        clang-20 --target=x86_64-pc-freebsd12-elf -D_GNU_SOURCE -D__PS4__ -fPIC -funwind-tables -march=btver2 --sysroot="$OO" -isystem "$OO/include" -O2 -w -c "$f" -o "$B/$(basename "$f" .c).o" 2>/dev/null || true
    done
    llvm-ar-20 rcs "$OO/lib/libclang_rt.builtins-x86_64.a" "$B"/*.o
    run libcxx bash "$PS4_KIT/toolchain/build-libcxx.sh"
    B="$W/build/unwind"; rm -rf "$B"; mkdir -p "$B"; U="$S/llvm/libunwind"; UF="$F -DNDEBUG -D_LIBUNWIND_IS_BAREMETAL=1 -D_LIBUNWIND_IS_NATIVE_ONLY -I$U/include"
    clang++-20 $UF -std=c++17 -nostdinc++ -isystem "$PS4_SYSROOT/include/c++/v1" -fno-exceptions -fno-rtti -c "$U/src/libunwind.cpp" -o "$B/libunwind.o"
    for f in UnwindLevel1.c UnwindLevel1-gcc-ext.c Unwind-sjlj.c UnwindRegistersRestore.S UnwindRegistersSave.S; do clang-20 $UF -fexceptions -c "$U/src/$f" -o "$B/$f.o"; done
    llvm-ar-20 rcs "$OO/lib/libunwind.a" "$B"/*.o
    echo "   package tool"
    (cd "$S/LibOrbisPkg"; git checkout -q -- .
     sed -i 's|          ds.Read(output, 0, hdr.BlockSz);|          for (int got = 0, n; got < hdr.BlockSz \&\& (n = ds.Read(output, got, hdr.BlockSz - got)) > 0; got += n) { }|' LibOrbisPkg/PFS/PFSCReader.cs
     sed -i 's|netcoreapp3.0|net8.0|' PkgTool.Core/PkgTool.Core.csproj LibOrbisPkg.Core/LibOrbisPkg.Core.csproj
     mkdir -p "$W/tools/empty"; run pkgtool dotnet publish PkgTool.Core/PkgTool.Core.csproj -c Release -p:UseAppHost=false --source "$W/tools/empty" -o "$W/tools/pkgtool")
    mark toolchain
fi

step "Controllers, sound and fonts (SDL, FreeType, zlib)"
if ! done_ libs; then
    B="$W/build/zlib"; rm -rf "$B"; mkdir -p "$B"
    for f in "$S"/zlib/*.c; do clang-20 $F -DHAVE_UNISTD_H -c "$f" -o "$B/$(basename "$f").o"; done
    llvm-ar-20 rcs "$P/lib/libz.a" "$B"/*.o; cp "$S"/zlib/{zlib,zconf}.h "$P/include/"; cp "$P/lib/libz.a" "$PS4_SYSROOT/lib/"; cp "$S"/zlib/{zlib,zconf}.h "$PS4_SYSROOT/include/"
    (cd "$S/SDL"; git checkout -q -- .; git clean -qfd -e .got; git apply "$HERE/patches/sdl2.patch"
     B="$W/build/sdl"; rm -rf "$B"; mkdir -p "$B"
     ls src/*.c src/{atomic,audio,audio/ps4,audio/dummy,cpuinfo,events,file,filesystem/dummy,haptic,haptic/dummy,hidapi,joystick,joystick/ps4,joystick/virtual,libm,loadso/dummy,locale,locale/dummy,misc,misc/dummy,power,render,render/software,sensor,sensor/dummy,stdlib,thread,thread/pthread,timer,timer/unix,video,video/dummy,video/yuv2rgb,dynapi}/*.c src/core/ps4_modules.c |
       xargs -P"$JOBS" -I{} sh -c "clang-20 $F -Iinclude -DSDL_MAIN_HANDLED -c {} -o $B/\$(echo {} | tr / _).o" > "$W/logs/sdl.log" 2>&1 || { head -20 "$W/logs/sdl.log"; exit 1; }
     rm -f "$P/lib/libSDL2.a"; llvm-ar-20 rcs "$P/lib/libSDL2.a" "$B"/*.o; cp include/*.h "$P/include/SDL2/")
    run freetype-configure cmake -S "$S/freetype" -B "$W/build/freetype" -G Ninja -DCMAKE_TOOLCHAIN_FILE="$PS4_KIT/toolchain/ps4-kit-toolchain.cmake" -DCLANG_VER=20 \
        -DCMAKE_TRY_COMPILE_TARGET_TYPE=STATIC_LIBRARY -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$P" \
        -DFT_DISABLE_ZLIB=ON -DFT_DISABLE_PNG=ON -DFT_DISABLE_HARFBUZZ=ON -DFT_DISABLE_BZIP2=ON -DFT_DISABLE_BROTLI=ON
    run freetype ninja -C "$W/build/freetype" install
    mark libs
fi

if ! done_ recorder; then  # Creator Mode's picture (x264) and sound (vo-aacenc)
    echo "   Creator Mode"
    B="$W/build/recorder"; rm -rf "$B"; mkdir -p "$B"/{x264,aac,empty}; cp -r "$S/x264/." "$B/x264"
    printf '%s\n' '#!/bin/bash' "# configure's probes only have to link; the real link is New Blitz's" \
        "for a in \"\$@\"; do [ \"\$a\" = -c ] && exec clang-20 $F -Dpthread_create=blitz_x264_pthread_create \"\$@\"; done" \
        "exec clang-20 $F -fuse-ld=$(command -v ld.lld-20) -nostdlib -Wl,--unresolved-symbols=ignore-all \"\$@\"" > "$B/cc"
    chmod +x "$B/cc"; for l in m pthread; do llvm-ar-20 rc "$B/empty/lib$l.a"; done
    cd "$B/x264"
    run x264-configure env CC="$B/cc" AR=llvm-ar-20 RANLIB=llvm-ranlib-20 STRIP=llvm-strip-20 AS=nasm ./configure --host=x86_64-freebsd \
        --enable-static --enable-pic --disable-cli --disable-opencl --bit-depth=8 --chroma-format=420 --disable-avs --disable-swscale \
        --disable-lavf --disable-ffms --disable-gpac --disable-lsmash --prefix="$P" --extra-ldflags="-L$B/empty"
    run x264 make -j"$JOBS" lib-static; run x264-install make install-lib-static
    cd "$S/vo-aacenc"
    for f in common/cmnMemory.c aacenc/basic_op/*.c aacenc/src/*.c; do clang-20 $F -Iaacenc/inc -Iaacenc/basic_op -Icommon/include -c "$f" -o "$B/aac/$(basename "$f" .c).o"; done
    rm -f "$P/lib/libvo-aacenc.a"; llvm-ar-20 rcs "$P/lib/libvo-aacenc.a" "$B"/aac/*.o; cp common/include/*.h "$P/include/"
    cd "$NB"; mark recorder
fi

step "PS4 graphics driver (Mesa RADV, the first long part)"
if ! done_ mesa; then
    D="$S/libdrm"; mkdir -p "$D/include/drm" "$D/amdgpu"; cp /usr/include/libdrm/*.h "$D/include/drm/"; cp /usr/include/xf86drm*.h "$D/"; cp /usr/include/libdrm/amdgpu.h "$D/amdgpu/"
    LDLLD="$(command -v ld.lld-20)"; [ "$LDLLD" = /usr/bin/ld.lld-20 ] || echo "   note: ld.lld-20 is at $LDLLD, Mesa expects /usr/bin"
    # Mesa looks for zlib where its own build files are: the one made for the PS4 in step 5, not whatever the computer has.
    mkdir -p "$W/mesa-pkgconfig/zlib"; cp "$S"/zlib/{zlib,zconf}.h "$W/mesa-pkgconfig/zlib/"
    printf '%s\n' "Name: zlib" "Description: zlib for the PS4" "Version: $(sed -n 's/^#define ZLIB_VERSION "\([0-9.]*\).*/\1/p' "$S/zlib/zlib.h")" \
        "Cflags: -I$W/mesa-pkgconfig/zlib" "Libs: $P/lib/libz.a" > "$W/mesa-pkgconfig/zlib.pc"
    run mesa bash "$PS4_KIT/gpu/build-mesa.sh"; mark mesa
fi

fi

[ $MODE = make ] && step "New Blitz's source" || step "The game's code, from your ROM"
cd "$NB"
[ $MODE != fast ] || [ -f ext/n64sym/src/builtin_signatures.sig ] || run n64sym git submodule update --init --depth 1 ext/n64sym
if ! done_ patches; then
    [ $MODE = fast ] || run patches make patches
    git apply --whitespace=nowarn "$HERE/patches/newblitz.patch"
    if [ $MODE != fast ]; then
    git -C lib/rt64 apply --whitespace=nowarn "$HERE/patches/rt64.patch"
    git -C lib/rt64/src/contrib/plume apply --whitespace=nowarn "$HERE/patches/plume.patch"
    git -C lib/RecompFrontend apply --whitespace=nowarn "$HERE/patches/recompfrontend.patch"
    git -C lib/N64ModernRuntime/N64Recomp/lib/sljit apply --whitespace=nowarn "$HERE/patches/sljit.patch"
    fi
    mark patches
fi
if [ $MODE = make ]; then  # only the tools that make the game's code, and empty files in place of that code
    run n64recomp make build/n64recomp/N64Recomp
    G=build/engine32/savestate/RecompiledFuncs; mkdir -p $G build/rsp
    printf '%s\n' '#include "recomp.h"' '#include "blitz_hooks.h"' > $G/funcs.h
    echo '#include "funcs.h"' > $G/funcs_0.c
    touch $G/{ss_runtime,ss_sites}.h $G/{recomp_overlays.inl,lookup.cpp} build/engine32/engine32_sites.inc
    printf '#include "librecomp/%s.hpp"\n' rsp rsp_vu_impl > build/rsp/n_aspMain.cpp
elif ! done_ recomp; then
    run recomp make recomp-modern rsp
    run savestates python3 tools/savestate/resumable.py --in build/engine32/RecompiledFuncs --out build/engine32/savestate/RecompiledFuncs --rom build/baserom.z64 --sinks sleep,recv
    mark recomp
fi

A="$W/build/app"
if [ $MODE = fast ]; then
step "New Blitz"
run app python3 -I "$HERE/scripts/prebuilt.py" build "$W" "$JOBS"
# New Blitz's own files next to the app, as its CMakeLists.txt puts them there
rm -rf "$A/assets" "$A/art"; mkdir -p "$A/art"; cp -R assets "$A/assets"; rm -rf "$A/assets/scss"; cp recompcontrollerdb.txt "$A/"
cp -R art/blitz2026/files art/blitz2026/logo27 "$A/art/"
else
step "New Blitz (the second long part)"
[ -x "$W/tools/file_to_c" ] || clang++ -std=c++17 -O2 lib/rt64/src/tools/file_to_c/file_to_c.cpp -o "$W/tools/file_to_c"
run configure cmake -S . -B "$A" -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_TOOLCHAIN_FILE="$PS4_KIT/toolchain/ps4-kit-toolchain.cmake" \
    -DCLANG_VER=20 -DPS4_KIT_NETFS=OFF -DPS4_MESA_BUILD="$PS4_MESA_BUILD" -DBLITZ_PS4_PREFIX="$P" -DBLITZ_FLAVOUR=modern \
    -DBLITZ_CONTENT=public -DBLITZ_SAVESTATES=ON -DBLITZ_SOFT_RECORDER=ON -DBLITZ_VERSION=1.1.8 -DBLITZ_BUILD_NUMBER=$BUILD -DRT64_HOST_FILE_TO_C="$W/tools/file_to_c"
if [ $MODE = make ]; then
    mkdir -p "$HERE/out"
    run prebuilt python3 -I "$HERE/scripts/prebuilt.py" pack "$W" "$A" "$HERE/out/newblitz-ps4-parts.tar.zst" "$(cat "$W/.patches" | cut -c1-16)"
    tail -1 "$W/logs/prebuilt.log"; (cd "$HERE/out"; sha256sum newblitz-ps4-parts.tar.zst); exit 0
fi
run app ninja -C "$A" -j"$JOBS" BlitzRecompiled BlitzRecompiled_eboot
fi
T="$W/build/stage"; rm -rf "$T"; mkdir -p "$T/sce_sys" "$T/packs" "$HERE/out"
cp "$A/BlitzRecompiled_eboot/eboot.bin" "$T/"; cp -R "$A/assets" "$A/art" "$T/"; cp "$A/recompcontrollerdb.txt" "$T/"; cp art/credits/credits.wms "$T/art/"
if [ -f "$W/build/setup/builder_done" ]; then cp -R "$W/build/setup" "$T/setup"; fi
echo packs > "$T/packs/readme.txt"; echo 1 > "$T/engine-original"
.venv/bin/python -c "
from PIL import Image; import sys
Image.open(sys.argv[1]).convert('RGB').resize((512,512),Image.LANCZOS).save(sys.argv[2])" icons/app_2026.png "$T/sce_sys/icon0.png"
PKGTOOL="dotnet $W/tools/pkgtool/PkgTool.Core.dll" NO_RIGHT_SPRX=1 run package bash "$PS4_KIT/scripts/make-pkg.sh" "$T" BLTZ00001 "New Blitz" "$VERSION" NEWBLITZPS4 "$W/build"
OUT="$HERE/out/New-Blitz-PS4-v$VERSION"
cp "$(tail -1 "$W/logs/package.log")" "$OUT.pkg"; cp "$A/BlitzRecompiled" "$OUT.elf"
dotnet "$W/tools/pkgtool/PkgTool.Core.dll" pkg_validate "$OUT.pkg" > "$W/logs/validate.log" 2>&1 || true
if ! grep -q '^\[OK\]' "$W/logs/validate.log" || grep -qv '^\[OK\]' "$W/logs/validate.log"; then grep -v '^\[OK\]' "$W/logs/validate.log"; echo "The package didn't pass its check"; exit 1; fi
rm -f "$HERE/problem.txt"
echo; echo "Done: $OUT.pkg"
echo "It has code made from your ROM, and your add-ons, in it: keep it for yourself."
