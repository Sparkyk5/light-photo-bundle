"""Pack the two app disk images into the built installer app and make the final zip.

Usage (from the project folder, on Windows or Mac):
    python scripts/pack.py <download zip or .app folder> [output zip]

The GitHub build produces "LightPhotoBundleSetup-build.zip" (the app without
the DMGs, because GitHub rejects files over 100 MB). This script adds both
DMGs to Contents/Resources and writes a zip that is ready to send to her.

The output name (LightPhoto-Bundle-Setup.zip) has no spaces or plus signs, so
it works as a GitHub Release asset and the website download link can use it.
"""
import io
import os
import shutil
import stat
import sys
import zipfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
APP_NAME = "Light+Photo Bundle Setup.app"
EXEC_NAME = "LightPhotoBundleSetup"
DMGS = [
    ("lightcraft-0.23.0-macos-universal.dmg", "lightcraft.dmg"),
    ("photocraft-0.24.6-macos-universal.dmg", "photocraft.dmg"),
]
RELEASE_NAME = "LightPhoto-Bundle-Setup.zip"
DEFAULT_OUT = os.path.join(ROOT, "dist", RELEASE_NAME)


def fail(message):
    print("ERROR:", message)
    sys.exit(1)


def add_file(zf, zinfo, path):
    """Stream a file from disk into the zip with our own ZipInfo (keeps mode/name)."""
    zinfo.file_size = os.path.getsize(path)
    with open(path, "rb") as source, zf.open(zinfo, "w") as target:
        shutil.copyfileobj(source, target, 1024 * 1024)


def from_zip(zf):
    """Yield (name, data, is_path, is_dir, mode) from an open ZipFile."""
    for info in zf.infolist():
        name = info.filename.replace("\\", "/")
        raw_mode = info.external_attr >> 16
        if name.endswith("/"):
            yield (name.rstrip("/"), None, False, True, stat.S_IFDIR | 0o755)
        elif stat.S_ISLNK(raw_mode):
            yield (name, zf.read(info), False, False, stat.S_IFLNK | 0o777)
        else:
            exec_bit = bool(raw_mode & 0o111)
            yield (name, zf.read(info), False, False, stat.S_IFREG | (0o755 if exec_bit else 0o644))


def open_source_zip(path):
    """Open the zip. If it is the GitHub artifact wrapper (it holds one inner zip), open that."""
    zf = zipfile.ZipFile(path)
    names = zf.namelist()
    if not any(APP_NAME in n for n in names):
        nested = [n for n in names if n.lower().endswith(".zip")]
        if len(nested) == 1:
            data = zf.read(nested[0])
            zf.close()
            return zipfile.ZipFile(io.BytesIO(data))
    return zf


def from_folder(path):
    path = os.path.abspath(path)
    base = os.path.basename(path.rstrip("/\\"))
    yield (base, None, False, True, stat.S_IFDIR | 0o755)
    for current, dirs, files in os.walk(path):
        rel_dir = os.path.relpath(current, path)
        prefix = base if rel_dir == "." else base + "/" + rel_dir.replace(os.sep, "/")
        for d in sorted(dirs):
            name = prefix + "/" + d
            yield (name, None, False, True, stat.S_IFDIR | 0o755)
        for f in sorted(files):
            full = os.path.join(current, f)
            name = prefix + "/" + f
            yield (name, full, True, False, stat.S_IFREG | 0o644)


def final_mode(name, is_dir, mode):
    if is_dir:
        return stat.S_IFDIR | 0o755
    if stat.S_ISLNK(mode):
        return stat.S_IFLNK | 0o777
    if "/Contents/MacOS/" in name:
        return stat.S_IFREG | 0o755
    return stat.S_IFREG | (0o755 if (mode & 0o111) else 0o644)


def main():
    if len(sys.argv) < 2:
        print(__doc__)
        sys.exit(1)
    src = sys.argv[1]
    out = sys.argv[2] if len(sys.argv) > 2 else DEFAULT_OUT
    if not os.path.exists(src):
        fail("input not found: " + src)

    if os.path.isfile(src):
        source_zip = open_source_zip(src)
        try:
            entries = list(from_zip(source_zip))
        finally:
            source_zip.close()
    else:
        entries = list(from_folder(src))
    names = {e[0] for e in entries}
    if APP_NAME not in names and (APP_NAME + "/Contents/Info.plist") not in names:
        fail("the input does not contain '" + APP_NAME + "'")

    for app_dmg, _ in DMGS:
        dmg_path = os.path.join(ROOT, app_dmg)
        if not os.path.exists(dmg_path):
            fail("missing disk image: " + app_dmg)

    os.makedirs(os.path.dirname(os.path.abspath(out)), exist_ok=True)
    tmp_out = out + ".part"
    total = 0
    with zipfile.ZipFile(tmp_out, "w", allowZip64=True) as zf:
        all_entries = list(entries)
        for app_dmg, dest in DMGS:
            dmg_path = os.path.join(ROOT, app_dmg)
            all_entries.append((APP_NAME + "/Contents/Resources/" + dest, dmg_path, True, False, stat.S_IFREG | 0o644))

        written = set()
        for name, data, is_path, is_dir, mode in all_entries:
            if name in written:
                continue
            written.add(name)
            zinfo = zipfile.ZipInfo(name + ("/" if is_dir else ""), date_time=(2026, 12, 23, 12, 0, 0))
            zinfo.create_system = 3  # Unix, so macOS keeps the permissions
            final = final_mode(name, is_dir, mode)
            zinfo.external_attr = (final << 16) | (0x10 if is_dir else 0)
            if is_dir:
                zinfo.compress_type = zipfile.ZIP_STORED
                zf.writestr(zinfo, b"")
                continue
            size = os.path.getsize(data) if is_path else len(data)
            total += size
            if name.endswith(".dmg"):
                zinfo.compress_type = zipfile.ZIP_STORED
            else:
                zinfo.compress_type = zipfile.ZIP_DEFLATED
            if is_path:
                add_file(zf, zinfo, data)
            else:
                zf.writestr(zinfo, data)

    os.replace(tmp_out, out)
    size_mb = os.path.getsize(out) / (1024 * 1024)
    print("Done:", out)
    print("Size: %.0f MB" % size_mb)
    print("Next: attach this zip to a GitHub Release with the exact name:")
    print("  " + RELEASE_NAME)
    print("Then the website download button works (see site/app.js for the repo name).")


if __name__ == "__main__":
    main()
