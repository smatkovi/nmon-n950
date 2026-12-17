#!/bin/sh
# Packs out/nmon as nmon-n950_<version>_armel.deb (/opt/nmon-n950/nmon,
# /usr/bin/nmon -> it).   sh build-nmon.sh && sh build-deb.sh
set -e
cd "$(dirname "$0")"
VERSION=${1:-16q-n950.1}
S=out/stage
rm -rf "$S"
mkdir -p "$S/opt/nmon-n950" "$S/usr/bin" "$S/DEBIAN"
cp out/nmon "$S/opt/nmon-n950/nmon"
chmod 755 "$S/opt/nmon-n950/nmon"
ln -s /opt/nmon-n950/nmon "$S/usr/bin/nmon"
sed "s/@VERSION@/$VERSION/" packaging/control > "$S/DEBIAN/control"
python3 tools-mkdeb.py "$S" "out/nmon-n950_${VERSION}_armel.deb"
