"""Run the launcher file provider against disposable paths through its CLI."""
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest


PROVIDER = Path(__file__).resolve().parents[1] / "src/scripts/launcher/files_by_type.py"


class FilesByTypeTest(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        self.home = self.root / "home"
        self.home.mkdir()
        self.env = {"HOME": str(self.home), "PYTHONDONTWRITEBYTECODE": "1"}
        self.user_dirs = [self.root / part for part in ("data", "config", "state", "cache")]
        for directory in self.user_dirs:
            directory.mkdir()
            self.env[f"XDG_{directory.name.upper()}_HOME"] = str(directory)

    def tearDown(self):
        for directory in self.user_dirs:
            self.assertEqual(list(directory.iterdir()), [])

    def file(self, relative):
        path = self.home / relative
        path.parent.mkdir(parents=True, exist_ok=True)
        path.touch()
        return path

    def expect(self, category, query, expected, stdin=""):
        reply = subprocess.run(
            [sys.executable, str(PROVIDER), category, query], cwd=self.root,
            env=self.env, input=stdin, capture_output=True, text=True,
        )
        rows = [dict(name=path.name, path=str(path), isDir=path.is_dir()) for path in expected]
        self.assertEqual(reply.stderr, "")
        self.assertEqual(reply.returncode, 0)
        self.assertEqual(reply.stdout, json.dumps(rows) + "\n")

    def test_basename_search_types_and_empty_query(self):
        examples = {
            "Documents": "txt md pdf doc docx odt xls xlsx ods ppt pptx odp rtf",
            "Images": "png jpg jpeg webp gif svg heic heif",
            "Videos": "mp4 mkv webm avi mov",
            "Audio": "mp3 wav flac ogg m4a",
            "Code": "js ts qml py sh rs c cpp h json html css nix",
            "Archives": "zip tar.gz xz 7z rar bz2",
            "Other": "unknown",
        }
        for category, extensions in examples.items():
            for extension in extensions.split():
                with self.subTest(category=category, extension=extension):
                    name = f"-sample-{extension.replace('.', '-')}-end"
                    path = self.file(f"{name}.{extension.upper()}")
                    self.expect(category, name.upper(), [path], stdin="not JSON")
        markdown = self.file("-Has Spaces.md")
        self.expect("Documents", "  -has SPACE  ", [markdown])
        readme = self.file("README")
        other = {readme, self.home / "-sample-unknown-end.UNKNOWN"}
        self.expect("Other", "", [path for path in self.home.iterdir() if path in other])
        (self.home / "visible folder").mkdir()
        self.expect("Folders", "", [self.home / "visible folder"])

    def test_core_traversal_order_depth_exclusions_and_deduplication(self):
        root_match = self.file("z-plan.txt")
        nested_match = self.file("ordinary/a/b-plan.txt")
        self.file("ordinary/a/b/plan-too-deep.txt")
        self.file(".hidden-plan.txt")
        self.file(".hidden/plan.txt")
        for skipped in ("node_modules", "target", "build"):
            self.file(f"{skipped}/plan.txt")
        top = [self.file(f"{name}/plan-root.txt") for name in
               ("Desktop", "Documents", "Downloads", "Pictures", "Videos")]
        deep = [self.file(f"{path.parent.name}/sub/leaf/plan-deep.txt") for path in top]
        self.file("Desktop/sub/leaf/deeper/plan-too-deep.txt")
        target = self.root / "outside"
        target.mkdir()
        (target / "plan-not-in-home.txt").touch()
        (self.home / "nested-plan-link").symlink_to(target, target_is_directory=True)
        (self.home / "Music").symlink_to(target, target_is_directory=True)
        first_pass = {"ordinary": nested_match, **{path.parent.name: path for path in top}}
        self.expect("Documents", "PLAN", [root_match] + [
            first_pass[d.name] for d in self.home.iterdir() if d.name in first_pass
        ] + deep)
        self.expect("Folders", "plan", [self.home / "nested-plan-link"])
        self.expect("Documents", "~/Music/", [])

    def test_traversal_filters_before_limiting(self):
        for i in range(45):
            self.file(f"match-{i:02}.jpg")
        self.expect("Documents", "match", [self.file("below/match-before-cap.pdf")])
        for i in range(45):
            self.file(f"below/match-{i:02}.pdf")
        self.expect("Documents", "match", list((self.home / "below").iterdir())[:40])

    def test_path_completion_matches_before_limiting_and_sorts_one_directory(self):
        for i in range(45):
            self.file(f"with spaces/a-{i:02}.jpg")
        directory = self.home / "with spaces"
        hit = self.file("with spaces/z-Hit.PDF")
        hidden = self.file("with spaces/.hidden.pdf")
        self.file("with spaces/sub/unsurfaced.pdf")
        self.expect("Documents", str(directory) + "/", [hit])
        self.expect("Documents", "~/with spaces/hIT", [hit])
        self.expect("Documents", "~/with spaces/hidden", [])
        self.expect("Documents", "~/with spaces/.h", [hidden])
        self.expect("Folders", "~/with spaces/s", [directory / "sub"])
        paths = [self.file(f"with spaces/{'B' if i % 2 else 'b'}-{i:02}.pdf") for i in range(45)]
        self.expect("Documents", "~/with spaces/", paths[:40])
        self.expect("Documents", "~/missing/", [])
        reverse_pins = json.dumps([str(path) for path in reversed(paths)])
        self.expect("Favorites", "b-", paths[:4:-1], reverse_pins)
        self.expect("Favorites", "~/with spaces/", paths[:40], reverse_pins)

    def test_favorites_use_exact_absolute_paths_and_can_show_folders(self):
        folder = self.root / "pinned folder"
        folder.mkdir()
        pinned = self.file("dir/A $(literal); 'file'.jpg")
        unpinned = self.file("dir/optional.jpg")
        self.expect("Favorites", "", [folder, pinned], json.dumps([
            str(folder), None, {"path": str(unpinned)}, "dir/optional.jpg", str(pinned),
            str(pinned), str(self.root / "missing"), str(self.root) + "/bad\0path", 7,
        ]))
        pins = json.dumps([str(pinned), str(folder)])
        self.expect("Favorites", "FOLDER", [folder], pins)
        self.expect("Favorites", "~/dir/FILE", [pinned], pins)
        self.expect("Favorites", str(self.root) + "/", [folder], pins)
        self.expect("Favorites", "", [pinned], json.dumps([str(pinned)]))
        for invalid in ("", "[", "null", json.dumps({"path": str(unpinned)})):
            with self.subTest(stdin=invalid):
                self.expect("Favorites", "", [], invalid)
        self.assertTrue(folder.is_dir())
        self.assertTrue(unpinned.is_file())


if __name__ == "__main__":
    unittest.main()
