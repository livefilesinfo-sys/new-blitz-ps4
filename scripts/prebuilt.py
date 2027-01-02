#!/usr/bin/env python3
"""The ready-made parts: everything in the PS4 app that isn't made from the game.

  prebuilt.py pack <work folder> <ninja folder> <out.tar.zst> <id>   on GitHub's computer, which has no ROM: builds them and
                                                                     packs them with the commands the rest needs
  prebuilt.py build <work folder> <jobs>                             on yours: compiles the code made from your ROM, links
                                                                     the app and makes its eboot.bin

Only the files in ROM_SOURCES, and the recompiled functions, take in code made from the ROM. `pack` stops if any other
file does.
"""
import concurrent.futures, json, os, pathlib, re, shlex, subprocess, sys

ROM_SOURCES = ("src/main/register_overlays.cpp", "src/game/export_rom.cpp", "src/game/savestate.cpp", "src/game/adv_engine.cpp",
               "build/rsp/n_aspMain.cpp", "src/game/ss_runtime.c")
FUNCS = "build/engine32/savestate/RecompiledFuncs"
GENERATED = re.compile(r"/src/newblitz/(build/(engine32|rsp|syms|RecompiledFuncs|baserom)|rom/)")


def output(*command, **kw):
    return subprocess.run(command, check=True, stdout=subprocess.PIPE, text=True, **kw).stdout


def pack(work, app, out, build_id):
    newblitz = work / "src" / "newblitz"
    commands = output("ninja", "-C", str(app), "-t", "commands", "BlitzRecompiled").splitlines()
    commands = [c for c in commands if not c.startswith("ninja: ")]
    link = shlex.split(commands[-1].split(" && ")[1])
    assert link[0].endswith("ld.lld"), link[0]

    compile_ = {}
    for line in commands:
        match = re.search(r" -c (\S+)$", line)
        if not match or not match[1].startswith(str(newblitz) + "/"):
            continue
        name = match[1][len(str(newblitz)) + 1:]
        if name in ROM_SOURCES or name == f"{FUNCS}/funcs_0.c":
            compile_[name] = shlex.split(line)
    missing = set(ROM_SOURCES) | {f"{FUNCS}/funcs_0.c"}
    assert set(compile_) == missing, f"no command for {missing - set(compile_)}"
    rom_objects = {c[c.index("-o") + 1] for c in compile_.values()} | {"libRecompiledFuncs.a"}

    ours = [t for t in link if re.search(r"\.(obj|a|o)$", t)]
    targets = [t for t in ours if not t.startswith("/") and t not in rom_objects]
    # CMake has every file wait for the game's code, which isn't here. Nothing but ROM_SOURCES uses it (checked below).
    rules = app / "build.ninja"
    lines = rules.read_text().splitlines()
    for n, line in enumerate(lines):
        if line.startswith("build ") and " || " in line:
            needs, order = line.split(" || ", 1)
            lines[n] = needs + " || " + " ".join(t for t in order.split() if t != "libRecompiledFuncs.a")
    rules.write_text("\n".join(lines) + "\n")
    if subprocess.run(["ninja", "-C", str(app), "-j", os.environ.get("JOBS", "2"), *sorted(set(targets))]).returncode:
        sys.exit("error: the ready-made parts didn't build")
    for line in output("ninja", "-C", str(app), "-t", "deps").splitlines():
        if not line.startswith(" ") and line.strip():
            current = line.split(": #")[0]
        elif current not in rom_objects and GENERATED.search(line):
            sys.exit(f"{current} takes in {line.strip()}: it belongs in ROM_SOURCES")

    files = set()
    for token in ours + [t for t in link if t.endswith(".x")]:
        if token not in rom_objects:
            files.add(pathlib.Path(os.path.normpath(app / token)))
    # The headers the rest needs: clang lists them; the ones made from the ROM are only placeholders here.
    for command in compile_.values():
        listing = output(*[t for i, t in enumerate(command) if t not in ("-MD", "-c", "-o", "-MT", "-MF") and command[i - 1] not in ("-o", "-MT", "-MF")],
                         "-M", cwd=app)
        for name in listing.replace("\\\n", " ").split()[1:]:
            files.add(pathlib.Path(os.path.normpath(app / name)))
    for folder in ("openorbis/lib", "openorbis/include", "sysroot/include", "sysroot/libc-overlay", "openorbis/samples/piglet/sce_module", "tools/pkgtool"):
        files.update(p for p in (work / folder).rglob("*") if p.is_file())
    for name in ("openorbis/bin/create-fself", "openorbis/bin/create-gp4", "openorbis/bin/linux/create-fself", "openorbis/bin/linux/create-gp4",
                 "src/ps4-kit/scripts/make-pkg.sh", "src/ps4-kit/scripts/gp4-fix-dirs.py",
                 "src/newblitz/build/n64recomp/N64Recomp", "src/newblitz/build/n64recomp/RSPRecomp"):
        files.add(work / name)
    for folder in [*(work / "src").iterdir(), *(newblitz / "lib").rglob("*")]:
        if folder.is_dir():
            files.update(p for p in folder.iterdir() if p.is_file() and re.match(r"(LICENSE|COPYING|NOTICE|COPYRIGHT)", p.name, re.I))

    names = []
    for path in sorted(files):
        if work not in path.parents:
            continue  # the computer's own (clang's headers)
        name = str(path.relative_to(work))
        if name.startswith("src/newblitz/") and not name.startswith(("src/newblitz/lib/", "src/newblitz/build/n64recomp/")):
            continue  # New Blitz's own files come with its source
        assert path.is_file(), path
        names.append(name)

    for name in names:  # Mesa's libraries only point at their object files: make them whole
        path = work / name
        if path.suffix == ".a" and path.read_bytes()[:7] == b"!<thin>":
            whole = path.with_suffix(".whole")
            whole.unlink(missing_ok=True)
            subprocess.run(["llvm-ar-20", "qcsL", str(whole), str(path)], check=True)
            assert whole.read_bytes()[:7] == b"!<arch>", path
            whole.replace(path)

    # Not inside an object's own name (CMakeFiles/BlitzRecompiled.dir/home/...): that stays as it was packed.
    plain = lambda command: [re.sub(r"^(-[A-Za-z]+)?" + re.escape(str(work)) + "/", r"\1@W@/", t) for t in command]
    data = {"id": build_id, "compile": {k: plain(v) for k, v in compile_.items()}, "link": plain(link)}
    (work / "prebuilt.json").write_text(json.dumps(data, indent=1))
    (work / "prebuilt.list").write_text("\n".join(names + ["prebuilt.json"]) + "\n")
    subprocess.run(["tar", "--sort=name", "--owner=0", "--group=0", "-I", "zstd -19 -T0", "-cf", str(out), "-C", str(work), "-T", str(work / "prebuilt.list")], check=True)
    print(f"{len(names)} files, {out.stat().st_size / 1e6:.0f} MB")


