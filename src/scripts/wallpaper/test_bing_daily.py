import contextlib
import io
import json
from pathlib import Path
import runpy
import shutil
import subprocess
import sys
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import patch


SCRIPT = Path(__file__).with_name("bing_daily.py")
ARCHIVE = "https://www.bing.com/HPImageArchive.aspx?format=js&idx=0&n=1&mkt="
IMAGE = "https://www.bing.com/th?id=OHR.Example_ES-ES123"
ERROR = "Unable to fetch a valid Bing daily wallpaper.\n"


class BingDailyTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        converter = shutil.which("magick") or shutil.which("convert")
        cls.jpeg = subprocess.check_output([
            converter, "-size", "256x256", "gradient:black-white", "jpeg:-",
        ])

    def setUp(self):
        scratch = TemporaryDirectory()
        self.addCleanup(scratch.cleanup)
        self.cache = Path(scratch.name)

    def invoke(self, date="20260315", market="es-ES", resolution="1920x1080",
               urlbase="/th?id=OHR.Example_ES-ES123", image=None, offline=False,
               transfer_failed=False):
        metadata = {"images": [{"startdate": date, "urlbase": urlbase}]}

        def download(url, dest, referer):
            Path(dest).write_bytes(self.jpeg if image is None else image)
            return not transfer_failed

        stdout, stderr = io.StringIO(), io.StringIO()
        with (patch.object(sys, "argv", [str(SCRIPT), "--market", market,
                                         "--resolution", resolution, "--cache-dir", str(self.cache)]),
              patch("urllib.request.urlopen") as request,
              patch("download_wallpaper.download_attempt", side_effect=download) as transfer,
              contextlib.redirect_stdout(stdout), contextlib.redirect_stderr(stderr),
              self.assertRaises(SystemExit) as result):
            if offline:
                request.side_effect = OSError("offline")
            else:
                request.return_value = io.BytesIO(json.dumps(metadata).encode())
            runpy.run_path(str(SCRIPT), run_name="__main__")

        request.assert_called_once()
        self.assertEqual(request.call_args.args[0].full_url, ARCHIVE + market)
        return (result.exception.code, stdout.getvalue(), stderr.getvalue()), transfer

    def test_downloads_selected_market_and_resolution(self):
        for market, resolution in (("es-ES", "1920x1080"), ("en-US", "UHD")):
            with self.subTest(market=market, resolution=resolution):
                dest = self.cache / f"bing-{market}-20260315-{resolution}.jpg"
                result, transfer = self.invoke(market=market, resolution=resolution)
                self.assertEqual(result, (0, f"{dest}\n", ""))
                transfer.assert_called_once()
                self.assertEqual(transfer.call_args.args[0], f"{IMAGE}_{resolution}.jpg")
                self.assertEqual(dest.read_bytes(), self.jpeg)
        self.assertEqual(len(list(self.cache.iterdir())), 2)

    def test_reuses_completed_image_but_new_feed_date_has_a_new_path(self):
        first = self.cache / "bing-es-ES-20260315-1920x1080.jpg"
        second = self.cache / "bing-es-ES-20260316-1920x1080.jpg"
        result, transfer = self.invoke()
        self.assertEqual(result, (0, f"{first}\n", ""))
        transfer.assert_called_once()
        result, transfer = self.invoke()
        self.assertEqual(result, (0, f"{first}\n", ""))
        transfer.assert_not_called()
        result, transfer = self.invoke(date="20260316")
        self.assertEqual(result, (0, f"{second}\n", ""))
        transfer.assert_called_once()
        self.assertEqual({p.name: p.read_bytes() for p in self.cache.iterdir()},
                         {first.name: self.jpeg, second.name: self.jpeg})

    def test_failure_does_not_publish_a_path_or_touch_the_previous_wallpaper(self):
        previous = self.cache / "bing-es-ES-20260314-1920x1080.jpg"
        previous.write_bytes(self.jpeg)
        for case, should_download in (({"offline": True}, False),
                                      ({"date": "20260230"}, False),
                                      ({"urlbase": "https://other.invalid/th?id=OHR.Example"}, False),
                                      ({"transfer_failed": True}, True),
                                      ({"image": b"<html>" + b"x" * 2048}, True),
                                      ({"image": self.jpeg[:len(self.jpeg) * 3 // 4] + b"\xff\xd9"}, True)):
            with self.subTest(case=list(case)):
                result, transfer = self.invoke(**case)
                self.assertEqual(result, (1, "", ERROR))
                self.assertEqual(transfer.call_count, int(should_download))
                self.assertEqual({p.name: p.read_bytes() for p in self.cache.iterdir()},
                                 {previous.name: self.jpeg})
