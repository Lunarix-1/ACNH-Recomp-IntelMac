#!/bin/bash
# The libraries the Intel Mac package carries, built from source into <prefix>. Homebrew stopped building bottles for
# Intel Macs, and its bottles need the macOS they were built on: these run on MACOSX_DEPLOYMENT_TARGET and newer.
# SDL3, the Vulkan loader, libogg and libvorbis as dylibs, libvpx static, MoltenVK from Khronos' release, and each
# one's licence in <prefix>/licenses/<name>/. Every source is pinned: archives by SHA-256, git tags by commit.
# usage: tools/build_mac_x64_deps.sh <prefix>
# needs: Xcode command line tools, cmake, ninja, nasm, python3, git, curl
set -euo pipefail
[ "$(uname)" = Darwin ] && [ "$(uname -m)" = x86_64 ] || { echo "Intel Mac only"; exit 1; }
PREFIX=${1:?usage: tools/build_mac_x64_deps.sh <prefix>}
mkdir -p "$PREFIX"
PREFIX=$(cd "$PREFIX" && pwd)
export MACOSX_DEPLOYMENT_TARGET=${MACOSX_DEPLOYMENT_TARGET:-15.0}
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
JOBS=$(sysctl -n hw.ncpu)

archive() {  # <url> <sha256>: downloaded, checked, extracted into $WORK
    local file=$WORK/${1##*/}
    curl -fsSL --retry 3 -o "$file" "$1"
    echo "$2  $file" | shasum -a 256 -c - >/dev/null || { echo "$1: not the expected file"; exit 1; }
    tar -xf "$file" -C "$WORK"
}
checkout() {  # <github repo> <tag> <commit> <folder>
    git -c advice.detachedHead=false clone -q --depth 1 --branch "$2" "https://github.com/$1" "$WORK/$4"
    [ "$(git -C "$WORK/$4" rev-parse HEAD)" = "$3" ] || { echo "$1 $2: not the expected commit"; exit 1; }
}
cm() {  # <source> <options...>: a release build installed into the prefix, with absolute install names
    local src=$1 bld
    shift
    # Not "<src>-build": SDL's source_group check takes a folder whose name only starts with the source's for inside it.
    bld=$WORK/build/${src##*/}
    cmake -S "$src" -B "$bld" -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$PREFIX" \
          -DCMAKE_INSTALL_LIBDIR=lib -DCMAKE_PREFIX_PATH="$PREFIX" -DCMAKE_INSTALL_NAME_DIR="$PREFIX/lib" \
          -DCMAKE_BUILD_WITH_INSTALL_NAME_DIR=ON -DCMAKE_OSX_DEPLOYMENT_TARGET="$MACOSX_DEPLOYMENT_TARGET" \
          -DCMAKE_POLICY_VERSION_MINIMUM=3.5 "$@"
    cmake --build "$bld"
    cmake --install "$bld"
}
licence() {  # <name> <files...>
    local name=$1
    shift
    mkdir -p "$PREFIX/licenses/$name"
    cp "$@" "$PREFIX/licenses/$name/"
}

archive https://github.com/libsdl-org/SDL/releases/download/release-3.4.16/SDL3-3.4.16.tar.gz \
        7322236cd12090c3eb40b9728be4d49c76f66ad17d04369584d4ecad5cf77c68
cm "$WORK/SDL3-3.4.16" -DSDL_SHARED=ON -DSDL_STATIC=OFF -DSDL_TESTS=OFF -DSDL_EXAMPLES=OFF
licence sdl3 "$WORK/SDL3-3.4.16/LICENSE.txt"

checkout KhronosGroup/Vulkan-Headers v1.4.357 e3b1eec08173d6b825cd3ac88c885a63b621504a headers
cm "$WORK/headers"
checkout KhronosGroup/Vulkan-Loader v1.4.357 5f157b62e333c63260d05d81bf66faa216ab0fb8 loader
cm "$WORK/loader" -DVULKAN_HEADERS_INSTALL_DIR="$PREFIX" -DBUILD_TESTS=OFF
licence vulkan-loader "$WORK/loader/LICENSE.txt"

archive https://github.com/KhronosGroup/MoltenVK/releases/download/v1.4.2/MoltenVK-macos.tar \
        f95765a6229cb7b915990a2890ce12ebe36a730b021545d3d52ae69ce4c4024e
cp "$WORK/MoltenVK/MoltenVK/dynamic/dylib/macOS/libMoltenVK.dylib" "$PREFIX/lib/"
licence molten-vk "$WORK/MoltenVK/LICENSE"

archive https://github.com/xiph/ogg/releases/download/v1.3.6/libogg-1.3.6.tar.gz \
        83e6704730683d004d20e21b8f7f55dcb3383cdf84c0daedf30bde175f774638
cm "$WORK/libogg-1.3.6" -DBUILD_SHARED_LIBS=ON -DBUILD_TESTING=OFF
licence libogg "$WORK/libogg-1.3.6/COPYING"
archive https://github.com/xiph/vorbis/releases/download/v1.3.7/libvorbis-1.3.7.tar.gz \
        0e982409a9c3fc82ee06e08205b1355e5c6aa4c36bca58146ef399621b0ce5ab
cm "$WORK/libvorbis-1.3.7" -DBUILD_SHARED_LIBS=ON
licence libvorbis "$WORK/libvorbis-1.3.7/COPYING"

# darwin23 is macOS 14. The decoder alone, static.
checkout webmproject/libvpx v1.15.2 d168454ecd099805c675d4a98c66f4891373302a libvpx
(cd "$WORK/libvpx" &&
     ./configure --prefix="$PREFIX" --target=x86_64-darwin23-gcc --as=nasm --enable-pic --enable-vp9-highbitdepth \
                 --disable-vp8-encoder --disable-vp9-encoder --disable-examples --disable-tools --disable-docs \
                 --disable-unit-tests --extra-cflags="-mmacosx-version-min=$MACOSX_DEPLOYMENT_TARGET" &&
     make -j"$JOBS" && make install)
licence libvpx "$WORK/libvpx/LICENSE"
echo "libraries in $PREFIX (macOS $MACOSX_DEPLOYMENT_TARGET and newer)"
