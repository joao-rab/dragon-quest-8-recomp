# Dragon Quest VIII: Journey of the Cursed King · Native PC Kit

> **AI disclosure** — This kit was developed with the help of artificial intelligence (AI).

Build a native Windows or Linux version of *Dragon Quest VIII: Journey of the Cursed King* from your own Nintendo 3DS copy. The game's ARM code is recompiled to C by [3dsrecomp](https://github.com/fearkov/3dsrecomp) and compiled on your PC. [Zakuro](https://github.com/fearkov/zakuro) runs it with its own kernel, services, GPU and sound. This kit targets the **USA release (`000400000018F100`, without updates)** and runs it at 30, 60, 90 or 120 frames a second at the game's own speed, with code built into the kit. The kit contains no game code or data.

[Requirements](#requirements) · [Installing](#installing) · [RecompLauncher](#recomplauncher) · [Linux](#linux-x86-64) · [Install folder](#the-install-folder) · [Frame rate](#frame-rate) · [Shortcuts](#shortcuts) · [Controls](#controls) · [Fast forward](#fast-forward) · [Textures](#textures) · [Cheats](#cheats) · [Saves and save states](#saves-and-save-states) · [Command line](#command-line) · [Building](#building-from-source) · [Credits](#credits)

## Requirements

| Item | What you need |
| --- | --- |
| System | Windows 10 or 11 x64, or [Linux x86-64](#linux-x86-64) |
| GPU | A Vulkan-capable GPU with current drivers. Custom textures need the 3D drawn on the GPU. |
| Game | Your own **decrypted** copy (`.cci`, `.3ds` or `.cxi`). The setup checks the copy and refuses encrypted ones. |
| C compiler | Optional. With none picked, gcc or clang on your PC is used; with neither, Zig (about 100 MB) is downloaded for that build only and checked against its SHA-256. |
| Disk space | About 1 GB free for the build, plus space for the game |

**You do not need to install a compiler.** Only the USA copy is accepted.

## Installing

1. Download `DragonQuestVIII-vX.Y-windows-x64.zip` from this project's **Releases** page and extract all of it.
2. Open **`DragonQuestVIII-Setup.exe`** (opening `DragonQuestVIII.exe` before installing brings the setup up too). Use the menu in the top-right corner to pick English, Brazilian Portuguese, Spanish, French, German, Italian or Japanese. This changes the setup's language only.
3. Fill in the fields. Use **Browse** to change a path.
4. Click **Install**. The progress bar and the **Build log** show each step. Recompiling takes about ten minutes. When it finishes, click **Play**, or run `DragonQuestVIII.exe` from the install folder.

| Setup field | What to select |
| --- | --- |
| **Game** | Your decrypted `.cci` / `.3ds` / `.cxi` |
| **C compiler** | Leave it empty, or pick `clang.exe`, `gcc.exe` or `zig.exe` |
| **Install folder** | A separate, writable folder for the finished game |

The setup copies the program into the install folder and runs `DragonQuestVIII.exe --prepare`, which keeps your copy as `game\game.3ds`, recompiles it and installs the two libraries. **Nothing is written outside the install folder.**

### Updating and recompiling

Run the newer setup over the same folder. Saves, settings, textures, cheats and save states stay; an install made by an older setup keeps working, and the old copy in `game\` is replaced by `game\game.3ds`. While you play, Zakuro writes hints about code the first build missed (`recompiled\*.hints`), which the next build of the same copy uses.

The frame rate code changes 18 of the game's functions in memory, so the recompiled code no longer matches them. Preparing recompiles those functions a second time, with the change applied, into `recompiled\000400000018F100.patched.dll`; without that file the game interprets them, which costs about 1% of the instructions of a frame.

## RecompLauncher

The release is ready for [RecompLauncher](https://recomplauncher.com): add the extracted Windows ZIP or Linux folder and use **Easy Setup**, which asks for your decrypted USA copy and prepares the game in the launcher's data folder. `recomplauncher.json` describes it, with the frame rate, VSync, layout, fullscreen, resolution and volume settings. Under the launcher the in-game recompile is off: rebuild from the launcher.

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
├─ game\                   your copy of the game
├─ recompiled\             000400000018F100.dll (the recompiled code), 000400000018F100.patched.dll (the frame rate functions) and the hints Zakuro adds while you play
├─ saves\                  save data
├─ states\                 save states (slots 1 to 9)
├─ cheats\                 your own cheats (000400000018F100.txt, Citra format)
├─ textures\               custom texture packs (Citra / Azahar format)
├─ texture-dump\           textures dumped while you play
├─ logs\                   zakuro.log and zakuro.previous.log
└─ data\                   settings and shader caches
```

## Frame rate

Pick the frame rate in **Settings → Display → Frame rate**: 30 (the game's own), 60 (the default), 90 or 120. It changes at once. Above your monitor's refresh rate the extra pictures aren't shown, and battles and busy places may not keep up above 60. **CPU clock** in **Settings → System** (100% to 300%) lets the console's CPU do more between two refreshes, like Citra's clock setting, for places that slow down. Turn off any 60 FPS cheat of your own.

The game counts pictures, not time. At a higher rate the screens refresh at that rate, the game waits one refresh a picture and its per-picture steps are scaled by 30 / rate so the game keeps its speed:

- Field: movement, animation timelines, acceleration, damping, turn limit, play time clock, camera turning, zoom and follow.
- At 30 the game's own words are written back, also over a save state made at another rate. The window's fps counts the game's pictures, not screen refreshes.
- **Settings → Display → VSync** has three choices: Off (default), **Classic** (plain FIFO: pictures wait in a queue) and **No queue** (the newest picture at each refresh of the monitor; where the graphics card can't, it is like Classic). Both avoid tearing; No queue fixed stutters Classic caused on a Radeon RX 9060 XT. With a frame rate above the monitor's refresh and either VSync on, only one picture a refresh is shown, so the game keeps its speed (the log then has a `pacing:` line every 5 seconds). It changes at once. Fast forward never waits for the monitor.
- Alchemy pot: its animations are scaled by 60 / rate, so the candle and smoke keep the original speed.
- Battles: one picture a refresh (the game's clock-based cap is left out), animations scaled by 45 / rate.
- Message window: the text and its pauses step on a 30 a second tick (routine at `0053BD80`, called from the window's handler at `0020874C`). When the game runs the window in a loop within one picture (picking **Yes** closes it at once), the safety valve below lets it run, so it can't hang there.
- Picking things up (barrels, pots): the countdown at `[obj+144]` (decrement at `003C08F4`) steps on the same tick.
- Talking mouths: the lip sync's key counter (`0025427C`) steps on the same tick.
- Cutscenes: people's moves and the scene camera (their command queues at `0029128C` and `0028DC04`) step on the same tick.
- Fades between animations: their weight and counter (`0027F16C`, update at `0027F138`) step on the same tick, so a script waiting for one to end sees it (before, at 60 and up, the ship at Port Prospect could rock for ever).
- Event scripts (NPCs walking about, the waits between the lines of a scene): each script runs on the same tick (its resume at `004639A4` goes through `0053BFA4`). When the game waits for a script or a scene queue in the same picture, a safety valve (`0053BF60`) lets it run, so it can't hang there.
- Anything else (menus, events): the game's own code.

Known gaps (to do):
- In some cutscenes a character sets off a little earlier than at 30 (slot 4's: the hero follows Jessica about a second early).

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

**Switch Pro controllers** (057e:2009) are read through SDL3, both in the game and in the menu. Plus is Start and minus is Select. L/R and ZL/ZR map to the matching 3DS buttons. The left stick moves the Circle Pad and the right stick moves the C Stick. L3/R3 can be assigned to any action. Other controllers use Windows.Gaming.Input through gilrs. The log shows `SDL3 Switch Pro connected` when the dedicated reader opens the controller.

## Fast forward

Press **Tab**, or the controller shortcut (R3 by default), to switch between normal speed and fast forward. Set the limit in **Settings → System → Fast forward limit**: at least 100%, 200% (twice normal speed) by default. The overlay shows the limit; the speed you actually reach depends on your PC.

**The sound speeds up with the game and keeps its pitch** (2x at 200%, up to 8x). If your PC can't reach the limit, the sound follows the real speed instead of cutting out, and when you turn fast forward off it eases back to normal speed. Each session starts at normal speed and remembers the limit.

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

## Building from source

```text
kit\zakuro-local.patch     the kit's changes to Zakuro 0.2.33
kit\recomplauncher.patch   on top of it: --prepare and the RecompLauncher support
kit\3dsrecomp-local.patch  the change to 3dsrecomp (building the functions a patch takes in)
kit\setup\                 the Windows setup's source (build_setup.sh)
kit\linux\                 package.sh (AppImage and tarball)
kit\test-prepare.py        checks --prepare with synthetic files, no game needed
recomplauncher.json        the launcher's manifest
```

Clone Zakuro at `0.2.33` into `zakuro` and 3dsrecomp at `730fbac3` into `3dsrecomp`, side by side. Then:

```bash
git -C 3dsrecomp apply --whitespace=nowarn ../kit/3dsrecomp-local.patch
git -C zakuro apply --whitespace=nowarn ../kit/zakuro-local.patch
git -C zakuro apply --whitespace=nowarn ../kit/recomplauncher.patch
cd zakuro
ZAKURO_GAME_TITLE=000400000018F100 ZAKURO_GAME_NAME="Dragon Quest VIII - Journey of the Cursed King" ZAKURO_FPS_CREDIT=kit \
ZAKURO_PROJECT_URL=https://github.com/joao-rab/dragon-quest-8-recomp cargo build --release -p zakuro-game
```

Linux needs `libasound2-dev`, `libudev-dev` and `pkg-config`. From Linux, add `--target x86_64-pc-windows-gnu` with `mingw-w64` and `RUSTFLAGS="-C link-self-contained=no"`. The program is named `LaytonMiracleMask(.exe)` by cargo; the packages rename it to `DragonQuestVIII(.exe)`.

The Windows setup needs mingw-w64 (`x86_64-w64-mingw32-gcc` and `windres`) or LLVM-MinGW: `KIT_VERSION=1.0 sh kit/setup/build_setup.sh`. It copies the program from beside itself, so nothing is embedded in it.

<details>
<summary>What the patch changes in Zakuro</summary>

| Area | Change |
| --- | --- |
| `crates/game` (new) | The game's own `.exe`: finds the ROM in `game\` and the DLL in `recompiled\`, points APPDATA and LOCALAPPDATA at `data\`, opens straight into the game |
| Local files | With `ZAKURO_GAME_LAYOUT=1`, saves go in `saves\`, textures in `textures\` and the log in `logs\`; `zakuro.exe` keeps its files beside it |
| Recompile | Deletes the build files (about 1 GB) after a successful build |
| Interface | New theme; pause menu with save-state slots and the shortcut list; Settings window with Display, Graphics, Textures, System, Sound, Controls and Shortcuts tabs |
| Shortcuts | Rebindable keys and controller combinations of up to two buttons, with unbind |
| Fast forward | Toggle, a limit setting, sound sped up at the same pitch |
| Controllers | Switch Pro through SDL3; other controllers through gilrs / Windows.Gaming.Input, presses read from the controller's state |
| Textures | Dumping while playing; custom textures on or off without restarting |
| Tracing | The `ZAKURO_TRACE_FRAMES` / `ZAKURO_TRACE_WATCH` frame pacing tracer |
| Dragon Quest VIII | The frame rate code (`crates/zakuro-core/src/dq8.rs`), the Frame rate and CPU clock settings, the right stick on the D-pad |

</details>

## Releases

The **PC kits** workflow ([build.yml](.github/workflows/build.yml)) builds both packages on every push that changes the kit: the Linux AppImage and tarball, and the Windows ZIP (setup, game program, SDL3). It runs `kit/test-prepare.py` on each, with and without a C compiler. On a version tag (`v1.0`…), or a manual run with a version, it stages a **draft** release with the three files and the notes from `docs/releases/`; publishing the draft is a manual step.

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
