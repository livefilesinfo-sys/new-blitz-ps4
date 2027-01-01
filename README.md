# New Blitz for PS4

**Version 1.0.0** · [Changelog](CHANGELOG.md)

[New Blitz](https://newblitz.com/) running natively on a jailbroken PS4, no emulator. New Blitz is the Blitz Recomp team's fan project that recompiles the Nintendo 64 version of NFL Blitz 2000. This is an unofficial PS4 port, made from their open-source PS5 version.

> **No game files are in this repo or its downloads.** The app contains code made from the game, so there is no ready-made `.pkg` here. One script builds it on your computer from your own ROM.

## Install guide

No experience needed. Allow 30 minutes to two hours the first time. Nearly all of that is the computer working by itself.

### What you need

- A jailbroken PS4 running **GoldHEN**
- A 64-bit Windows 10 or 11 computer, or one with Ubuntu 24.04 or Linux Mint 22, with about **10 GB free** and 8 GB of memory or more
- Your own ROM of **NFL Blitz 2000 (USA)** for the Nintendo 64, v1.0 or v1.1, as `.z64`, `.n64`, `.v64` or a `.zip` with one inside. It can't be provided here.
- A USB stick formatted as exFAT, or an FTP program such as [FileZilla](https://filezilla-project.org/)

### Step 1. Get a Linux window

<details>
<summary><b>Windows</b></summary>

1. Right-click **Start** and open **PowerShell (Admin)** or **Terminal (Admin)**.
2. Paste this line and press **Enter**:

```
wsl --install -d Ubuntu-24.04
```

3. Restart the computer if it asks.
4. Open **Ubuntu 24.04** from the Start menu. The first time, it asks you to make up a user name and a password. Nothing shows while you type the password. That's normal.

</details>

<details>
<summary><b>Linux</b> (Ubuntu 24.04 or Mint 22)</summary>

Open a terminal.

</details>

### Step 2. Install the tools

Paste this into the Linux window and press **Enter**. It asks for your password once.

```
sudo apt update && sudo apt install -y git make curl unzip cmake ninja-build clang clang-20 lld-20 llvm-20 glslang-tools dotnet-sdk-8.0 golang-go flex bison zstd python3-venv pkg-config libdrm-dev
```

### Step 3. Download this project

```
curl -L -o NewBlitz-PS4.zip https://github.com/livefilesinfo-sys/new-blitz-ps4/releases/latest/download/NewBlitz-PS4.zip
unzip NewBlitz-PS4.zip
cd NewBlitz-PS4
```

### Step 4. Put your ROM next to it

- **Windows:** type `explorer.exe .` (with the dot) and press **Enter**. The folder opens. Copy your ROM into it.
- **Linux:** copy your ROM into the `NewBlitz-PS4` folder in your home folder.

### Step 5. Build it

Type this with your ROM's real name between the quotes:

```
bash scripts/build_ps4.sh "NFL Blitz 2000 (USA).zip"
```

It counts from **1/7** to **7/7**. Steps 5 and 7 take the longest. When you see **`Done:`**, the app is in the `out` folder as **`New-Blitz-PS4-v01.00.pkg`**.

If it stops or you have to close it, run the same line again. It goes on where it left off.

Keep the `.pkg` for yourself: it has code made from your ROM in it.

### Step 6. Install it on the PS4

1. Copy the `.pkg` to the USB stick, not inside a folder.
2. Put the stick in the PS4. Open **Settings → GoldHEN → Package Installer** (on some versions it's under **Debug Settings → Game**) and choose the file.

### Step 7. Copy the ROM and play

1. In GoldHEN's settings, turn on the **FTP server**. In FileZilla, connect to your PS4's address with port **2121**.
2. Open `/data`, make a folder called **`blitzrecomp`** and copy your ROM into it.
3. Start **New Blitz**. The first start is slower, because it prepares the graphics.

No FTP? Start the game without a ROM and it shows a code to scan. Your phone then sends the ROM over your Wi-Fi.

**Press the touchpad for Settings.** Hold it for the shortcuts, such as save states.

## Add-ons (the 2026 Season and other leagues)

The PS4 can't download these by itself. The New Blitz team leaves the address of its add-on server out of the public source, so a build like this one doesn't have it. Use their computer app to get them:

1. Install [New Blitz for your computer](https://newblitz.com/download), open it and give it your ROM. Add the 2026 Season in **Add-Ons**, and press **Check** for the others.
2. Close New Blitz on the PS4.
3. On Windows, press **Windows + R** and open `%LOCALAPPDATA%\Blitz2026Recompiled\paks`.
4. **2026 Season:** copy `season2026.nbpak` to `/data/blitzrecomp/` on the PS4. It is installed at the next start.
5. **Other leagues:** copy the league's whole folder to `/data/blitzrecomp/Blitz2026Recompiled/paks/`. Make the `paks` folder if it isn't there.

Repeat this to get newer rosters. This way of adding them follows from the source and [hasn't been confirmed on a PS4 yet](TESTING.md).

## If something goes wrong

| What you see | What to do |
|---|---|
| `Missing: ...` | Run the line in Step 2 again |
| `usage: bash scripts/build_ps4.sh ...` | The ROM's name is different, or it isn't in the folder. Type `ls` to see the exact name and keep the quotes |
| `This isn't a ROM New Blitz can use` | You need NFL Blitz 2000, USA, v1.0 or v1.1 |
| `FAILED. The end of ...` | Run it again. If it stops in the same place, open an issue and paste what it shows |
| `Killed`, or the computer freezes | Not enough memory. Run `JOBS=1 bash scripts/build_ps4.sh "your ROM.zip"` |
| The PS4 doesn't list the `.pkg` | The stick has to be exFAT and the file must not be inside a folder |
| The game closes or stays black | Open an issue with the files below |

[Open an issue](https://github.com/livefilesinfo-sys/new-blitz-ps4/issues) with your PS4 model, firmware, what happened and whether it happens every time. For a crash, add these from `/data/blitzrecomp/`: `boot.log`, `boot-trace.log`, `crash.log` and `Blitz2026Recompiled/blitz.log`. Say which version you built, and keep the `.elf` from your `out` folder: it turns the addresses in `crash.log` into names. **Don't attach your ROM, the `.pkg` or the `.elf`.**

## Do I lose my saves when I update?

No. Settings and saves are in `/data/blitzrecomp`, and installing a newer `.pkg` over the old one doesn't touch that folder. To be safe, copy the folder to your computer first.

## What is different from the PS5 version

- **Screen:** 1920x1080.
- **Graphics:** the same renderer (RT64 on Vulkan), on [ps4-kit](https://github.com/iHaiDeeZ/ps4-kit)'s build of Mesa's RADV driver for the PS4. Prepared shaders are kept, so later starts are faster.
- **Controllers:** a new driver with one DualShock 4 for each signed-in user. They can be connected and disconnected while playing.
- **Left out:** Creator Mode (the clip recorder) and mods.
- **Downloads:** no automatic add-ons, rosters or uniforms, as explained above.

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

## What's in here

| Path | |
|---|---|
| `scripts/build_ps4.sh` | builds everything and makes the `.pkg` |
| `patches/newblitz.patch` | the PS4 layer of New Blitz: start-up, memory, network, logs, packaging |
| `patches/plume.patch`, `rt64.patch` | the picture on the PS4's screen |
| `patches/sdl2.patch` | PS4 controllers and sound |
| `patches/recompfrontend.patch`, `sljit.patch` | small compile fixes |
| [TESTING.md](TESTING.md) | what was tested and what wasn't |

## Credits and licenses

- **New Blitz**: the [Blitz Recomp team](https://github.com/blitzrecomp/newblitz). Nearly everything here is their work
- **N64: Recompiled, RT64 and RecompFrontend**: Mr-Wiseguy, Dario and contributors
- **ps4-kit**: iHaiDeeZ. **RADV**: the Mesa team
- **OpenOrbis**, **PacBrew** and **LibOrbisPkg** (maxton): the open PS4 toolchain and package tools
- **SDL**: Sam Lantinga and contributors. The PS4 sound driver comes from PacBrew's SDL port

The New Blitz changes are under [GPL-3.0](LICENSE), like New Blitz itself. The SDL patch keeps SDL's zlib license. Everything the script downloads keeps its own license.

Free, not for sale. This is an unofficial port, so please don't report its problems to the New Blitz team. Not affiliated with or endorsed by them, the NFL, NFLPA, Midway, Warner Bros., Nintendo or Sony. All trademarks belong to their owners.