def stream_plugin_command(template, source):
    """The command for one of the game's files, for ps4_stream_plugin.c instead. Its source is the last word."""
    command, words = [], iter(template[:-1])
    for word in words:
        if word in ("-MT", "-MF", "-o"):
            next(words)
        elif word != "-MD":
            command.append(word)
    return command[:-1] + ["-o", "ps4_stream_plugin.obj", "-c", str(source)]


def build(work, jobs):
    data = json.loads((work / "prebuilt.json").read_text())
    app, newblitz = work / "build" / "app", work / "src" / "newblitz"
    here = lambda command: [t.replace("@W@", str(work)) for t in command]

    todo = [here(c) for name, c in data["compile"].items() if not name.startswith(FUNCS)]
    template = here(data["compile"][f"{FUNCS}/funcs_0.c"])
    sources = sorted((newblitz / FUNCS).glob("*.c"))
    assert len(sources) > 10, "the game's code wasn't made"
    todo += [[t.replace("funcs_0.c", s.name) for t in template] for s in sources]
    objects = [c[c.index("-o") + 1] for c in todo]
    for name in objects:
        (app / name).parent.mkdir(parents=True, exist_ok=True)

    def one(command):
        done = subprocess.run(command, cwd=app, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
        return done.returncode, command[-1], done.stdout
    with concurrent.futures.ThreadPoolExecutor(jobs) as pool:
        for code, name, said in pool.map(one, todo):
            print(name, flush=True)
            if code:
                sys.exit(f"{said}\nerror: {name} didn't compile")
    # Not in the ready-made parts: see ps4_stream_plugin.c.
    plugin = pathlib.Path(__file__).resolve().with_name("ps4_stream_plugin.c")
    code, name, said = one(stream_plugin_command(template, plugin))
    if code:
        sys.exit(f"{said}\nerror: {name} didn't compile")
    library = app / "libRecompiledFuncs.a"
    library.unlink(missing_ok=True)
    functions = [o for o in objects if o.startswith("CMakeFiles/RecompiledFuncs.dir/")]
    subprocess.run(["llvm-ar-20", "qc", library.name, *sorted(functions, key=lambda o: (o.endswith("ss_runtime.c.obj"), o))], cwd=app, check=True)
    subprocess.run(["llvm-ranlib-20", library.name], cwd=app, check=True)
    link = here(data["link"])
    link.insert(link.index("--start-group"), "--wrap=sceAudioOutInit")
    link.insert(link.index("libRecompiledFuncs.a"), "ps4_stream_plugin.obj")
    if subprocess.run(["ld.lld-20", *link[1:]], cwd=app).returncode:
        sys.exit("error: the app didn't link")

    eboot = app / "BlitzRecompiled_eboot"
    eboot.mkdir(exist_ok=True)
    oelf = eboot / "BlitzRecompiled.oelf"
    subprocess.run([str(work / "openorbis/bin/create-fself"), f"-in={app / 'BlitzRecompiled'}", f"-out={oelf}", "--eboot", str(eboot / "eboot.bin"),
                    "--paid", "0x3800000000000035", "--authinfo", AUTHINFO], check=True, env={**os.environ, "OO_PS4_TOOLCHAIN": str(work / "openorbis")})
    # As ps4-kit's check-oelf.cmake: create-fself sometimes writes the data segment twice, and the PS4 refuses that.
    segments = re.findall(r"^ *LOAD +.* RW  .*$", output("llvm-readelf-20", "-l", "-W", str(oelf)), re.M)
    if len(segments) != 1:
        sys.exit(f"error: the app has {len(segments)} read-write segments instead of 1")


AUTHINFO = "000000000000000000000000001C004000FF000000000080000000000000000000000000000000000000008000400040000000000000008000000000000000080040FFFF000000F000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000"

if __name__ == "__main__":
    work = pathlib.Path(sys.argv[2]).resolve()
    if sys.argv[1] == "pack":
        pack(work, pathlib.Path(sys.argv[3]).resolve(), pathlib.Path(sys.argv[4]), sys.argv[5])
    else:
        build(work, int(sys.argv[3]))
