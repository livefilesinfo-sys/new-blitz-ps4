# Changelog

Newest first. Versions without `-beta` are stable.

## Unreleased

**Still to check**
- [ ] The 2026 Season and league add-ons, copied by hand
- [ ] Two or more controllers, and phone controllers
- [ ] Save states, Redo Play, and saves after an update
- [ ] Long sessions
- [ ] A PS4 Pro, and other PS4 models and firmwares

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
