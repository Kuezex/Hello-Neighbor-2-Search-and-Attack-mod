# Hello Neighbor 2 – Search and Attack mod

Source code of a set of Lua mods for **Hello Neighbor 2 Beta** (Steam, Unreal Engine 4.27). The mods run on **UE4SS** (RE-UE4SS, MIT license).

Everything here is plain text you can read: the mods are Lua scripts, and the installer is a small C# program whose full source is in `installer/`.

## What is in this repository

```
Mods/                  the mods, exactly as the installer puts them in the game
  mods.txt             UE4SS mod list (which mods are on)
  EstilingueMod/       slingshot, coins, Ivan's shop, teleporter, sewer tunnels, shortcut list (M)
  ExtintorVoadorMod/   fire extinguisher: normal spray, or fly with LEFT MOUSE + SPACE
  PoliciaMod/          police (car, drones, stars) and hiding in bushes
  GuestHunterMod/      the Guest hunts the player
  HiddenItemsMod/      item finder (F1), item shuffle, removing invisible walls (F8)
  DayNightMod/         day/night cycle and rain
installer/
  Instalador.cs        source of "Instalador Mods HN2.exe" (C#, .NET Framework 4, WinForms)
  Gerar_Instalador.ps1 builds the .exe with the C# compiler that ships with Windows
  Gerar_Instalador.bat runs the .ps1
tools/
  sewer_gen.py         generates Mods/EstilingueMod/boeiros.lua (tunnel geometry) and the boeiro_*.png textures
  sewer_audio.py       synthesizes the sewer ambience (audio/boeiro_ambiente.mp3)
README_PT.txt          the player README (Portuguese), packed inside the installer
```

Each mod's code is in `Mods/<Mod>/Scripts/main.lua`. The other `.lua` files in EstilingueMod are data: 3D models made of quads (`modelo.lua`, `ivan.lua`, `teleporte.lua`) and the tunnel layout (`boeiros.lua`). The `.png` and `.mp3` files are the mod's textures and sounds.

## What the installer does

`Instalador Mods HN2.exe` contains a zip (`Payload.zip`, an embedded resource) with:
- UE4SS (`dwmapi.dll`, `ue4ss/UE4SS.dll`, `UE4SS-settings.ini`, `LICENSE`), taken unchanged from the official RE-UE4SS release;
- the UE4SS default mods;
- the `Mods/` folder of this repository;
- the README.

When run, the installer:
1. finds the game folder through the Steam registry key and `libraryfolders.vdf`. The user can also choose the folder.
2. copies the files into `HelloNeighbor2\Binaries\Win64`. Files it replaces are first saved to a `HN2Mods_backup_<date>` folder.
3. offers an uninstall button. It moves `dwmapi.dll` and the `ue4ss` folder into a `HN2Mods_desinstalado_<date>` folder and deletes nothing.

It does **not** download anything, does not connect to the internet, and does not change the registry. It starts only two processes: itself again with `runas` (only if Windows denies access to the game folder and the user agrees), and Notepad to show the README.

## Building the installer yourself

1. Install UE4SS and copy the `Mods/` folder into `...\Hello Neighbor 2 Beta\HelloNeighbor2\Binaries\Win64\ue4ss\Mods`.
2. Set up this folder layout:
   ```
   <folder>\README.txt                  (README_PT.txt renamed)
   <folder>\fonte\Gerar_Instalador.ps1
   <folder>\fonte\Gerar_Instalador.bat
   <folder>\fonte\Instalador.cs
   ```
3. Run `Gerar_Instalador.bat`. It packs the game's current `ue4ss` mods (skipping logs and save/state files) and compiles `Instalador Mods HN2.exe` with `csc.exe` from .NET Framework 4.

## Credits

- UE4SS: https://github.com/UE4SS-RE/RE-UE4SS (MIT)
- Sounds: see `Mods/DayNightMod/audio/CREDITOS_SONS.txt`.
- The sewer ambience was synthesized by `tools/sewer_audio.py`.
- The tunnel textures are the game's own, loaded at runtime. They are not included here.
