# Testing

What was tested, how, and what was not. Last updated 2027-01-01, 1.1.0.

## On a real PS4

Versions 1.0.0 and 1.1.0.

| Check | Result |
|---|---|
| Install the `.pkg` with GoldHEN, copied over FTP, and start it | works |
| Playing 1.0.0 | reported as running great by the owner of this repo |
| Playing 1.1.0, with Creator Mode and the add-ons in the package | reported as "everything is working great" by the owner of this repo. There are no separate results for each feature |
| Creator Mode, a full game recorded at 1080p | no issues reported, and the clip was about 1 GB |
| Add-Ons, **Check** | can't download: the build has no server address (see the [readme](README.md#add-ons-and-mods)) |

One console. No frame rates were measured.

## On a computer

Version 1.1.0.

| Check | Result |
|---|---|
| The whole Linux script, in a folder with a space in its name, over a 1.0.0 work folder, with a v1.0 ROM | builds. New Blitz itself was built again from fresh sources; the toolchain and Mesa were kept from the 1.0.0 test, which started from an empty folder |
| Functions and files of the result | the same as in the hand-made package for the PS4 |
| Getting the newest add-ons | New Blitz's own Linux app downloaded all four paks and the rosters, and the check passed. This was against a copy of the add-ons on a local test server, because the test computer can't reach the real one |
| An add-on server that doesn't answer | the builder stops and says so |
| Functions the app takes from the PS4's system | every one is in the system library stubs |
| The package's checksums and signatures (LibOrbisPkg) | all correct |
| The Windows builder's script | no errors in PowerShell 7 on Linux, with stand-ins for Windows and Ubuntu. Paths with spaces and apostrophes work |
| Creator Mode's encoder speed | 720p took 7 ms a frame on one core of a server, which isn't a PS4 |

The app can't run on a computer, so nothing about the game itself was tested there.

## Not tested

- The Windows builder on a real Windows computer, including setting up Ubuntu
- Creator Mode's exact frame rate while recording
- The ROM from inside the package on a PS4 (the tested package had only the add-ons and rosters in it)
- The **Add…** button and texture packs on a PS4
- The build on Linux Mint
- Two to four controllers, phone controllers, sending the ROM from a phone
- Save states, Redo Play, and saves after updating
- A v1.1 ROM
- PS4 Pro and other firmwares
