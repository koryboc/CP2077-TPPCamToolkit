# Third-Person Vehicle Camera Tool (CET)

Adjusts the third-person vehicle camera in Cyberpunk 2077. Many vehicles, including vanilla ones, come with camera distances that don't match their size. The mod fixes them with presets and lets you create, test and save your own for any vehicle. Written in Lua for [Cyber Engine Tweaks](https://github.com/maximegmd/CyberEngineTweaks).

---

## Presets

Custom preset development has ended. New vehicle mods are now released at a pace no single person can keep up with, sometimes as many as 40 new vehicles on a single day, and every preset is made by hand. The existing custom presets move to a separate optional file that can be installed in addition to the mod, but no new ones will be added. Vanilla vehicles still receive presets when new ones arrive.

The [preset list](PRESETS.md) shows which vehicle mods and vanilla vehicles are covered and which preset files belong to them.

Any vehicle not on that list can be tuned with **Creator Mode**. A good preset only takes a few minutes per vehicle. If there is interest, a tutorial on creating the perfect preset, or a guide built right into the mod, can follow.

## Features

- Every camera level (close, medium, far) can be adjusted per vehicle: angle, offsets and distance.
- Hundreds of presets are included, covering thousands of vehicle variants.
- Presets are found by vehicle name, appearance name and camera ID, so one preset can cover a whole family of variants.
- Global settings apply to all vehicles, such as field of view, zoom, auto-centering and the raw camera parameters of the game.
- Vanilla vehicles with unusual camera settings are corrected as well, which can be turned off.
- Creator Mode adds the preset editor, live testing, an on-screen ruler and detailed debug output.
- The Preset Explorer lists every preset file with filters and usage statistics.

## Usage

Open the CET overlay. The mod window shows the active preset of the mounted vehicle and gives access to the global settings and the Preset Explorer.

Camera changes only take effect after exiting and re-entering the vehicle, because the game reads the camera values when you get in.

### Creator Mode

Creator Mode is a slider in the mod window. Each level includes the ones before it.

| Level | Adds |
| --- | --- |
| Disabled | Nothing, best performance. |
| Basic | Output in the CET console. |
| Overlay | Keeps the mod window visible while the CET overlay is closed. |
| Ruler | An on-screen ruler at the bottom of the screen for aligning camera distances. |
| Alert | Pop-up notifications in game. |
| Full | Extended technical output. |

### Preset Editor

- Edit angle, offsets and distance of each camera level.
- Apply changes for quick testing without saving them.
- Save presets as files, rename them to cover other vehicles, or restore the defaults.

### Preset Explorer

- Browse all preset files and filter by installed, modded, unused, active or vanilla.
- The usage history shows which presets, and therefore which vehicle mods, have not been used for a long time.
- Presets of vehicle mods that are no longer installed can be deleted.

### Global Settings

