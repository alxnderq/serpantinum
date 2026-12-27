"""Usage: python3 src/scripts/launcher/files_by_type.py ID QUERY.

ID is Favorites, Folders, Documents, Images, Videos, Audio, Code, Archives or Other.
Only Favorites reads stdin (a JSON array of absolute paths). stdout is a JSON
array of {name, path, isDir} objects, with at most 40 entries.
"""

import json
import os
from pathlib import Path
import stat
import sys


LIMIT = 40
ROOTS = ("", "Desktop", "Documents", "Downloads", "Pictures", "Videos", "Music")
SKIP_DIRS = {"node_modules", "target", "build"}
EXTENSIONS = {
    "Documents": "txt md pdf doc docx odt xls xlsx ods ppt pptx odp rtf csv tsv",
    "Images": "png jpg jpeg webp gif svg heic heif avif bmp ico tif tiff",
    "Videos": "mp4 mkv webm avi mov m4v mpg mpeg wmv",
    "Audio": "mp3 wav flac ogg m4a aac opus aiff wma",
    "Code": "js ts jsx tsx qml py sh bash rs c cpp h hpp json html css nix xml yaml yml toml",
    "Archives": "zip tar gz xz 7z rar bz2 tgz zst",
}
BY_EXTENSION = {ext: category for category, extensions in EXTENSIONS.items() for ext in extensions.split()}
CATEGORIES = EXTENSIONS.keys() | {"Favorites", "Folders", "Other"}


def file_category(name, is_dir):
    if is_dir:
        return "Folders"
    _, dot, extension = name.rpartition(".")
    return BY_EXTENSION.get(extension.lower(), "Other") if dot else "Other"


def has_directory_link(directory):
    path = Path(directory)
    try:
        return any(part.is_symlink() for part in (*reversed(path.parents), path))
    except OSError:
        return True


def walk(home, include_dirs):
    if not home or has_directory_link(home):
        return
    for name in ROOTS:
        root = os.path.join(home, name) if name else home
        if os.path.islink(root):
            continue  # os.walk does not follow child symlinks, but accepts a symlink as its root.
        for directory, dirs, files in os.walk(root):
            dirs[:] = [d for d in dirs if not d.startswith(".") and d not in SKIP_DIRS]
            # Like core, emit this level's directories before files, then walk children in native order.
            if include_dirs:
                for d in dirs:
                    yield d, os.path.join(directory, d), True
            for f in files:
                if not f.startswith("."):
                    yield f, os.path.join(directory, f), False
            if len(Path(directory).relative_to(root).parts) >= 2:
                dirs.clear()


def path_matches(name, prefix):
    return (prefix.startswith(".") or not name.startswith(".")) and prefix in name.lower()


def complete(category, directory, prefix):
    if has_directory_link(directory):
        return
    try:
        with os.scandir(directory) as entries:
            for entry in entries:
                if path_matches(entry.name, prefix):
                    try:
                        is_dir = entry.is_dir()
                    except OSError:
                        continue
                    if file_category(entry.name, is_dir) == category:
                        yield entry.name, entry.path, is_dir
    except OSError:
        return


def favorites(directory, query):
    try:
        paths = json.load(sys.stdin)
    except (ValueError, RecursionError):
        return
    if not isinstance(paths, list):
        return
    for path in paths:
        if not isinstance(path, str) or not os.path.isabs(path):
            continue
        name = os.path.basename(path.rstrip("/")) or "/"
        if directory is None:
            if query not in name.lower():
                continue
        elif name == "/" or Path(path).parent != Path(directory) or not path_matches(name, query):
            continue
        try:
            is_dir = stat.S_ISDIR(os.stat(path).st_mode)
        except (OSError, ValueError):
            continue
        yield name, path, is_dir


def limited(candidates):
    rows, seen = [], set()
    for name, path, is_dir in candidates:
        if path not in seen:
            seen.add(path)
            rows.append({"name": name, "path": path, "isDir": is_dir})
            if len(rows) == LIMIT:
                break
    return rows


def search(category, query, home):
    if query.startswith(("/", "~")):
        if query.startswith("~"):
            if not home or (query != "~" and not query.startswith("~/")):
                return []
            query = home.rstrip("/") + query[1:] or "/"
        directory, prefix = os.path.split(query)
        prefix = prefix.lower()
        found = favorites(directory, prefix) if category == "Favorites" else complete(category, directory, prefix)
        return limited(sorted(found, key=lambda item: (not item[2], item[0].lower())))

    query = query.strip().lower()
    if category == "Favorites":
        return limited(favorites(None, query))
    return limited(
        (name, path, is_dir) for name, path, is_dir in walk(home, category == "Folders")
        if query in name.lower() and file_category(name, is_dir) == category
    )


if __name__ == "__main__":
    home = os.environ.get("HOME", "")
    args = sys.argv[1:]
    rows = search(*args, home if os.path.isabs(home) else "") if len(args) == 2 and args[0] in CATEGORIES else []
    print(json.dumps(rows))
