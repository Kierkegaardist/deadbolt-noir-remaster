# DEADBOLT: Noir Remaster

<p align="center">
  <img src="screenshots/cover.png" width="320" alt="DEADBOLT: Noir Remaster">
</p>

A visual mod for **DEADBOLT**.

Download: [Latest Release](https://github.com/Kierkegaardist/deadbolt-noir-remaster/releases/latest) | Support: [Ko-fi](https://ko-fi.com/kierkegaardist)

## Before / After

![Chapter 1 Warehouse — Original vs Noir Remaster](screenshots/split_02_ch1_warehouse.png)
![Chapter 3 Harbor — Original vs Noir Remaster](screenshots/split_04_ch3_harbor.png)

| Chapter 2 Club — Original vs Remaster | The Apartment — Original vs Remaster |
| :---: | :---: |
| ![Chapter 2 Split](screenshots/split_03_ch2_club.png) | ![Apartment Split](screenshots/split_01_apartment.png) |

| Sin City Noir Preset | Settings Menu (`F10`) |
| :---: | :---: |
| ![Sin City Preset](screenshots/shot_06_sin_city.png) | ![F10 Config Menu](screenshots/shot_04_config_menu.png) |

## Install

Download and unzip `DEADBOLT_Noir_Remaster_v1.0.zip`. It only contains a binary patch against your own Steam copy of DEADBOLT.

**Windows**
1. Double-click `Install_Noir_Remaster.bat`. It finds your Steam DEADBOLT folder, saves a backup (`data.win.vanilla.bak`), applies the patch, and checks the SHA256 hash. If Steam is in a custom location, drag and drop your `DEADBOLT` folder or `data.win` onto `Install_Noir_Remaster.bat`.
2. Double-click `Uninstall_Noir_Remaster.bat` to restore the original `data.win` (or use Steam's Verify Integrity of Game Files).

**Linux / Steam Deck / macOS**
```sh
python3 install_remaster.py
# Or pass a path:
python3 install_remaster.py "/path/to/DEADBOLT/data.win"
# Restore vanilla:
python3 install_remaster.py --uninstall "/path/to/DEADBOLT/data.win"
```

## Controls

- `F9` — Toggle mod on/off
- `F10` — Open settings menu (quality preset, color preset, individual toggles/sliders, FPS counter; saved to `remaster.ini`)
- `F8` — Split-screen before/after comparison (hold `F8` + move mouse, or press `[` / `]`)

## What's In It

- **Shaders:** multi-light surface relief and 2D bounce lighting, sprite/wallpaper relief, harbor water reflections and heat shimmer, and Sin City monochrome (red kept).
- **Lighting & Shadows:** raycasted lamp cones blocked by walls and closed doors, cast shadows for the player and enemies, swinging ceiling lamps and cables, parallax skyline.
- **Per-Chapter Atmosphere:** Ch.1 searchlights, skyline neon, siren glow, manhole steam; Ch.2 club lights and haze; Ch.3 lighthouse and harbor fog; Apartment fireplace embers and window rain shadows.
- **Combat & World VFX:** shot-out bulb sparks and wire arcs, directional shattered window glass, weapon-classed bullet tracers and wall ricochet sparks, muzzle flashes, barrel smoke, melee/scythe slash arcs, enemy aim glints, blood drips and floor pools, brass glints, cold breath, and vent smoke.
- **Color:** per-chapter grading plus 4 presets (Noir Remaster, Neon Overdrive, Sin City Noir, Gritty 35mm), bloom, vignette and grain.

## Building From Source

Requires a copy of vanilla `data.win` placed at `vanilla/data.win` and [UndertaleModTool CLI](https://github.com/UnderminersTeam/UndertaleModTool).

```sh
# Build build/remaster_data.win
UMT_CLI=/path/to/UndertaleModCli.exe ./build_remaster.sh

# Build and copy straight to Steam
UMT_CLI=/path/to/UndertaleModCli.exe ./build_remaster.sh --deploy

# Build the release zip (dist/DEADBOLT_Noir_Remaster_v1.0.zip)
python3 tools/package_remaster.py
```
