# Testing

What was tested, how, and what was not. Last updated 2026-12-31, 1.0.0.

## On a real PS4

| Check | Result |
|---|---|
| Install the `.pkg` with GoldHEN and start it | works |
| Playing the game | reported as running great by the owner of this repo |
| Add-Ons, **Check** | can't download: the build has no server address (see the [readme](README.md#add-ons-the-2026-season-and-other-leagues)) |

One console. No frame rates were measured.

## On a computer

| Check | Result |
|---|---|
| The whole script, from an empty folder, with a v1.0 ROM | builds, and the result has the same functions and files as the app played on the PS4. Stopping it and running it again also works |
| Functions the app takes from the PS4's system | every one is in the system library stubs |
| The package's checksums and signatures (LibOrbisPkg) | all correct |

The app can't run on a computer, so nothing about the game itself was tested there.

The app played on the PS4 was built by hand from the same source, before this script existed. Since then only the declaration of one sound function was corrected, which doesn't change what it does.

## Not tested

- The build on a fresh Windows computer with WSL, or on Linux Mint
- Add-ons copied by hand
- Two to four controllers, phone controllers, sending the ROM from a phone
- Save states, Redo Play, and saves after updating
- A v1.1 ROM
- PS4 Pro and other firmwares
