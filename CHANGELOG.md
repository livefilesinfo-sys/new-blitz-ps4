# Changelog

Newest first. Versions without `-beta` are stable.

## Unreleased

**Still to check**
- [ ] Creator Mode on a PS4: speed, picture, sound, and getting the clips
- [ ] Add-ons that come inside the package
- [ ] The Windows builder on a computer that never had Ubuntu
- [ ] Texture packs (`.rtz`)
- [ ] Two or more controllers, and phone controllers
- [ ] Save states, Redo Play, and saves after an update
- [ ] Long sessions
- [ ] A PS4 Pro, and other PS4 models and firmwares

## 1.1.0 - 2027-01-01

Built and checked on a computer. Not played on a PS4 yet.

**Added**
- **Double-click builder for Windows.** It sets up everything, asks for your ROM and leaves the finished package in a folder.
- The **newest add-ons and weekly rosters** are downloaded first, checked against New Blitz's current list, and built into your package with your ROM. No FTP needed.
- **Creator Mode**, the clip recorder, at 540p, 720p or 1080p.
- **Mods:** RT64 texture packs, and a folder for your own add-ons.
- **Add…** in the Add-Ons tab installs everything in `/data/blitzrecomp/addons`.

**Fixed**
- Add-ons could be refused or ignored. The 1.0.0 build called itself build 1, and add-ons ask for build 593 or newer. It now has New Blitz 1.1.8's own number, 1388. If you built 1.0.0, build this version.

## 1.0.0 - 2026-12-31

First version. Played on a real PS4, where it runs well.

**Added**
- New Blitz (commit `bc8952c`) as a native PS4 app at 1080p, ported from its PS5 version.
- PS4 controller driver: one DualShock 4 for each signed-in user, connected or disconnected at any time.
- PS4 sound, network, logs and crash log.
- Prepared shaders are kept between starts.
- One script that builds the app from your own ROM.

**Left out**
- Creator Mode and mods.
- Automatic add-on and roster downloads. The public New Blitz source has no server address. The readme explains how to copy add-ons by hand.
