# MEOWPC X VIctory for Intel Arc A750 / A580

**For Intel Arc A750 / A580 (8 GB).** An Xbox Series X|S compatibility layer for Windows, set up for **Intel Arc 8 GB cards**. It is a build of
[MRSEEO/VIctory-Intel-Arc](https://github.com/MRSEEO/VIctory-Intel-Arc) with one extra fix (mesh rest) that stops
the Arc from hanging (`DXGI_ERROR_DEVICE_HUNG`, 0x887A0006) about two minutes into the world.

**No game files are included. You need your own dump of a game you own.**

## Screenshots

Running on an Arc A750 with this release (opening of the game, Series S profile, XeSS Performance):

| | |
|:-:|:-:|
| ![Prison yard at sunset](docs/screenshots/01-prison-yard.jpg) | ![Cell block](docs/screenshots/02-cell-block.jpg) |
| ![Character in the cell block](docs/screenshots/03-character.jpg) | ![Prison guard at the door](docs/screenshots/04-prison-guard.jpg) |

The orange light spots on some walls are a known rendering glitch of the layer on Arc.

## Download

Get the zip from **[Releases](../../releases/latest)**. No compiling needed.

## How to use

1. Unzip it to a folder with no spaces in the path if you can, for example `C:\VIctory-Arc`.
2. Double-click **`SETUP.cmd`**. It downloads the Microsoft and Intel DLLs from their official sites
   (Agility SDK 1.620.2, DXC 1.9, XeSS 2.1.1) and checks each one's SHA-256.
3. Drag your `game_scarlett_master.exe` onto **`PREBUILD.cmd`**. This builds every shader ahead of time and takes about
   20 minutes. Only needed once, and again after an update.
4. Double-click **`PLAY.cmd`**. The game path is remembered in `game-path.txt`.

Tips:
- Set the Windows power plan to **High performance**. On the test PC that alone went from 3-5 to 6-9 fps.
- Close Discord, browsers and overlays. The game is limited by the CPU.
- Use the latest Intel Arc driver.

## What to expect

Tested on an Arc A750 8 GB, Ryzen 7 5700X, 32 GB RAM and Windows 11:
- No hang for 15+ minutes (before the fix: device hung at about 2 minutes).
- **6-9 fps in the world.** It runs, but it is not smooth: the layer's CPU work is the limit, not the GPU.
- Series S profile, XeSS Performance (540p to 1080p), no ray tracing.

Known not to work: XeSS frame generation (`VICTORY_XESS_FG=1` crashes at start).

## Details

- [ARC_A750_NOTES.md](ARC_A750_NOTES.md): what the fix does and what was tried.
- [README-upstream.md](README-upstream.md): the base fork's full documentation.

Build from source: `cargo build --release -p victory --features xess`, then run `SETUP.cmd` and use the
launchers as above.

## License and credits

GPL-3.0, like the projects it comes from: VIctory by Marvisak and its contributors,
[MRSEEO/VIctory-Intel-Arc](https://github.com/MRSEEO/VIctory-Intel-Arc), and the mesh-rest fix from PR #546 of
trustno1-coder/VIctory-NVIDIA. Not affiliated with Microsoft, Intel or any game publisher.
