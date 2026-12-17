#!/bin/sh
# nmon-n950: nmon 16q (Nigel's performance monitor) for Harmattan (N9/N950),
# static against musl with its own ncurses 6.5.
#
#   sh build-nmon.sh     # -> out/nmon (static ARMv7 soft-float, non-PIE)
#
# ncurses carries the terminal descriptions it needs built in (fallbacks:
# xterm, xterm-256color, linux, vt100, screen), so nothing depends on the
# phone's terminfo database. The N9 terminal reports TERM=xterm.
set -e
cd "$(dirname "$0")"
WURZEL=$(pwd)
MUSL=${MUSL:-/tmp/rust/arm-linux-musleabi-cross}
export PATH=$MUSL/bin:$PATH
CROSS=arm-linux-musleabi
CFL="-Os -fno-pie -march=armv7-a -mfloat-abi=soft -ffunction-sections -fdata-sections"

sha256sum -c - <<EOF
136d91bc269a9a5785e5f9e980bc76ab57428f604ce3e5a5a90cebc767971cc6  src/ncurses-6.5.tar.gz
1b78a81672c19291b3d11a6e319dd9b23a022a262dba1efcea008d6df51aca51  src/lmon16q.c
EOF

B=$WURZEL/work
rm -rf "$B" && mkdir -p "$B/prefix" out
cd "$B"
tar xzf "$WURZEL/src/ncurses-6.5.tar.gz"
cd ncurses-6.5
# fallbacks need the build machine's tic/infocmp and its terminfo entries
CC=$CROSS-gcc AR=$CROSS-ar RANLIB=$CROSS-ranlib CFLAGS="$CFL" \
    ./configure --host=$CROSS --prefix="$B/prefix" \
    --without-shared --without-debug --without-cxx --without-cxx-binding \
    --without-ada --without-manpages --without-progs --without-tests \
    --disable-database --with-fallbacks=xterm,xterm-256color,linux,vt100,screen \
    --enable-widec=no --disable-widec --without-gpm --enable-termcap=no \
    > "$B/ncurses-configure.log" 2>&1
make -j"$(nproc)" libs > "$B/ncurses-make.log" 2>&1
make install.libs install.includes > "$B/ncurses-install.log" 2>&1

cd "$B"
cp "$WURZEL/src/lmon16q.c" lmon.c
# musl has no fstab.h (nmon includes it but uses nothing from it) and no
# glibc __STRING() macro (defined on the command line below)
sed -i "/#include <fstab.h>/d" lmon.c
$CROSS-gcc $CFL -D ARM -D"__STRING(x)=#x" -I"$B/prefix/include" -I"$B/prefix/include/ncurses" \
    -static -no-pie -Wl,--gc-sections -o nmon lmon.c \
    -L"$B/prefix/lib" -lncurses -lm > "$B/nmon-build.log" 2>&1 || { cat "$B/nmon-build.log"; exit 1; }
$CROSS-strip -o "$WURZEL/out/nmon" nmon
file "$WURZEL/out/nmon"
echo "== $WURZEL/out/nmon ($(stat -c %s "$WURZEL/out/nmon") B)"
