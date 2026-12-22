Omniphony engine for LibreELEC x86_64, for the Spatial Vision add-on.

**Download:** `omniphony-x86_64-libreelec.tar.gz`. Unpack in `/storage`:

```
cd /storage && tar xzf omniphony-x86_64-libreelec.tar.gz
ls -l /storage/omniphony/omniphony-helper
```

**What it is:** the Omniphony engine (mgth/Omniphony `c155c5e`), the Dolby and DTS decoder bridges (harletty-bridge
`434420c`, a commit of the v-lix fork) and the small `omniphony-helper` process that Spatial Vision starts, all 64-bit, built for LibreELEC on x86_64.
Needs glibc 2.38 or newer.

**Source and licences:** GPL-3.0-or-later (the bridges, as built, are a combined work with Omniphony; see `licenses/`).
Exact commits and the build steps are in `BUILD.md`; `build.sh` rebuilds the archive. The helper's source is
`helper/omniphony-helper.c`.

**Checksum (SHA-256):** see `SHA256SUMS`.

Unofficial build; tested only on a LibreELEC x86 build on a CB1 box.
