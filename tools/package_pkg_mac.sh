#!/bin/bash
# The macOS installer: a .pkg, made from the release zip of tools/package_release_mac.sh, that puts ACNHRecomp.app in
# /Applications. Unsigned (no Apple Developer ID): macOS refuses to open it until the player allows it in System
# Settings > Privacy & Security > Open Anyway. What it installs carries no quarantine, so the app then opens as is.
# The installer's pages: a welcome (no game files are included, macOS 15 or newer), and the licences of the package
# (LICENSE, THIRD-PARTY.txt and the LICENSE-*.txt of the zip), which a binary distribution must carry.
# usage: tools/package_pkg_mac.sh <version>    (after tools/package_release_mac.sh <version>)
#        -> private/release/ACNHRecomp-<version>-macOS-<arch>.pkg
cd "$(dirname "$0")/.." || exit 1
set -e
VER=${1:?usage: tools/package_pkg_mac.sh <version>}
[ "$(uname)" = Darwin ] || { echo "macOS only"; exit 1; }
case $(uname -m) in
  x86_64) ARCH=x64   HOST_ARCH=x86_64 ;;
  arm64)  ARCH=arm64 HOST_ARCH=arm64 ;;
  *) echo "unsupported Mac architecture: $(uname -m)"; exit 1 ;;
esac
MIN=${MACOSX_DEPLOYMENT_TARGET:-15.0}
ZIP=private/release/ACNHRecomp-$VER-macOS-$ARCH.zip
PKG=private/release/ACNHRecomp-$VER-macOS-$ARCH.pkg
[ -f "$ZIP" ] || { echo "no $ZIP: run tools/package_release_mac.sh $VER first"; exit 1; }
W=private/release/pkg-work
rm -rf "${W:?}" "$PKG"
mkdir -p "$W/zip" "$W/root" "$W/res"

ditto -x -k "$ZIP" "$W/zip"
Z=$W/zip/ACNHRecomp
[ -d "$Z/ACNHRecomp.app" ] || { echo "no ACNHRecomp.app in $ZIP"; exit 1; }
ditto "$Z/ACNHRecomp.app" "$W/root/ACNHRecomp.app"
codesign --verify --deep "$W/root/ACNHRecomp.app" || { echo "the app's signature does not verify"; exit 1; }

# The component: not relocatable, so an ACNHRecomp.app found elsewhere on the disk (an unzipped copy) is left alone and
# this one goes to /Applications.
pkgbuild --analyze --root "$W/root" "$W/component.plist" >/dev/null
plutil -replace 0.BundleIsRelocatable -bool NO "$W/component.plist"
pkgbuild --root "$W/root" --component-plist "$W/component.plist" --identifier io.github.acnhrecomp.app \
         --version "${VER#v}" --install-location /Applications "$W/app.pkg"

cat > "$W/res/welcome.txt" <<TXT
Project Dodo for Intel Macs ($VER)

This installs ACNHRecomp.app in your Applications folder.

NO GAME FILES ARE INCLUDED. There is no code, asset, key or firmware from the game in this installer. You need the ExeFS and RomFS you extracted from your own legally obtained copy of the game, with update 3.0.3. The app prepares the game from those folders the first time it runs.

Requires macOS $MIN (Sequoia) or newer and an Intel Mac with AVX2 (every Mac that runs macOS 15 has it).

The app is not signed by Apple. Your settings and the prepared game are kept in ~/Library/Application Support/ACNHRecomp, not in the app: installing a newer version keeps them.

Animal Crossing is a trademark of Nintendo. This project is not affiliated with or endorsed by Nintendo.
TXT
{
  for f in "$Z/LICENSE" "$Z/THIRD-PARTY.txt" "$Z"/LICENSE-*.txt "$Z"/OFL-*.txt "$Z/SPEEDFIX.txt"; do
    [ -f "$f" ] || continue
    printf '==== %s ====\n\n' "$(basename "$f")"
    cat "$f"
    printf '\n\n'
  done
} > "$W/res/license.txt"
[ -s "$W/res/license.txt" ] || { echo "no licence texts in $ZIP"; exit 1; }

cat > "$W/distribution.xml" <<XML
<?xml version="1.0" encoding="utf-8"?>
<installer-gui-script minSpecVersion="2">
    <title>Project Dodo for Intel Macs</title>
    <welcome file="welcome.txt" mime-type="text/plain"/>
    <license file="license.txt" mime-type="text/plain"/>
    <options customize="never" require-scripts="false" hostArchitectures="$HOST_ARCH"/>
    <domains enable_anywhere="false" enable_currentUserHome="false" enable_localSystem="true"/>
    <allowed-os-versions>
        <os-version min="$MIN"/>
    </allowed-os-versions>
    <choices-outline>
        <line choice="app"/>
    </choices-outline>
    <choice id="app" visible="false">
        <pkg-ref id="io.github.acnhrecomp.app"/>
    </choice>
    <pkg-ref id="io.github.acnhrecomp.app" version="${VER#v}" onConclusion="none">app.pkg</pkg-ref>
</installer-gui-script>
XML
productbuild --distribution "$W/distribution.xml" --resources "$W/res" --package-path "$W" "$PKG"
rm -rf "${W:?}"
ls -la "$PKG"
