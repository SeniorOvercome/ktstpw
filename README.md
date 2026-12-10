> 🚀 **free trading signals — daily picks** — [start here](https://194-242-56-10.sslip.io/m/gh)

# ios-cli-tools

iOS-compatible shell and CLI utility binaries (`bash`, `sh`, `ls`, `pwd`, `cat`, etc.).

## Quickstart

```
tar xf prebuilt.tar.gz
```

This extracts a precompiled sysroot into the `sysroot` directory.

Alternatively, use `compile.sh` to build from scratch (see below).

## What this does

This is a minimal, bare-bones iOS userspace environment that depends only on `libSystem.B.dylib`, which makes it useful for running from a ramdisk (no dyld shared cache required).

- Prebuilt tools are included in `prebuilt.tar.gz`.
- `compile.sh` builds `bash`, `dash`, and `coreutils` for iOS, producing the same files that are already in `prebuilt.tar.gz`.
- Both `bash` (in `/bin/bash`) and `dash` (in `/bin/sh`) are provided.
- `bash` and `printf` both require `libiconv.2.dylib` in addition to `libSystem`.

## Build it yourself

Requirements:
- Mac + Xcode with iOS SDK (osxcross not tested)
- GNU Autotools (`autoconf` + `automake`)
- `wget`
- `git`

1. `brew install autoconf automake wget`
2. `./compile.sh`
3. Files will be in `${PWD}/sysroot`

Both the `bash` and `dash` shells are provided in `/bin/bash` and `/bin/sh`, respectively.

## `prebuilt.tar.gz` Build Environment

macOS 26.6.2 (25G83) virtual machine with Xcode 26.5 (17F42).

---

### 📡 Follow

free trading signals — daily picks → https://194-242-56-10.sslip.io/m/gh
