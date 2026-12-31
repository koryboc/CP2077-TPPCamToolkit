# Third-Person Vehicle Camera Tool

A Cyber Engine Tweaks mod for **Cyberpunk 2077** that provides complete control over the third-person vehicle camera.
It allows you to view, edit, generate, test, and save camera presets for **every vehicle** in the game — vanilla or modded.

This tool is for players who want consistent, accurate, fully customizable camera behavior, and it also fixes mismatched or broken camera settings that hurt immersion. The result: identical, reliable behavior across every vehicle.

> [!IMPORTANT]
> **Custom preset development has ended.** New vehicle mods are now released at a pace no single person can keep up with, sometimes as many as 40 new vehicles on a single day, and every preset is made by hand. Existing custom presets move to a separate optional file that can be installed in addition to the mod, but no new ones will be added. Vanilla vehicles will still receive presets when new ones arrive.
>
> 📋 **[Full list of all included presets](PRESETS.md)**
>
> Any vehicle not on that list can be tuned by yourself with **Creator Mode**. Creating a good preset only takes a few minutes per vehicle. If there's interest, a tutorial on creating the perfect preset, or even a guide built right into the mod, can follow.

---

## ✨ Features

- Full TPP camera offset editing
- Hundreds of third-person camera settings
- Hundreds of pre-made presets covering thousands of vehicle variants ([full list](PRESETS.md))
- Creator Mode with extensive debug levels
- On-screen ruler and adjustable UI options
- Preset Explorer with search filters
- Usage statistics for each preset
- Toast notifications and detailed logging
- Compatible with game version **2.21+** and CET **1.35+**

---

## 📦 Installation

1. Install **Cyber Engine Tweaks** (CET)
2. Extract the `ThirdPersonVehicleCameraTool` folder into:
   ```
   Cyberpunk 2077/bin/x64/plugins/cyber_engine_tweaks/mods/
   ```
3. Start the game once so CET registers the mod

Creator Mode and UI options appear inside the CET overlay.

---

## 🎮 Usage Overview

### Creator Mode
Enables preset creation, live testing, debug overlays, a distance ruler, and extended technical output.

Debug levels range from:
- Disabled → performance mode
- Basic → console output
- Overlay → persistent UI
- Ruler → on-screen x-axis guide
- Alert → in-game popup notifications
- Full → all debug features enabled

### Preset Editor
- Edit camera angles, offsets, distances
- Apply changes live (no save) for quick testing
- Save persistent presets
- Rename presets for cross-vehicle use
- Restore default presets easily
- View live token hashes for change detection

### Preset Explorer
- Browse all preset files
- Filter installed, modded, unused, active, vanilla
- View usage history to quickly identify unnecessary mods
- Delete obsolete presets or mods

### Global Settings
Affects all vehicles:
- Adjust field of view
- Disable auto-centering
- Zoom
- Override default camera behavior
- Fine-tune advanced raw parameters

Some settings require you to exit and re-enter the vehicle (third-person game limitation).

---

## 📁 File Structure

The mod uses the following structure:

```
/mods/ThirdPersonVehicleCameraTool/
    init.lua         → main logic, editor, presets, UI
    text.lua         → all UI/tooltip/label strings
    api.lua          → IntelliSense definitions (no runtime code)
    defaults/        → untouched vanilla preset templates
    presets/         → custom vehicle presets (separate optional file)
    presets-vanilla/ → vanilla vehicle presets
```

---

## ✔ Requirements

- [Cyberpunk 2077](https://www.gog.com/de/game/cyberpunk_2077) **2.21 or higher**
- [Cyber Engine Tweaks](https://github.com/maximegmd/CyberEngineTweaks) **1.35 or higher**
- [Native Settings UI](https://github.com/justarandomguyintheinternet/CP77_nativeSettings) (optional – for additional UI integration)
- [Codeware](https://github.com/psiberx/cp2077-codeware) (optional – for extended functionality)
- [FovControl](https://github.com/koryboc/CP2077-FovControl) (optional – for extended functionality)

---

## 💬 Support

Bug reports are only accepted when:
- game version is 2.21+
- CET version is 1.35+
- all **required** dependencies are installed
- this mod is updated to the latest version

Requests for new custom vehicle presets are no longer accepted. If a **vanilla** vehicle is missing a preset, enable **Creator Mode** and provide a screenshot with the CET Creator overlay.
