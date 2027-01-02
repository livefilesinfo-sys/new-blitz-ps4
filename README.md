# New Blitz for PS4

**Version 1.3.0** · [Changelog](CHANGELOG.md)

[New Blitz](https://newblitz.com/) running natively on a jailbroken PS4, no emulator. New Blitz is the Blitz Recomp team's fan project that recompiles the Nintendo 64 version of NFL Blitz 2000. This is an unofficial PS4 port, made from their open-source PS5 version.

> **No game files are in this repo or its downloads.** The app contains code made from the game, so there is no ready-made `.pkg` here. Your computer makes it from your own ROM: on Windows, by double-clicking one file.

## Install guide

No experience needed. Allow about 5 to 15 minutes the first time, mostly for downloads. The computer does it by itself.

### What you need

- A jailbroken PS4 running **GoldHEN**
- A 64-bit Windows 10 or 11 computer (or Ubuntu 24.04 / Linux Mint 22), with about **8 GB free**
- Your own ROM of **NFL Blitz 2000 (USA)** for the Nintendo 64, v1.0 or v1.1, as `.z64`, `.n64`, `.v64` or a `.zip` with one inside. It can't be provided here.
- A way to get the package onto the PS4: a USB stick formatted as exFAT, **or** FTP over your network with a free program such as [FileZilla](https://filezilla-project.org/)

### Step 1. Download and unzip

Download **[NewBlitz-PS4.zip](https://github.com/livefilesinfo-sys/new-blitz-ps4/releases/latest/download/NewBlitz-PS4.zip)**. Right-click it, choose **Extract All** and open the `NewBlitz-PS4` folder.

### Step 2. Make your package (Windows)

1. Double-click **`Build New Blitz for PS4.bat`**. If Windows says it protected your PC, press **More info**, then **Run anyway**.
2. Choose your ROM in the window that opens.
3. The first time, Windows asks for permission to set up Ubuntu. Press **Yes**. If it then tells you to restart, restart and double-click the same file again.
4. Wait. It first gets the **newest add-ons and weekly rosters**, then counts to **5/5**.

The folder **`PS4 package`** opens with your `.pkg` in it. Your ROM and the add-ons are already inside, so nothing has to be copied to the PS4 by FTP. Keep the file for yourself.

If it stops or you close it, double-click it again. It goes on where it left off.

<details>
<summary><b>On Linux (Ubuntu 24.04 or Mint 22)</b></summary>

In a terminal:

```
sudo apt update && sudo apt install -y git make curl unzip ca-certificates zstd clang-20 lld-20 llvm-20 dotnet-runtime-8.0 python3-venv xvfb mesa-vulkan-drivers libsdl2-2.0-0 libfreetype6 libvulkan1
curl -L -o NewBlitz-PS4.zip https://github.com/livefilesinfo-sys/new-blitz-ps4/releases/latest/download/NewBlitz-PS4.zip
unzip NewBlitz-PS4.zip
cd NewBlitz-PS4
```

Copy your ROM into that folder and type this, with your ROM's real name between the quotes:

```
bash scripts/build_ps4.sh "NFL Blitz 2000 (USA).zip"
```

The package is in the `out` folder.

</details>

### Step 3. Install it on the PS4

Use a USB stick or FTP, whichever you like. Both install the same package.

**With a USB stick**

1. Copy the `.pkg` to the stick, not inside a folder, and put the stick in the PS4.
2. Open **Settings → GoldHEN → Package Installer** (on some versions it's under **Debug Settings → Game**) and choose the file. If it isn't listed, set **Package Source** to **usb**.

**With FTP (no stick needed, GoldHEN 2.3 or newer)**

1. **On the PS4,** go to **Settings → GoldHEN** and turn on the **FTP server**. Leave the PS4 on: rest mode stops the transfer.
2. **On the computer,** open FileZilla. Type the PS4's IP address as the host and **`2121`** as the port, leave the name and password empty, and press **Quickconnect**. The address is in the PS4's **Settings → Network → View Connection Status**.
3. Open the **`/data/pkg`** folder on the PS4 side. If there is no `pkg` folder inside `data`, make one. Drag the `.pkg` into it and wait until it finishes.
4. **On the PS4,** set **Package Source** to **Hdd** (`hdd:/data/pkg/`) in GoldHEN's Debug Settings, then open **Package Installer** and choose the file.
5. Once it's installed, you can delete the `.pkg` from `/data/pkg` to free the space.

**Then play**

Start **New Blitz**. The first start is slower, because it takes in the add-ons and prepares the graphics.

**Press the touchpad for Settings.** Hold it for the shortcuts, such as save states.

## Add-ons and mods

**Included by themselves:** the 2026 Season, every league New Blitz offers, and the newest weekly rosters. The builder runs New Blitz's own computer app for a moment to download them the official way, then checks each one against New Blitz's current list. If one isn't the newest, it tells you and stops.

**To update later:** run the builder again and install the new `.pkg` over the old one. Your saves stay. That takes a minute or two. The PS4 can't download them by itself, because the New Blitz team leaves the address of its add-on server out of the public source.

**Your own extras:** put them in the folder **`My add-ons and mods`** before you build: `.nbpak` paks, `.rtz` texture packs, art, announcer sounds, rules, roster packs and uniform sets. Anything you already added to New Blitz on the same Windows computer comes along too.

**Over FTP instead:** copy them to `/data/blitzrecomp/addons` on the PS4, press **Add…** in **Settings → Add-Ons**, then restart New Blitz.

New Blitz has no code mods. Add-ons and texture packs are all it takes.

## Creator Mode (record clips)

1. Hold the **touchpad** and hold **✕** for two seconds. The Creator Mode bar appears.
2. Hold **R3** and press **up** on the D-pad to record or pause, **down** to stop and save, **left** twice to throw the clip away.
3. To get your clips, open **Settings → Media → Clips** and scan the code with your phone, or copy them over FTP from `/data/blitzrecomp/Blitz2026Recompiled/recordings`.

Clips are 720p. Settings → Media also has 540p and 1080p. A full game recorded at 1080p on a real PS4 without problems and took about 1 GB. If the game slows down on yours, choose a smaller size.

## If something goes wrong

| What you see | What to do |
|---|---|
| `Ubuntu isn't ready yet` | Restart and open the file again. If it stays, turn on virtualization in the computer's BIOS |
| `This isn't a ROM New Blitz can use` | You need NFL Blitz 2000, USA, v1.0 or v1.1 |
| `The newest add-ons couldn't be downloaded` | Check the internet connection and run it again. You can also go on without them |
| `Missing: ...` (Linux) | Run the `sudo apt` line again |
| `FAILED. The end of ...` | Run it again. If it stops in the same place, open an issue and attach `problem.txt` from the project's folder |
| `Killed`, or the computer freezes | Not enough memory. Close other programs and run it again |
| The PS4 doesn't list the `.pkg` | USB: the stick has to be exFAT, the file must not be inside a folder, and **Package Source** has to be **usb**. FTP: the file has to be in `/data/pkg`, and **Package Source** has to be **Hdd** |
| FileZilla can't connect | Check the IP address, the port `2121`, and that the FTP server is on. Both devices have to be on the same network |
| FileZilla connects but shows no files | **Edit → Settings → FTP**, choose **Active**, and connect again |
| The game closes or stays black | Open an issue with the files below |

[Open an issue](https://github.com/livefilesinfo-sys/new-blitz-ps4/issues) with your PS4 model, firmware, what happened and whether it happens every time. For a crash, add these from `/data/blitzrecomp/`: `boot.log`, `boot-trace.log`, `crash.log` and `Blitz2026Recompiled/blitz.log`. Say which version you built, and keep the `.elf` from your `out` folder: it turns the addresses in `crash.log` into names. **Don't attach your ROM, the `.pkg` or the `.elf`.**

## Do I lose my saves when I update?

No. Settings and saves are in `/data/blitzrecomp`, and installing a newer `.pkg` over the old one doesn't touch that folder. To be safe, copy the folder to your computer first.

## Stream it to YouTube

From version 1.3.0 the game can be streamed from the PS4 with its sound, and a microphone plugged into the controller, without a capture card. Install [OrbisCast for the SHARE button](https://github.com/livefilesinfo-sys/orbiscast/releases) v01.20 or newer, open it once, then start New Blitz.

## What is different from the PS5 version

- **Screen:** 1920x1080.
- **Graphics:** the same renderer (RT64 on Vulkan), on [ps4-kit](https://github.com/iHaiDeeZ/ps4-kit)'s build of Mesa's RADV driver for the PS4. Prepared shaders are kept, so later starts are faster.
- **Controllers:** a new driver with one DualShock 4 for each signed-in user. They can be connected and disconnected while playing.
- **Creator Mode:** the PS4 version records with a software encoder at 720p by default.
- **Downloads:** add-ons and rosters come with the package instead of downloading on the console, as explained above.
- **Mods:** RT64 texture packs (`.rtz`) can be added from the Add-Ons tab.

## Known limits

- Tested on one PS4 so far.
- A few menus may still say PS5.

## What the build uses

| Source | Version |
|---|---|
| [blitzrecomp/newblitz](https://github.com/blitzrecomp/newblitz) | commit `bc8952c` |
| [iHaiDeeZ/ps4-kit](https://github.com/iHaiDeeZ/ps4-kit) | commit `a591304` |
| [Mesa](https://mesa3d.org/) | 26.0.8, with ps4-kit's 37 patches |
| [OpenOrbis PS4 Toolchain](https://github.com/OpenOrbis/OpenOrbis-PS4-Toolchain) | commit `0a1aaf9`, with [PacBrew](https://github.com/PacBrew)'s C library |
| [LLVM](https://llvm.org/) | clang 20, C++ library 21.1.8 |
| [SDL](https://github.com/libsdl-org/SDL) | 2.30.11 |
| [x264](https://code.videolan.org/videolan/x264) | commit `b35605a` |
| [vo-aacenc](https://github.com/mstorsjo/vo-aacenc) | commit `41158e4` |

## What's in here

| Path | |
|---|---|
| `Build New Blitz for PS4.bat` | the double-click builder; `scripts/windows_builder.ps1` is what it runs |
| `scripts/build_ps4.sh` | builds everything and makes the `.pkg` |
| `scripts/prebuilt.py`, `.github/workflows/prebuilt.yml` | the [ready-made parts](PREBUILT.md) |
| `scripts/get_addons.sh`, `collect_addons.py` | download the newest add-ons and check them |
| `patches/newblitz.patch` | the PS4 layer of New Blitz: start-up, memory, network, logs, Creator Mode, add-ons |
| `patches/plume.patch`, `rt64.patch` | the picture on the PS4's screen |
| `patches/sdl2.patch` | PS4 controllers and sound |
| `patches/recompfrontend.patch`, `sljit.patch` | small compile fixes |
| [TESTING.md](TESTING.md) | what was tested and what wasn't |

## Credits and licenses

- **New Blitz**: the [Blitz Recomp team](https://github.com/blitzrecomp/newblitz). Nearly everything here is their work
- **N64: Recompiled, RT64 and RecompFrontend**: Mr-Wiseguy, Dario and contributors
- **ps4-kit**: iHaiDeeZ. **RADV**: the Mesa team
- **OpenOrbis**, **PacBrew** and **LibOrbisPkg** (maxton): the open PS4 toolchain and package tools
- **x264**: VideoLAN (GPL-2.0 or later). **vo-aacenc**: VisualOn and Martin Storsjö (Apache-2.0)
- **SDL**: Sam Lantinga and contributors. The PS4 sound driver comes from PacBrew's SDL port

The New Blitz changes are under [GPL-3.0](LICENSE), like New Blitz itself. The SDL patch keeps SDL's zlib license. Everything the script downloads keeps its own license.

Free, not for sale. This is an unofficial port, so please don't report its problems to the New Blitz team. Not affiliated with or endorsed by them, the NFL, NFLPA, Midway, Warner Bros., Nintendo or Sony. All trademarks belong to their owners.