| Setting | Effect |
| --- | --- |
| Field Of View | Vertical field of view of the vehicle camera. |
| Zoom | Camera zoom. Requires [Codeware](https://github.com/psiberx/cp2077-codeware). |
| Disable Auto-Centering | Stops the camera from centering behind the vehicle. |
| Disable Vanilla Presets | Leaves the cameras of vanilla vehicles unchanged. |
| Closer Bikes | Moves the camera closer to motorcycles that have a preset. |
| Object Auto-Hide | Hides nearby geometry that blocks the view. Can hide bridges too early at a very high field of view. |
| Advanced | Direct access to all raw global camera parameters. |

With [Native Settings UI](https://github.com/justarandomguyintheinternet/CP77_nativeSettings) installed, the global settings are also available in the game's settings menu.

## Requirements

- Cyberpunk 2077 2.21 or newer
- [Cyber Engine Tweaks](https://github.com/maximegmd/CyberEngineTweaks) 1.35 or newer

Optional

- [Codeware](https://github.com/psiberx/cp2077-codeware) for live field of view changes and the zoom setting
- [Native Settings UI](https://github.com/justarandomguyintheinternet/CP77_nativeSettings) for the settings in the game menu
- [FovControl](https://github.com/koryboc/CP2077-FovControl) to show and set the field of view with the same values as the game's graphics settings, instead of the internal values

## Installation

1. Install all requirements listed above.
2. Extract the `bin` folder of the main file into your game directory.
3. Optionally extract the custom presets file and the crowd lookup addon the same way.
4. Launch the game once, so CET registers the mod.

| File | Content |
| --- | --- |
| Main file | The mod with all vanilla presets. |
| Main file without presets | The mod without any presets, for creating your own. |
| Custom presets | All presets for vehicle mods. |
| Crowd lookup addon | Makes crowd vehicles that ArchiveXL mods turned into player vehicles count as vanilla. |

## Building

The repository holds the complete mod. Lua needs no compiling, so building only assembles the release files and minifies the main scripts.

### Mod files

| File or folder | Content |
| --- | --- |
| `init.lua` | Main logic, editor, preset handling and UI. |
| `text.lua` | All UI, tooltip and log texts. |
| `api.lua` | IntelliSense definitions, no runtime code. |
| `defaults/` | Untouched vanilla camera presets. |
| `presets/` | Presets for vehicle mods. |
| `presets-vanilla/` | Presets for vanilla vehicles. |
| `addons/` | Optional addons, such as the crowd lookup, which makes crowd vehicles that ArchiveXL mods turned into player vehicles count as vanilla. |

### Prerequisites

1. Bash, rsync and, for archives, 7-Zip (`7z`).
2. The VS Code extension [Lua Minify](https://github.com/informagico/vscode-lua-minify), which ships the `luamin` package. The script looks for it in both VS Code and VS Code OSS.
3. Node.js. Without it, the script runs luamin with the Electron that comes with VS Code.

Prerequisites 2 and 3 are only needed for releases that are minified.

### Building the releases

Run the script from anywhere. All paths are resolved relative to the repository.

```
./build.sh all
./build.sh main-release custom-presets
./build.sh 1 2 --archive
```

Each release is written to `build/<release>/` with the same folder structure as `src/`. An existing release folder is replaced.

| Release | Number | Content |
| --- | --- | --- |
| `source-code-release` | 0 | Everything in `src/`. |
| `main-release` | 1 | Everything except `api.lua`, `addons/` and the preset files in `presets/`. The `presets/` folders and their marker files are kept. |
| `main-no-presets` | 2 | Like `main-release`, but also without the preset files in `presets-vanilla/`. |
| `custom-presets` | 3 | Only `presets/` with all its content. |
| `addon-crowd-lookup` | 4 | Only `addons/` with `crowd_lookup.lua` and its marker file. |

`all` builds every release. `--archive` packs each release into `build/TPVCT_<release>_<YYYY-MM-DD_HH-MM>.7z` and removes the release folders, so that only the archives remain. `./build.sh --help` lists all options.

Files the game writes into the mod folder at runtime, such as `db.sqlite3` and log files, are never included.

### Minifying

`init.lua` and `text.lua` in both main releases and `crowd_lookup.lua` in the addon are minified with luamin. The source code release stays unchanged.

I know the gain is negligible. CET loads the scripts once when the game starts, and a few kilobytes less make no noticeable difference in loading time or memory. I do it anyway, because I prefer to ship small files, and the readable code is right here in the repository.

The global aliases at the top of `init.lua` (`format, rep, concat, ...`) are renamed as well but must stay global, because CET refuses to load a file with too many locals. The script makes this assignment local for luamin and removes the `local` again afterwards. It stops with an error if the assignment is not the first one of its kind in `init.lua`.

### Testing in game

Copy or link the contents of `src` into the game directory, so that `src/bin` merges with the game's `bin` folder. Reload the mods in the CET overlay after changing a script. Errors are shown in the CET console and in `ThirdPersonVehicleCameraTool.log` in the mod folder.

## Troubleshooting

Bug reports are only accepted with game version 2.21 or newer, CET 1.35 or newer, the latest version of this mod and all required mods installed.

When reporting an issue, please include the following.

- Game version, CET version and mod version.
- The vehicle and what happened. A screenshot with Creator Mode set to Overlay or higher helps a lot.
- The log file `ThirdPersonVehicleCameraTool.log` from the mod folder.

Requests for new presets for vehicle mods are no longer accepted. If a vanilla vehicle is missing a preset, a screenshot with the Creator Mode overlay is enough.

## Notes

- Many vehicle mods reuse the camera of a vanilla vehicle, so they are already covered by a vanilla preset and not listed separately.
- After game updates, CET sometimes only knows the hashes of vehicle records instead of their names. The mod then matches vehicles by their appearance names, which covers most, but not all vehicle mods until CET is updated.
- Presets are plain Lua files in `presets/` and `presets-vanilla/` and can be shared with others.
