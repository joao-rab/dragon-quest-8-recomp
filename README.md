# Dragon Quest VIII: Journey of the Cursed King · Native PC Kit

<a href="https://recomplauncher.com"><picture><source media="(prefers-color-scheme: dark)" srcset="https://recomplauncher.com/assets/press/launcher/badge-light.svg"><img alt="Get it on RecompLauncher" src="https://recomplauncher.com/assets/press/launcher/badge-dark.svg" height="48"></picture></a>
[![Ko-fi](https://img.shields.io/badge/Ko--fi-Support%20me-FF5E5B?style=for-the-badge&logo=ko-fi&logoColor=white)](https://ko-fi.com/joaorab)

> **AI disclosure** — This kit was developed with the help of artificial intelligence (AI).

Build a native Windows or Linux version of *Dragon Quest VIII: Journey of the Cursed King* from your own Nintendo 3DS copy. The game's ARM code is recompiled to C by [3dsrecomp](https://github.com/fearkov/3dsrecomp) and compiled on your PC. [Zakuro](https://github.com/fearkov/zakuro) runs it with its own kernel, services, GPU and sound. This kit targets the **USA (`000400000018F100`) and European (`000400000018F200`) releases, without updates**, and runs it at 30, 60, 90 or 120 frames a second at the game's own speed, with code built into the kit. The kit contains no game code or data.

[Requirements](#requirements) · [Installing](#installing) · [RecompLauncher](#recomplauncher) · [Linux](#linux-x86-64) · [Install folder](#the-install-folder) · [Frame rate](#frame-rate) · [Shortcuts](#shortcuts) · [Controls](#controls) · [Fast forward](#fast-forward) · [Textures](#textures) · [Cheats](#cheats) · [Saves and save states](#saves-and-save-states) · [Command line](#command-line) · [Building](#building-from-source) · [Credits](#credits)

## Requirements

| Item | What you need |
| --- | --- |
| System | Windows 10 or 11 x64, or [Linux x86-64](#linux-x86-64) |
| GPU | A Vulkan-capable GPU with current drivers. Custom textures need the 3D drawn on the GPU. |
| Game | Your own **decrypted** copy (`.cci`, `.3ds` or `.cxi`). The setup checks the copy and refuses encrypted ones. |
| C compiler | Optional. With none picked, Windows downloads Zig (about 100 MB) for that build only and checks it against its SHA-256; Linux uses gcc or clang, or Zig when there is neither. |
| Disk space | About 1 GB free for the build, plus space for the game |

**You do not need to install a compiler.** Only the USA and European copies are accepted. A decrypted dump whose header still says encrypted (some tools leave it so) is accepted too: the game reads your file as it is and does not change it. A truly encrypted dump is refused.

**European copy:** the game's executable is the same as the USA one, so every frame rate works on it too. Its files are named after its own title id (`000400000018F200` wherever this page shows `000400000018F100`). Install it in a folder of its own, apart from a USA install. It has English, French, German, Spanish and Italian; pick one in **Settings > System > Language** and restart the game.

## Installing

1. Download `DragonQuestVIII-vX.Y-windows-x64.zip` from this project's **Releases** page and extract all of it.
2. Open **`DragonQuestVIII.exe`**: with no game installed beside it, it opens the setup (`DragonQuestVIII.exe --setup` opens it again at any time). Use the menu in the top-right corner to pick English, Brazilian Portuguese, Spanish, French, German, Italian or Japanese. This changes the setup's language only.
3. Fill in the fields. Use **Browse** to change a path.
4. Click **Install**. The progress bar and the **Build log** show each step. Recompiling takes about ten minutes. When it finishes, click **Play**, or run `DragonQuestVIII.exe` from the install folder.

| Setup field | What to select |
| --- | --- |
| **Game** | Your decrypted `.cci` / `.3ds` / `.cxi` |
| **C compiler** | Leave it empty, or pick `clang.exe`, `gcc.exe` or `zig.exe` |
| **Install folder** | A separate, writable folder for the finished game |

The setup copies the program into the install folder and runs `DragonQuestVIII.exe --prepare`, which recompiles your copy and installs the library. **The game reads your ROM where it is**: the setup does not copy it, it writes its path in `data\zakuro\settings.toml` (`rom = '...'`). Don't move or delete the file; if you do, opening the game brings the setup back. **Nothing is written outside the install folder.**

### Updating and recompiling

Open the newer program and install over the same folder. Saves, settings, textures, cheats and save states stay; an install made by an older setup keeps working; once installed over, the game reads the ROM you pick, and the old `game\game.3ds` can be deleted. While you play, Zakuro writes hints about code the first build missed (`recompiled\*.hints`), which the next build of the same copy uses.

The frame rate code changes 18 of the game's functions in memory, so the recompiled code no longer matches them and the game interprets them, which costs about 1% of the instructions of a frame.

## RecompLauncher

The release is ready for [RecompLauncher](https://recomplauncher.com): add the extracted Windows ZIP or Linux folder and use **Easy Setup**, which asks for your decrypted USA or European copy and prepares the game in the launcher's data folder. `recomplauncher.json` describes it, with the frame rate, VSync, layout, fullscreen, resolution and volume settings. Under the launcher the in-game recompile is off: rebuild from the launcher.

Without a launcher or a window: `DragonQuestVIII --prepare --game=PATH` (on Windows, the output shows when piped or redirected).

## Linux x86-64

Download `DragonQuestVIII-vX.Y-linux-x64.AppImage` (or the `.tar.gz`, which holds the same files) from the **Releases** page. Prepare the game once, then play:

```bash
chmod +x ./DragonQuestVIII-vX.Y-linux-x64.AppImage
./DragonQuestVIII-vX.Y-linux-x64.AppImage --prepare --game=/path/to/your/copy.3ds
./DragonQuestVIII-vX.Y-linux-x64.AppImage
```

The game's data (copy, libraries, saves, settings, logs) goes to `${XDG_DATA_HOME:-~/.local/share}/dragon-quest-8-recomp`; set `RECOMPLAUNCHER_DATA` to use another folder. Run `--prepare` again after updating. You need the ALSA library for sound (`libasound2` / `alsa-lib`) and a Vulkan driver. If FUSE is unavailable, add `--appimage-extract-and-run` after the file name. The Linux build still needs testing on real systems: reports are welcome.

## The install folder

```text
DragonQuestVIII\
├─ DragonQuestVIII.exe     opens the game directly (no library window)
├─ SDL3.dll                Switch Pro input on Windows (keep SDL3-LICENSE.txt beside it)
├─ game\                   RecompLauncher only: its copy of the game (the setup creates no such folder)
├─ recompiled\             000400000018F100.dll (the recompiled code) and the hints Zakuro adds while you play
├─ saves\                  save data
├─ states\                 save states (slots 1 to 9)
├─ cheats\                 your own cheats (000400000018F100.txt, Citra format)
├─ textures\               custom texture packs (Citra / Azahar format)
├─ texture-dump\           textures dumped while you play
├─ logs\                   zakuro.log and zakuro.previous.log
└─ data\                   settings and shader caches
```

## Frame rate

**FRAME RATE ABOVE 30 IS EXPERIMENTAL, GLITCHES MIGHT HAPPEN.**

Pick the frame rate in **Settings → Display → Frame rate**: 30 (the game's own), 60 (the default), 90 or 120. It changes at once. Above your monitor's refresh rate the extra pictures aren't shown, and battles and busy places may not keep up above 60. **CPU clock** in **Settings → System** (100% to 300%) lets the console's CPU do more between two refreshes, like Citra's clock setting, for places that slow down. Turn off any 60 FPS cheat of your own.

## Right stick camera

The right stick also presses the D-pad, past halfway, so it turns the camera the way it points (and moves in menus). **Settings → Controls** has **Right stick: invert horizontal** and **invert vertical**. The left stick still moves the hero, and the real D-pad and the keyboard work as before.

## Shortcuts

Press **Esc** or **F1** while playing to open Zakuro's menu over the game: settings, cheats, save states and the list of current shortcuts.

The menu's **Help** button says what the program is, copies the details a bug report needs, opens the logs folder and links to this page. The menus come in English, Português (Brasil), Español, Français, Deutsch, Italiano and 日本語: pick one in **Settings > Display > Language**. It changes at once and starts as the system's language. (The system's language is listed once, as the first entry.)

**Menus with a controller:** the D-pad or the left stick moves between items (hold to repeat), left and right also change a slider's value, **A** confirms, **B** closes a list or the window, **L** / **R** switch tabs in Settings. The item in focus has a white ring and its help shows on the right. A list opens with A; pick with the D-pad and A. What you hold in a menu doesn't reach the game. **Settings → Controls → Swap confirm and cancel** (off by default) makes B confirm and A cancel, for PlayStation controllers where X should confirm and O cancel.

| Key | Controller | Action |
| --- | --- | --- |
| **F1** / **Esc** | **Home** | Menu (closes Settings or Cheats first) |
| **F2** | — | Save state to the current slot |
| **F3** | — | Next save slot (9 wraps to 1; a popup shows the slot) |
| **F4** | — | Load state from the current slot |
| **F5** | — | Custom textures on / off |
| **Tab** | **R3** | Toggle fast forward |
| F7 | — | Swap the screens in the touch screen over the top one layout |
| F8 | — | Show or hide the touch screen over the top one |
| **F9** | — | Next screen layout |
| **F10** | — | Texture dump on / off |
| **F11** | — | Fullscreen |
| **M** (held) | — | Blow into the microphone |
| Right mouse drag | — | Tilt the console |

### Changing shortcuts

Open **Settings → Shortcuts**. Each shortcut has a keyboard cell and a controller cell.

- **Keyboard:** click the cell, then press the key.
- **Controller:** click the cell, hold one button or two buttons together (L2 + R2, L3 + R3…), then let go. The first two buttons pressed count.
- **×** next to a cell unbinds it. **Default shortcuts** restores all of them. **Esc** cancels a change.

A key or combination that another shortcut had moves to the new one; L2 + R2 and R2 + L2 are the same combination. While a combination is held its buttons don't reach the game, so a shortcut on L2 + R2 doesn't also press ZL / ZR. A two-button combination wins over a single-button shortcut on one of its buttons. **Esc** always opens the menu and can't be rebound.

## Controls

Open **Settings → Controls**. Click a binding, then press and release a key or button; Esc cancels. The **Held now** line at the top shows the 3DS buttons you are pressing. Controller buttons that Windows has no name for are saved by number.
## Fast forward

Press **Tab**, or the controller shortcut (R3 by default), to switch between normal speed and fast forward. Set the limit in **Settings → System → Fast forward limit**: at least 100%, 200% (twice normal speed) by default. The overlay shows the limit; the speed you actually reach depends on your PC.

## Textures

Custom textures use the **Citra / Azahar format** (`tex1_WxH_HASH_FMT.png`). They need **Settings → Graphics → Draw the 3D on the GPU**.

1. Copy the pack's textures into `textures\` in the install folder. A pack made for Citra or Azahar keeps them in `load/textures/<title id>/`; copy what is inside that folder.
2. Turn on **Settings → Textures → Use custom textures**, or press **F5** while playing.

If the pack has a `pack.json`, Zakuro reads its `use_new_hash`, `flip_png_files` and `textures` (hash → file) entries. `skip_mipmap` is ignored: Zakuro always makes the mip levels.

To mix pictures stored the other way up (for example textures dumped by Zakuro added to an older pack), put them in a subfolder of `textures\` with its own `pack.json`: `{ "options": { "flip_png_files": true } }` for upright pictures, `false` for upside-down ones. Pictures in that subfolder replace the pack's ones for the same texture.

To start a pack of your own, turn on **Dump textures** in the same tab. Textures go to `texture-dump\` as the game uploads them, at the **Dump size** you choose. **Open the textures folder** and **Open the dump folder** open both folders.

## Cheats

Cheats use the **Citra format** and live in `cheats\000400000018F100.txt`. Open **Esc → Cheats** to turn entries on or off. Add your own entries to the file: a `[Name]` line, an optional `*citra_enabled` line to start it on, then the code lines. The built-in frame rate code is not listed there. A 60 FPS cheat from elsewhere doubles the game's speed; use the Frame rate setting instead.

## Saves and save states

- **Saves** are in `saves\`. Back up the whole folder before reinstalling or trying a new build.
- **Save states** are in `states\000400000018F100\1.state` to `9.state`. **F2** saves, **F4** loads and **F3** picks the slot; the menu's save-state card does the same. A save state holds the running code, so after a recompile prefer the game's own saves.
- **Logs** are in `logs\zakuro.log`, with the previous session in `logs\zakuro.previous.log`. Remove personal paths before posting excerpts.
- **Setup errors** appear in the build log. Click **Copy** before closing the setup window.

## Command line

Arguments given to `DragonQuestVIII.exe` go on to Zakuro:

| Argument | Does |
| --- | --- |
| `--fullscreen` | Starts in fullscreen |
| `--interpreter` | Runs the game's code in Zakuro's interpreter instead of the recompiled DLL (slow; for debugging) |
| `--fast-forward N` | Fast forward at N times the normal speed for this session, over the setting |

Environment variables for troubleshooting:

| Variable | Does |
| --- | --- |
| `ZAKURO_TRACE_FRAMES=1` | Every 5 seconds, logs the pictures a second and the game's waits by caller |
| `ZAKURO_TRACE_WATCH=<hex>,<hex>` | With the above, also logs every new value of those memory words |
| `RUST_LOG=info` | The log's level of detail |
| `ZAKURO_DEPTH_GPU=0` | On a GPU that can't resize depth buffers itself, resizes them on the CPU as before instead of with a shader |
| `RUST_LOG=info,zakuro::depth=debug` | Every 5 seconds, logs the time spent on depth buffers |

## Building from source

```text
kit\zakuro-local.patch     the kit's changes to Zakuro 0.2.33
kit\recomplauncher.patch   on top of it: --prepare and the RecompLauncher support
kit\setup\                 the Windows setup's source (build_setup.sh)
kit\linux\                 package.sh (AppImage and tarball)
kit\test-prepare.py        checks --prepare with synthetic files, no game needed
recomplauncher.json        the launcher's manifest
```

Clone Zakuro at `0.2.33` into `zakuro`, beside `kit`. Then:

```bash
git -C zakuro apply --whitespace=nowarn ../kit/zakuro-local.patch
git -C zakuro apply --whitespace=nowarn ../kit/recomplauncher.patch
cd zakuro
ZAKURO_GAME_TITLE=000400000018F100 ZAKURO_GAME_NAME="Dragon Quest VIII - Journey of the Cursed King" ZAKURO_FPS_CREDIT=kit \
ZAKURO_PROJECT_URL=https://github.com/joao-rab/dragon-quest-8-recomp cargo build --release -p zakuro-game
```

Linux needs `libasound2-dev`, `libudev-dev` and `pkg-config`. From Linux, add `--target x86_64-pc-windows-gnu` with `mingw-w64` and `RUSTFLAGS="-C link-self-contained=no"`. The program is named `LaytonMiracleMask(.exe)` by cargo; the packages rename it to `DragonQuestVIII(.exe)`.

The Windows setup is linked into the program: apply `kit/setup/standalone.patch` too and run `sh kit/setup/build_setup.sh <zakuro> <target> v1.0` (needs mingw-w64: `x86_64-w64-mingw32-gcc` and `windres`).

<details>
<summary>What the patch changes in Zakuro</summary>

| Area | Change |
| --- | --- |
| `crates/game` (new) | The game's own `.exe`: reads the ROM `settings.toml` names (or the one in `game\`) and the DLL in `recompiled\`, points APPDATA and LOCALAPPDATA at `data\`, opens straight into the game |
| Local files | With `ZAKURO_GAME_LAYOUT=1`, saves go in `saves\`, textures in `textures\` and the log in `logs\`; `zakuro.exe` keeps its files beside it |
| Recompile | Deletes the build files (about 1 GB) after a successful build |
| Interface | New theme; pause menu with save-state slots and the shortcut list; Settings window with Display, Graphics, Textures, System, Sound, Controls and Shortcuts tabs |
| Shortcuts | Rebindable keys and controller combinations of up to two buttons, with unbind |
| Fast forward | Toggle, a limit setting, sound sped up at the same pitch |
| Controllers | Switch Pro through SDL3; other controllers through gilrs / Windows.Gaming.Input, presses read from the controller's state |
| Textures | Dumping while playing; custom textures on or off without restarting |
| Tracing | The `ZAKURO_TRACE_FRAMES` / `ZAKURO_TRACE_WATCH` frame pacing tracer |
| Depth buffers | On a GPU that can't blit them (the AMD card it was found on), a compute shader resizes them instead of the CPU, so higher internal resolutions keep their speed |
| Dragon Quest VIII | The frame rate code (`crates/zakuro-core/src/dq8.rs`), the Frame rate and CPU clock settings, the right stick on the D-pad |

</details>

## Releases

The **PC kits** workflow ([build.yml](.github/workflows/build.yml)) builds both packages on every push that changes the kit: the Linux AppImage and tarball, and the Windows ZIP (the program with its setup, SDL3). It runs `kit/test-prepare.py` on each, with and without a C compiler. On a version tag (`v1.0`…), or a manual run with a version, it stages a **draft** release with the three files and the notes from `docs/releases/`; publishing the draft is a manual step.

## Credits

| Project | Contribution |
| --- | --- |
| [fearkov · Zakuro](https://github.com/fearkov/zakuro) | 3DS runtime: kernel and services (HLE), Vulkan GPU renderer, sound, cheats, texture packs, save states |
| [fearkov · 3dsrecomp](https://github.com/fearkov/3dsrecomp) | 3DS static recompiler (ARM to C) |
| [SDL](https://libsdl.org/) | Switch Pro controller input on Windows |
| [Zig](https://ziglang.org/) | The C compiler the setup can download |
| [AppImage](https://appimage.org/) | The Linux installer's format (appimagetool and its runtime) |
| Citra / [Azahar](https://github.com/azahar-emu/azahar) | The texture pack and cheat formats |

## License

The kit's code (the setup, the packaging and the workflows) and the changes in `kit/*.patch` to Zakuro are licensed under the [GNU General Public License v3.0 or later](LICENSE). Zakuro and 3dsrecomp are MIT-licensed; their notices stay with their code. See `files\Zakuro-LICENSE.txt` and `files\SDL3-LICENSE.txt` (SDL, zlib).

*Dragon Quest VIII: Journey of the Cursed King* belongs to Square Enix. Use your own legally obtained copy of the game. Keep the game files, saves and the generated install folder private.
