# Omniphony engine for LibreELEC (x86_64)

Ready-to-use 64-bit binaries of the [Omniphony](https://github.com/mgth/Omniphony) spatial audio engine and its
[harletty-bridge](https://github.com/harletty/harletty-bridge) decoders, built for **LibreELEC on x86_64**.

They are what the **Spatial Vision** add-on (`service.spatialvision`, by xNestya, with the LibreELEC changes from
[frodo19/spatialvision](https://github.com/frodo19/spatialvision)) needs to show the object viewer on LibreELEC.
On CoreELEC the add-on brings its own engine; on LibreELEC there is none, so this is it.

> Needs glibc 2.38 or newer (built on Ubuntu 24.04), which every current LibreELEC has.

> Unofficial build. It is not made, tested or supported by the authors of Omniphony, harletty-bridge, Spatial Vision
> or LibreELEC. It was built and tested on a LibreELEC x86 build running on a CB1 box only.

## What is in the archive

`omniphony-x86_64-libreelec.tar.gz` (see Releases) unpacks to one folder, `omniphony/`:

| File | What it is | Built from |
|---|---|---|
| `omniphony-helper` | small process that Spatial Vision starts: it loads the engine and exchanges audio over stdin/stdout | `helper/omniphony-helper.c` in this repository |
| `liborender.so.0` (+ `liborender.so`) | the Omniphony engine | mgth/Omniphony `omniphony-renderer`, package `orender_ffi` |
| `libpcm_bridge.so` | decoder bridge for plain PCM | mgth/Omniphony, package `pcm_bridge` |
| `libharletty_dolby_bridge.so` | Dolby TrueHD / Dolby Digital (Plus) decoder bridge, with Atmos objects | harletty-bridge, package `harletty-dolby-bridge` |
| `libharletty_dts_bridge.so` | DTS / DTS-HD / DTS:X decoder bridge | harletty-bridge, package `harletty-dts-bridge` |
| `SOURCE.txt`, `LICENSE*` | where the source is, and the licences | |

The exact source versions are in [BUILD.md](BUILD.md). `./build.sh` rebuilds the archive from those sources. The
binaries are built from exactly those commits with exactly those commands, but a rebuild in another folder is not
byte-identical (the Rust build records file paths); the download's checksum is in `SHA256SUMS`.

## Installing

1. Copy `omniphony-x86_64-libreelec.tar.gz` to `/storage` on the LibreELEC box (for example with WinSCP).
2. In a terminal on the box (WinSCP's terminal, or SSH):

   ```
   cd /storage && tar xzf omniphony-x86_64-libreelec.tar.gz
   ls -l /storage/omniphony/omniphony-helper
   ```

   The second command must print one line. The add-on looks for the engine in `/storage/omniphony`.
3. Install the Spatial Vision add-on and restart Kodi.

To update, unpack a newer archive the same way: it replaces the files in `/storage/omniphony`. To remove, delete the
`/storage/omniphony` folder.

Check the download against `SHA256SUMS` if you like:

```
cd /storage && sha256sum omniphony-x86_64-libreelec.tar.gz
```

Hungarian instructions: [README.hu.md](README.hu.md).

## Licences

- Omniphony: GPL-3.0-or-later.
- harletty-bridge decoder bridges, as built here: GPL-3.0-or-later (they link Omniphony code). The crates they are made
  of are mostly Apache-2.0; the DTS bridge also contains the LGPL-2.1-or-later `dca` crate; libopus is BSD-3-Clause. See
  `licenses/binary-bridge.txt` and the other files in `licenses/`.
- `helper/omniphony-helper.c`: GPL-2.0-or-later (from the CoreELEC project's `omniphony-helper` package).
- The rest of this repository (scripts and documents): GPL-3.0-or-later, see `LICENSE`.

The harletty-bridge commit used is from the v-lix fork (not on a branch of harletty/harletty-bridge itself; details in
`BUILD.md`). The complete corresponding source of the binaries is the set of upstream commits listed in `BUILD.md`, plus
`helper/omniphony-helper.c` here.
