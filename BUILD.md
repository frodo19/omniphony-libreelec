# How the archive is built

`build.sh` does all of this; the steps are written out here so that each one can be checked.

## Sources

| What | Where | Commit |
|---|---|---|
| Omniphony engine and PCM bridge | https://github.com/mgth/Omniphony | `c155c5e6914a7e4a99e27d37930891b8ab250c76` (2026-10-31, "test(binaural): drop a needless range loop in the reflection clearance helper") |
| Dolby and DTS decoder bridges | https://github.com/harletty/harletty-bridge (commit of the v-lix fork, see below) | `434420c0e2bd31d1bd230305fa21513b6ea35c78` ("fix(bridge): report a DTS:X extension that never decodes") |
| `omniphony-helper.c` | `helper/` here; from the CoreELEC project's `omniphony-helper` package (`projects/Amlogic-ce/packages/multimedia/omniphony-helper/sources/`), taken from the `coreelec-21` branch of https://github.com/pannal/coreelec at `02174fa73c19b9985acafd42e1d94ffcdd355bd5` | unmodified |

**Where the harletty-bridge commit lives:** `434420c` is not on any branch of harletty/harletty-bridge. GitHub shows it
(https://github.com/harletty/harletty-bridge/commit/434420c0e2bd31d1bd230305fa21513b6ea35c78) with the note that it
belongs to a fork outside the repository. It is by v-lix (author date 2026-09-23, committed 2026-11-15), the fork whose
bridges use `bridge_api` 0.7. harletty/harletty-bridge `main` has since moved on (bridge crates 0.10.0, Omniphony v0.7.0
pin, `bridge_api` 0.6.0) and is licensed GPL-3.0-or-later as a repository; the text of its `binary-bridge.txt` is kept in
`licenses/harletty-bridge-main-binary-bridge.txt`. The libraries here are GPL-3.0-or-later in both cases.

harletty-bridge builds against an Omniphony checkout next to it (`../Omniphony`). Its `.omniphony-ref` names another
Omniphony commit (`55af2c57d6092f72478c4a8f36350bb71703185e`); the build here uses the commit above instead, whose
`bridge_api` is 0.7.0, the version the bridges require. The libraries record the commit they were built against; the
one in `libharletty_dolby_bridge.so` is `c155c5e…`, so a host built from the same commit loads them.

## Environment

Ubuntu 24.04 x86_64, gcc 13.3.0, rustc and cargo 1.97.0 (stable), with `build-essential`, `cmake`, `clang` and `git`
installed. Omniphony needs Rust 1.89 or later. The engine library and the bridges link only libc, libm and libgcc_s, so
no audio libraries (ALSA, PipeWire) are needed to build them. The minimal package list was not worked out.

The result needs glibc 2.38 or newer at run time.

## Steps

```
git clone https://github.com/mgth/Omniphony
git -C Omniphony checkout c155c5e6914a7e4a99e27d37930891b8ab250c76
git clone https://github.com/harletty/harletty-bridge
git -C harletty-bridge checkout 434420c0e2bd31d1bd230305fa21513b6ea35c78

# the engine library (liborender.so) and the PCM bridge (libpcm_bridge.so)
(cd Omniphony/omniphony-renderer && cargo build --release -p orender_ffi -p pcm_bridge)

# the two decoder bridges
(cd harletty-bridge && cargo build --release -p harletty-dolby-bridge -p harletty-dts-bridge)

# the helper
gcc -O2 -I Omniphony/omniphony-renderer/orender_ffi/include -o omniphony-helper helper/omniphony-helper.c -ldl
```

Then `strip` every binary and put them in one folder as the table in the README shows; `liborender.so` is a symlink to
`liborender.so.0` (the library's soname). The helper does not use Omniphony's own `orender` command-line program: on
Linux that depends on PipeWire, which a LibreELEC image does not have. The helper talks to the library's C interface
and loads it at run time (`dlopen`) from the folder it is started in.

## What was checked

On the machine the release was made on, running `build.sh` again (the sources already there, nothing to compile)
gave an archive whose five binaries are byte-identical to the released ones. A clean build elsewhere compiles the
same sources with the same commands, but is not byte-identical, because the Rust build records the build folder's
path in the libraries.
