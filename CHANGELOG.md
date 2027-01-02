# Changelog

Newest first. Versions without `-beta` are stable.

## Unreleased

**Still to check**
- [ ] Texture packs (`.rtz`)
- [ ] Two or more controllers, and phone controllers
- [ ] Save states, Redo Play, and saves after an update
- [ ] Long sessions
- [ ] A PS4 Pro, and other PS4 models and firmwares

## 1.3.0 - 2027-01-01

Played on a real PS4 while streaming to YouTube: the sound is there and the menu opens. On January 2, 2027 it was streamed for 45 minutes with OrbisCast v01.20.

**Added**
- Streaming with [OrbisCast](https://github.com/livefilesinfo-sys/orbiscast): the game's sound goes into the stream, and its menu opens over the game. GoldHEN can't load plugins into New Blitz by itself, so the app loads OrbisCast's plugin when it is installed. Nothing changes without it. To turn it off, create `/data/blitzrecomp/stream_plugin.off` on the PS4.

**Changed**
- Computers that already built everything themselves use the ready-made parts too, because only that build has the change above so far. `PREBUILT=no` still builds everything here, without it.

## 1.2.0 - 2027-01-01

Only the builder changed. The PS4 app is the same as in 1.1.0.

**Changed**
- **The first build takes minutes instead of up to two hours.** The parts that aren't made from the game are downloaded ready-made, and only the game's code is built on your computer. On the test computer the build went from over 30 minutes to a minute and a half.
- It needs about 8 GB of space instead of 15, and downloads far less.
- GitHub makes the ready-made parts from public source code, without a ROM. [How that works](PREBUILT.md)
- If they can't be downloaded, the builder can still build everything itself.

## 1.1.1 - 2027-01-01

Only the builder changed. The PS4 app is the same as in 1.1.0.

**Fixed**
- The builder stopped at step 6 of 8 on a new Ubuntu, which is every first-time Windows computer. It needed zlib's header files and didn't say so. It now uses its own.
- When a step failed, the reason could be missing. It is now shown, and saved in `problem.txt`.

If 1.1.0 stopped at step 6, download this version and run it. It goes on from there.

**Added**
- Installing over FTP is in the readme and in the builder's last message.

## 1.1.0 - 2027-01-01

Played on a real PS4, where everything is reported as working great.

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
