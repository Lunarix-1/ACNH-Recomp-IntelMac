# ACNH Recomp for Intel Macs

**A native Intel Mac build of the Animal Crossing: New Horizons recompilation.**

This repository is a separate, unofficial port of [Project Dodo](https://github.com/Nycolazs/ProjectDodo) by [Nycolazs](https://github.com/Nycolazs).
Project Dodo and its contributors did the hard work: the recompiler, the runtime, the graphics translation and the
launcher. Please give them the credit (and a star).

| | [Original Project Dodo](https://github.com/Nycolazs/ProjectDodo) | This repository |
|---|---|---|
| Macs | Apple Silicon (M1 or newer) | **Intel (x86-64)** |
| Also runs on | Windows, Linux, Android | Intel Macs are the only target here |
| Downloads | Its own releases | [Releases here](https://github.com/Lunarix-1/ACNH-Recomp-IntelMac/releases) (installer or zip) |
| Bugs | Its own issue tracker | [Issues here](https://github.com/Lunarix-1/ACNH-Recomp-IntelMac/issues) |

The two are run separately. If something goes wrong on an Intel Mac, report it [here](https://github.com/Lunarix-1/ACNH-Recomp-IntelMac/issues), not to the
original project: they did not make this port and don't support it.

> [!WARNING]
> **Experimental.** Tested on one Intel Mac so far (2019, Core i5, Iris Plus 645): the intro and the island play,
> at 20-27 fps on the island. Expect bugs, and report them [here](https://github.com/Lunarix-1/ACNH-Recomp-IntelMac/issues).

> [!IMPORTANT]
> **No game files are included.** There is no code, asset, key or firmware from the game in this repository, its
> builds, its installer or its releases. You need the ExeFS and RomFS you extracted from your own legally obtained copy. Never share your game folder
> or anything built from it.

## What you need

- An Intel Mac with AVX2 (a 2019 model has it)
- **macOS 15 (Sequoia) or newer.** The installer refuses older versions: the compiler bundled to build the game on your Mac needs 15. A 2019 MacBook Air stops at
  macOS 14, so it can't run this yet
- Your own copy of the game with **update 3.0.3**, its ExeFS and RomFS extracted
- Disk space: the game's files are about 10.5 GB, and preparing them needs more

## Get the build

Open the [Releases page](https://github.com/Lunarix-1/ACNH-Recomp-IntelMac/releases) and, under **Assets** of the newest
release, download one of:

- `ACNHRecomp-<version>-macOS-x64.pkg`: the installer, which puts ACNHRecomp.app in your Applications folder (easiest)
- `ACNHRecomp-<version>-macOS-x64.zip`: the same app in a folder, to keep wherever you like

Both are the app only: **neither contains any game files.**

(For a build of the newest code before it is released: the [Intel Mac workflow](https://github.com/Lunarix-1/ACNH-Recomp-IntelMac/actions/workflows/build-intel-mac.yml),
the newest run with a green tick, its **Artifacts**. You need to be signed in to GitHub.)

## Install and play

With the installer (`.pkg`):

1. Double-click the `.pkg`. It is not signed by Apple, so macOS says it can't check it: click **Done**, open
   *System Settings* > *Privacy & Security*, scroll down and click **Open Anyway** beside the installer's name, then
   confirm.
2. Follow the installer. It asks for your Mac's password, because it writes to Applications.
3. Open **ACNHRecomp** from Applications (or Launchpad, or Spotlight).

With the zip:

1. Unzip the download into a folder of your own.
2. Right-click `Start ACNHRecomp.command` and choose **Open**. The app is not signed by Apple, so macOS may ask you to
   confirm, or to allow it in *System Settings* > *Privacy & Security*.

Then, either way:

- In the launcher, choose **Prepare the game from your extracted files** and pick your `exefs/` and `romfs/` folders.
  This takes a while the first time (about 40 minutes on a 2019 Core i5), and the game starts when it is done.

The first start after installing can show nothing for a minute or two while macOS builds its graphics cache for the
app's new place; later starts are quick.

Your settings and the prepared game are kept in `~/Library/Application Support/ACNHRecomp`, not in the app, so
installing a newer version keeps them.

To extract those folders from your own copy: in Ryujinx, right-click the game > *Extract Data* > *ExeFS*, then again
for *RomFS*. In yuzu or Eden, right-click > *Dump RomFS*, with *Dump ExeFS* turned on in the debugging settings.

In the game, **F1** (or Minus + Plus on a controller) opens the settings.

## What the port changes

- A new platform, `macos-x64`, for the game library the launcher builds on your Mac (x86-64-v3)
- Intel versions of the crash handler, profiler and build settings
- The Apple Silicon depth-bias adjustment is no longer applied on Intel
- A script that builds the libraries from source ([tools/build_mac_x64_deps.sh](tools/build_mac_x64_deps.sh)) and a
  workflow that packages the app and its installer ([build-intel-mac.yml](.github/workflows/build-intel-mac.yml),
  [tools/package_pkg_mac.sh](tools/package_pkg_mac.sh)) and publishes them as a release for each version tag
- The launcher's update check and the *Report a problem* button point to this repository

## Everything else

Features, controls, saves, mods and troubleshooting work as the original describes them. See the
[original README](https://github.com/Nycolazs/ProjectDodo/blob/5a75cd638e790cea5b241b4c806404a3195779fc/README.md) (the version this port is based on) and the [docs](docs/) folder. Its download links,
platform list and Discord belong to the original project. The in-app Discord and donation credits also still lead to
its author.

## Disclaimer

An unofficial fan project, not affiliated with, endorsed by or sponsored by Nintendo or by the Project Dodo team.
*Animal Crossing* is a trademark of Nintendo. It does not provide, and will not help you obtain, game files, keys or
firmware.

## Credits and references

### Intel Mac port (this repository)

- [Lunarix-1](https://github.com/Lunarix-1): owner of this repository, direction and testing.
- Claude (Anthropic): wrote the Intel Mac changes.

### Contributors to the original Project Dodo

If you want to support the original author: [GitHub Sponsors](https://github.com/sponsors/Nycolazs), [Ko-fi](https://ko-fi.com/nycolazs), [Buy Me a Coffee](https://buymeacoffee.com/nycolazs).

- [Nycolazs](https://github.com/Nycolazs): project creator and maintainer — recompilation, runtime, launcher, and
  releases.
- [erickgodev](https://github.com/erickgodev): controller navigation in the launcher and in-game settings, controller
  vibration, launcher fullscreen, and related UI fixes.
- [SirOMGitsYOU](https://github.com/SirOMGitsYOU): Amiibo / NFC support, Time Travel, Auto-start overhaul, Mod Manager,
  NookKit JSON patch mod support, Multi Save system, Discord Rich Presence integration, Camera App functionality,
  Nextendo + Online support, Ultrawide flicker fix, and FidelityFX / DLSS in the Windows release.
- [vzeol](https://github.com/vzeol): online / local play between computers, Discord Rich Presence, Windows packaging
  fixes, present pacing, and SpeedFix for 3.0.3.
- [YaBoi69er](https://github.com/YaBoi69er): HDR output (scRGB / HDR10) and temporal AA / upscaling — NVIDIA DLSS,
  AMD FSR 3.1–4, and FSR 3 frame generation.
- [Rafacasari](https://github.com/Rafacasari): GitHub Actions release workflow.
- [Guminhyusi](https://github.com/Guminhyusi): the Vietnamese menus of the launcher and the settings screen, and the
  Vietnamese game language.
- [RonyNjr](https://github.com/RonyNjr): Party Play — up to four controllers on macOS and Linux.
- [cashcon57](https://github.com/cashcon57): recompiler — SADALP / UADALP 64-bit forms clear the destination's upper
  half.
- [Norin](https://www.artstation.com/norinn): the Project Dodo name.

### Project references

- [SuperMarioWonderRecomp](https://github.com/BelmanteGu/SuperMarioWonderRecomp) (MIT): the base framework:
  recompiler, runtime, NVN to Vulkan and shader translation pipeline.
- [Ryujinx / Ryubing](https://codeberg.org/Software_arch/Ryubing) (MIT): the Maxwell shader translator, used
  offline.
- [Dear ImGui](https://github.com/ocornut/imgui) (MIT): the settings screen.
- [MHGURecomp](https://github.com/morerokk/MHGURecomp) by morerokk (MIT): the design of local play between PCs
  (`nn::ldn`, virtual sockets), [docs/LOCAL_PLAY.md](docs/LOCAL_PLAY.md).
- [ldn_mitm](https://github.com/spacemeowx2/ldn_mitm) by spacemeowx2 (GPLv2): the LAN protocol local play speaks, so a
  Switch running it plays with PCs (reimplemented, no code taken), [docs/LOCAL_PLAY.md](docs/LOCAL_PLAY.md).
- [RenoDX](https://github.com/clshortfuse/renodx) by Carlos Lopez Jr. (MIT): the HDR output and tonemapping
  (`SwapChainPass`, `ToneMapPass`, RenoDRT, user grading) compiled into the HDR shaders (`tools/shaders/hdr`; the
  generated `.inc` files are in the repository, regenerating them needs a RenoDX checkout: `tools/gen_spirv_inc.py`).
- [ACNH 60 FPS + SpeedFix](https://github.com/tmouh/acnh-60fps) by tmouh (CC BY-NC 4.0): the 60 FPS game-speed
  rescaling, downloaded by `tools/setup_60fps.sh` (or, with a release, at the first start) and applied on your
  machine. Its patch of main 3.0.3 is in `prepare/recomp/acnh/`, unchanged, under that license
  (`prepare/recomp/acnh/SPEEDFIX.md`).
- [NookKit](https://github.com/acnhmodding/nookkit) by acnhmodding: the JSON patch mod format (Message, Bcsv, Pack)
  that Project Dodo applies in memory (`runtime/src/nookkit.cpp`, reimplemented in C++).
- [zstd](https://github.com/facebook/zstd) (BSD): decompressing and recompressing the game's `.zs` files for NookKit
  patches.
- [SDL3](https://github.com/libsdl-org/SDL), [Capstone](https://www.capstone-engine.org/),
  [Unicorn](https://www.unicorn-engine.org/), libvpx, libvorbis, AMD FidelityFX FSR 1.
- The menus' look (the launcher and the settings screen, [docs/UI_DESIGN.md](docs/UI_DESIGN.md)):
  [Fredoka](https://github.com/hafontia/Fredoka-One) and [Nunito](https://github.com/googlefonts/nunito) (SIL OFL 1.1)
  for their text, [Lucide](https://lucide.dev) (ISC) for their icons, through
  [IconFontCppHeaders](https://github.com/juliettef/IconFontCppHeaders) by Juliette Foucaut and Doug Binks (zlib).
- Projects studied before starting (summary in [docs/REFERENCES.md](docs/REFERENCES.md)):
  [LASRecomp](https://github.com/peiikai/LASRecomp) (clock, saves, shared fonts, keyboard),
  [SwitchRecomp](https://github.com/bgyss/SwitchRecomp) (HIPC/CMIF/TIPC specifications, validation) and
  [uDPR](https://github.com/shatter9652/uDPR) (resumable staged setup).
- The authors of the Brazilian Portuguese and Vietnamese fan translations, which this project supports loading but
  does not distribute.

## License

Project Dodo, and this Intel Mac port of it, are released under the [MIT License](LICENSE). Code inherited from SuperMarioWonderRecomp keeps its
original copyright notice. Third-party code and data in the repository keep their own licenses: Capstone
(`third_party/capstone/`) is BSD-3-Clause (`LICENSE.TXT`; its LLVM-derived tables: `LICENSE_LLVM.TXT`), and tmouh's
SpeedFix (`prepare/recomp/acnh/speedfix-*.pchtxt`) is CC BY-NC 4.0 (`prepare/recomp/acnh/SPEEDFIX.md`). The
menus' fonts in `assets/fonts/` keep theirs: Fredoka and Nunito are SIL OFL 1.1 (`OFL-Fredoka.txt`,
`OFL-Nunito.txt`), Lucide's icons ISC (`LICENSE-Lucide.txt`); `runtime/src/ui/IconsLucide.h` is zlib
(`runtime/src/ui/IconsLucide-LICENSE.txt`).

This license covers the project's own source code only. It grants no rights to *Animal Crossing: New Horizons*,
which is the property of Nintendo.
