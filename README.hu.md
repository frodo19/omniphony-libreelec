# Omniphony engine LibreELEC-re (x86_64)

Az [Omniphony](https://github.com/mgth/Omniphony) térhangzó-motor és a
[harletty-bridge](https://github.com/harletty/harletty-bridge) dekóderek 64 bites, kész binárisai **LibreELEC x86_64**-re.
A Spatial Vision addon (`service.spatialvision`) objektumnézetéhez kellenek LibreELEC-en.

> glibc 2.38 vagy újabb kell hozzá (Ubuntu 24.04-en készült), ez minden jelenlegi LibreELEC-ben megvan.

> Nem hivatalos fordítás, az Omniphony, a harletty-bridge, a Spatial Vision és a LibreELEC szerzői nem készítették és
> nem támogatják. Csak LibreELEC x86 CB1 buildén lett kipróbálva.

## Telepítés

1. Másold az `omniphony-x86_64-libreelec.tar.gz` fájlt a `/storage` mappába (például WinSCP-vel).
2. A WinSCP terminálban:

   ```
   cd /storage && tar xzf omniphony-x86_64-libreelec.tar.gz
   ls -l /storage/omniphony/omniphony-helper
   ```

   A második parancsnak ki kell írnia egy sort.
3. Telepítsd a Spatial Vision addont, és indítsd újra a Kodit.

Frissítéskor ugyanígy csomagold ki az újabb tar-t, az felülírja a régi fájlokat. Eltávolításhoz töröld a
`/storage/omniphony` mappát. Az ellenőrző összeg a `SHA256SUMS` fájlban van.

A forráskód, a verziók és a fordítás leírása: [README.md](README.md), [BUILD.md](BUILD.md).
