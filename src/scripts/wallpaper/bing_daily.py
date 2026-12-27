#!/usr/bin/env python3
import argparse
from datetime import datetime
import http.client
import json
from pathlib import Path
import re
import subprocess
import sys
from tempfile import TemporaryDirectory
import urllib.request

from download_wallpaper import USER_AGENT, download_attempt, sniff_image_type


BING = "https://www.bing.com"


def daily_image(market):
    url = f"{BING}/HPImageArchive.aspx?format=js&idx=0&n=1&mkt={market}"
    request = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
    with urllib.request.urlopen(request, timeout=10) as response:
        data = json.loads(response.read(65536))
    try:
        image = data["images"][0]
        date, urlbase = image["startdate"], image["urlbase"]
    except (KeyError, IndexError, TypeError) as exc:
        raise ValueError("Invalid Bing image metadata") from exc
    if not isinstance(date, str) or not re.fullmatch(r"[0-9]{8}", date):
        raise ValueError("Invalid Bing image date")
    datetime.strptime(date, "%Y%m%d")
    if not isinstance(urlbase, str) or not re.fullmatch(r"/th\?id=OHR\.[A-Za-z0-9_.-]+", urlbase):
        raise ValueError("Invalid Bing image URL")
    return date, urlbase


def valid_jpeg(path):
    if sniff_image_type(path) != "jpg":
        return False
    # Decode the entire image; a truncated or otherwise corrupt JPEG can have a valid header.
    return subprocess.run(
        ["ffmpeg", "-nostdin", "-xerror", "-err_detect", "explode", "-i", str(path), "-f", "null", "-"],
        stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=10,
    ).returncode == 0


def fetch(market, resolution, cache_dir):
    date, urlbase = daily_image(market)
    cache_dir.mkdir(parents=True, exist_ok=True)
    dest = cache_dir / f"bing-{market}-{date}-{resolution}.jpg"
    if not valid_jpeg(dest):
        with TemporaryDirectory(dir=cache_dir) as scratch:
            part = Path(scratch) / "image.jpg"
            url = f"{BING}{urlbase}_{resolution}.jpg"
            if not download_attempt(url, str(part), BING + "/") or not valid_jpeg(part):
                raise ValueError("Invalid Bing image download")
            part.replace(dest)
    return dest


def main():
    parser = argparse.ArgumentParser(description="Fetch and validate today's Bing wallpaper.")
    parser.add_argument("--market", required=True, help="Bing market, for example es-ES")
    parser.add_argument("--resolution", choices=("1920x1080", "UHD"), required=True)
    parser.add_argument("--cache-dir", type=Path, required=True)
    args = parser.parse_args()
    if not re.fullmatch(r"[a-z]{2}-[A-Z]{2}", args.market):
        parser.error("--market must be in language-COUNTRY format")
    try:
        path = fetch(args.market, args.resolution, args.cache_dir.absolute())
    except (OSError, ValueError, http.client.HTTPException, subprocess.TimeoutExpired):
        print("Unable to fetch a valid Bing daily wallpaper.", file=sys.stderr)
        return 1
    print(path)
    return 0


if __name__ == "__main__":
    sys.exit(main())
