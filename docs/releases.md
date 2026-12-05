# Releases — which one do I download?

Releases are on [GitHub](https://github.com/gamingwithhomie/larp/releases) and mirrored (same files) on [Codeberg](https://codeberg.org/gamingwithhomie/larp/releases).

## Channels

| Channel | Release title looks like | Who it's for |
|---|---|---|
| **Stable** | `vX.Y.Z - Windows (NVIDIA) + Linux/Proton [Stable]` (marked **Latest**) | NVIDIA on Windows, and Linux/Proton (the Linux zips are attached to this same release) |
| **AMD test** | `vX.Y.Z - AMD Radeon [Test]` (marked **Pre-release**) | AMD Radeon on Windows — a different `larp.exe` with AMD heap/RT fixes. **AMD users must use this one, not the Stable `larp.exe`.** |
| **Previous** | the two releases below the current pair | Rollback/bisecting only. **Don't use these for playing.** |
| **Archive** | *(not on the Releases page)* | Older builds (`v1.0.6`–`v1.0.11`, the date-based `Enhanced` builds, the DualSense test build, stock `1c2a608`) were removed from the Releases page to keep it readable. Their **git tags and source remain** in the repo (e.g. tag `v1c2a608-stock-original`, branch `stock-original`) — build from the tag if you ever need one. |

Version numbers are `MAJOR.MINOR.PATCH`: patch = fixes, minor = new features, major = breaking changes.

## Files in each release

| File | Use it when |
|---|---|
| `larp-vX.Y.Z-windows-nvidia-FULL.zip` | NVIDIA, first install — complete ready-to-run `Larp\` folder |
| `larp-vX.Y.Z-windows-nvidia-UPDATE.zip` | NVIDIA, updating an existing `Larp\` folder (replaces `bin\larp.exe`) |
| `larp-vX.Y.Z-linux-proton-FULL.zip` / `-UPDATE.zip` | Same, for Linux/Proton |
| `larp-vX.Y.Z-windows-amd-FULL.zip` / `-UPDATE.zip` | Same, in the **AMD** release |

The FULL zip is the whole package (`configure.cmd`, `series-x.cmd`, `series-s.cmd`, `bin\larp.exe`, `bin\dlss\`, `bin\fsr\`, `bin\D3D12\`, `bin\shader-replace\`). **No separate base/CNF package is needed, and no game files are included** — you supply your own game folder.

## Updating without recompiling shaders

Extract a new FULL zip to a *new* folder, then copy `cache\`, `data\` and `game-dir.txt` from the old folder. Or simply use the UPDATE zip over your existing folder. Starting from an empty `cache\` forces a full shader recompile (slow, once per translator change).

## Verifying a download

Every release lists the SHA-256 of its zips and of `bin\larp.exe` in its notes. In PowerShell: `Get-FileHash .\the-file.zip -Algorithm SHA256`.
