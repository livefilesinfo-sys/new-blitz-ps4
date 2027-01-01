# Testing

What was tested, how, and what was not. Last updated 2027-01-01, 1.2.0.

## On a real PS4

Versions 1.0.0 and 1.1.0. The app in 1.1.1 and 1.2.0 is the same as in 1.1.0.

| Check | Result |
|---|---|
| Install the `.pkg` with GoldHEN, copied over FTP, and start it | works |
| Playing 1.0.0 | reported as running great by the owner of this repo |
| Playing 1.1.0, with Creator Mode and the add-ons in the package | reported as "everything is working great" by the owner of this repo. There are no separate results for each feature |
| Creator Mode, a full game recorded at 1080p | no issues reported, and the clip was about 1 GB |
| Add-Ons, **Check** | can't download: the build has no server address (see the [readme](README.md#add-ons-and-mods)) |

One console. No frame rates were measured.

## On a computer

Version 1.2.0.

| Check | Result |
|---|---|
| The full build (`PREBUILT=no`) on a clean Ubuntu 24.04, with only the tools the Windows builder installs and a v1.0 ROM | builds from an empty folder. The first try stopped at step 6 as on Windows, and after the fix it went on from there to the end |
| The Windows builder on a real Windows computer | 1.1.1 is reported as working by the owner of this repo |
| The fast build on another clean Ubuntu 24.04, with only the tools the Windows builder now installs, in a folder with a space in its name | 1 minute 27 seconds after the tools were installed |
| The ready-made parts GitHub made (`parts-1.2.0`) | build the app in 1 minute 30 seconds, with the same functions, order and sizes as the full build |
| Fast build against full build | the same app, byte for byte, when both used the same folder name |
| Functions and files of the result | the same as in the hand-made package for the PS4 |
| Getting the newest add-ons | New Blitz's own Linux app downloaded all four paks and the rosters, and the check passed. This was against a copy of the add-ons on a local test server, because the test computer can't reach the real one |
| An add-on server that doesn't answer | the builder stops and says so |
| Functions the app takes from the PS4's system | every one is in the system library stubs |
| The package's checksums and signatures (LibOrbisPkg) | all correct |
| The Windows builder's script | no errors in PowerShell 7 on Linux, with stand-ins for Windows and Ubuntu. Paths with spaces and apostrophes work |
| Creator Mode's encoder speed | 720p took 7 ms a frame on one core of a server, which isn't a PS4 |

The app can't run on a computer, so nothing about the game itself was tested there.

## Not tested

- The fast Windows builder (1.2.0) on a real Windows computer
- Creator Mode's exact frame rate while recording
- The ROM from inside the package on a PS4 (the tested package had only the add-ons and rosters in it)
- The **Add…** button and texture packs on a PS4
- The build on Linux Mint
- Two to four controllers, phone controllers, sending the ROM from a phone
- Save states, Redo Play, and saves after updating
- A v1.1 ROM
- PS4 Pro and other firmwares
