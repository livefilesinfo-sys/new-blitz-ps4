# The ready-made parts

Almost everything in the PS4 app is open source and the same for everyone: New Blitz's own program, its graphics, the PS4 graphics driver, sound and controllers. Only a small part is made from your ROM. Since version 1.2.0 the builder downloads the first kind ready-made (about 24 MB) and builds only the second kind on your computer.

## What's in them, and what isn't

- **GitHub makes them**, not a person: [this job](.github/workflows/prebuilt.yml) builds them from this repo's patches and public source code at fixed versions. Each run's log is under **Actions**.
- **No game code.** GitHub's computer has no ROM. The files that use the game's code are listed in `ROM_SOURCES` in [`scripts/prebuilt.py`](scripts/prebuilt.py), and the job stops if any other file does.
- **They can't change quietly.** `scripts/prebuilt.txt` has the address and the SHA-256 of the exact file, and the builder refuses any other.
- **Same result.** A build with them and a full build gave the same app, byte for byte, when both used the same folder name.

## What your computer still does

It turns your ROM into code with [N64Recomp](https://github.com/N64Recomp/N64Recomp), compiles that code and the few New Blitz files that use it, puts the app together and packs it with the add-ons.

## Building everything yourself

Put `PREBUILT=no` in front of the line. It needs more tools, about 15 GB, and 30 minutes to two hours:

```
sudo apt update && sudo apt install -y git make curl unzip cmake ninja-build clang clang-20 lld-20 llvm-20 glslang-tools dotnet-sdk-8.0 golang-go flex bison zstd python3-venv pkg-config libdrm-dev nasm xvfb mesa-vulkan-drivers libsdl2-2.0-0 libfreetype6 libvulkan1
PREBUILT=no bash scripts/build_ps4.sh "NFL Blitz 2000 (USA).zip"
```

## After changing a patch

1. Run **Actions → Ready-made parts** with a new name, such as `parts-1.3.0`.
2. Put the new file's address and SHA-256 (in the release's `SHA256SUMS`) in `scripts/prebuilt.txt`.
