# nmon-n950

[nmon](https://nmon.sourceforge.io/) 16q (Nigel's performance monitor) for
MeeGo Harmattan (Nokia N9/N950): static against musl with its own
ncurses 6.5, terminal descriptions built in (xterm, linux, vt100, screen),
so it needs nothing from the phone.

```sh
sudo dpkg -i nmon-n950_16q-n950.1_armel.deb
nmon            # n = network, d = disks, c = CPU, m = memory, t = processes, q = quit
```

Build: `sh build-nmon.sh && sh build-deb.sh` (musl.cc arm-linux-musleabi
cross toolchain). Two small adaptations for musl, done in the build script:
the unused `#include <fstab.h>` is dropped and glibc's `__STRING()` macro is
defined on the command line. Sources checked by SHA-256 (ncurses tarball's
GNU signature by Thomas E. Dickey verified when added).
