#!/usr/bin/env python3
"""Checks New Blitz's downloaded add-ons against the newest list and gathers them for the PS4 package.

  collect_addons.py --build 1388 --out <setup folder> --app <New Blitz app folder> [--app <another one>]
                    [--mine <folder with extra add-ons and mods>] [--rom <blitz.z64>]

The first --app folder has just been brought up to date (get_addons.sh), and its catalog.json is the newest list. Every
pak's files are checked against the hashes in its pak.json, and its version against the list. Exit code 3: something on
the list is missing or older.
"""
import argparse, hashlib, json, pathlib, shutil, sys, zipfile

SEASON = "season2026"
# An app folder's own add-ons, besides the paks (New Blitz's Add-Ons tab puts them in these).
PARTS = ("packs", "uniforms", "art", "announcer", "rules")


def sha256(data):
    return hashlib.sha256(data).hexdigest()


def read_json(path):
    try:
        value = json.loads(path.read_text("utf-8"))
        return value if isinstance(value, dict) else {}
    except (OSError, ValueError):
        return {}


def newest_entries(catalog, build):
    """{pak id: its newest entry this build can read}, chosen as New Blitz does (season_pak.cpp, catalog_entries)."""
    found = {}
    for name, entry in catalog.get("paks", {}).items():
        if not entry.get("available", True):
            continue
        best = dict(entry)
        level = -1
        for newer in entry.get("newer", []):
            needs = newer.get("min_build", 0)
            if "file" in newer and level < needs <= build:
                level = needs
                best.update(newer)
        if best.get("min_build", 0) <= build:
            found[name] = best
    return found


def good_pak(folder, build):
    """(version, why not) of an unpacked pak: every file must be the one pak.json lists."""
    manifest = read_json(folder / "pak.json")
    if manifest.get("format") != "blitz-pak/1" or manifest.get("id") != folder.name or not manifest.get("files"):
        return "", "its pak.json can't be read"
    if manifest.get("min_build", 0) > build:
        return "", f"it needs New Blitz build {manifest['min_build']}"
    for name, want in manifest["files"].items():
        path = folder / name
        if ".." in name or not path.is_file() or sha256(path.read_bytes()) != want:
            return "", f"{name} is missing or damaged"
    return manifest.get("version", ""), ""


def write_pak(folder, out):
    """The unpacked pak as the .nbpak file New Blitz installs, always the same bytes for the same files."""
    names = ["pak.json"] + sorted(read_json(folder / "pak.json")["files"])
    with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
        for name in names:
            info = zipfile.ZipInfo(name, (2026, 1, 1, 0, 0, 0))
            info.compress_type = zipfile.ZIP_DEFLATED
            z.writestr(info, (folder / name).read_bytes())


def has_files(folder):
    return folder.is_dir() and any(p.is_file() for p in folder.rglob("*"))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--build", type=int, required=True)
    ap.add_argument("--out", type=pathlib.Path, required=True)
    ap.add_argument("--app", type=pathlib.Path, action="append", default=[])
    ap.add_argument("--mine", type=pathlib.Path)
    ap.add_argument("--rom", type=pathlib.Path)
    a = ap.parse_args()
    apps = [p for p in a.app if p.is_dir()]
    shutil.rmtree(a.out, ignore_errors=True)
    (a.out / "paks").mkdir(parents=True)
    (a.out / "addons").mkdir()
    behind = []

    catalog = newest_entries(read_json(apps[0] / "paks" / "catalog.json"), a.build) if apps else {}
    for name in sorted(catalog, key=lambda n: (n != SEASON, n)):
        entry = catalog[name]
        title, want = entry.get("title", name), entry.get("version", "")
        reason = "it wasn't downloaded"
        for app in apps:
            folder = app / "paks" / name
            if not folder.is_dir():
                continue
            version, wrong = good_pak(folder, a.build)
            if wrong:
                reason = wrong
                continue
            if version != want or read_json(app / "paks" / f"{name}.origin.json").get("sha256") != entry.get("sha256"):
                reason = f"only version {version} is here"
                continue
            whole = app / "paks" / f"{name}.nbpak"  # New Blitz keeps the season's file as it was downloaded
            out = a.out / "paks" / f"{name}.nbpak"
            if whole.is_file() and sha256(whole.read_bytes()) == entry.get("sha256"):
                shutil.copyfile(whole, out)
            else:
                write_pak(folder, out)
            print(f"   {title} {version}: newest")
            break
        else:
            print(f"   {title} {want}: {reason}")
            behind.append(name)

    # Weekly rosters: the newest week of any folder, with the player photos that are already here.
    def updated(app):
        return read_json(app / "rosters" / "manifest.json").get("updated", "")
    have = [p for p in apps if updated(p) and (p / "rosters" / "players.json").is_file()]
    if have:
        newest = max(have, key=updated)
        source, out = newest / "rosters", a.out / "rosters"
        (out / "lineups").mkdir(parents=True)
        (out / "faces").mkdir()
        for name in ("manifest.json", "players.json", "skill.json"):
            if (source / name).is_file():
                shutil.copyfile(source / name, out / name)
        for path in sorted((source / "lineups").glob("*.json")):
            shutil.copyfile(path, out / "lineups" / path.name)
        for app in apps:
            for path in sorted((app / "rosters" / "faces").glob("*.jpg")):
                shutil.copyfile(path, out / "faces" / path.name)
        manifest = read_json(source / "manifest.json")
        print(f"   Rosters: {manifest.get('latest', '?')}, made {updated(newest)}")
    elif SEASON in catalog:
        print("   Rosters: none downloaded")
        behind.append("rosters")

    # The player's own: what they put in the folder, then what they added to New Blitz on this computer.
    own = 0
    if a.mine and a.mine.is_dir():
        for path in sorted(a.mine.iterdir()):
            if path.name.startswith(".") or path.name.upper().startswith("READ ME") or path.name.lower() == "desktop.ini":
                continue
            to = a.out / "addons" / path.name
            shutil.copytree(path, to) if path.is_dir() else shutil.copyfile(path, to)
            print(f"   Yours: {path.name}")
            own += 1
    for number, app in enumerate(apps):
        merged = a.out / "addons" / f"from-computer-{number + 1}"
        for part in PARTS:
            if has_files(app / part):
                shutil.copytree(app / part, merged / part)
                print(f"   Yours, from New Blitz on this computer: {part}")
                own += 1
        for path in sorted((app / "mods").glob("*.rtz")):
            if not (a.out / "addons" / path.name).exists():
                shutil.copyfile(path, a.out / "addons" / path.name)
                print(f"   Yours, from New Blitz on this computer: {path.name}")
                own += 1
    if not own:
        print("   No extra add-ons or mods of your own")

    if a.rom:
        shutil.copyfile(a.rom, a.out / "blitz.z64")
    for folder in sorted((p for p in a.out.rglob("*") if p.is_dir()), reverse=True):
        if not any(folder.iterdir()):
            folder.rmdir()
    # The mark the PS4 app keeps, so each set is taken in once: a hash of everything here.
    mark = hashlib.sha256()
    for path in sorted(p for p in a.out.rglob("*") if p.is_file()):
        mark.update(path.relative_to(a.out).as_posix().encode() + b"\0" + hashlib.sha256(path.read_bytes()).digest())
    (a.out / "builder_done").write_text(mark.hexdigest() + "\n")
    if not catalog:
        print("   The list of add-ons wasn't downloaded")
        behind.append("catalog")
    return 3 if behind else 0


if __name__ == "__main__":
    sys.exit(main())
