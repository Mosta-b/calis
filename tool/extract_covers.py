"""Extract a poster image from each bundled demo video.

Usage: python tool/extract_covers.py
Requires: pip install imageio-ffmpeg pillow
"""

from pathlib import Path
import subprocess

import imageio_ffmpeg
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
VIDEOS = ROOT / "assets" / "videos"
COVERS = ROOT / "assets" / "images" / "workouts"
FFMPEG = imageio_ffmpeg.get_ffmpeg_exe()

# A timestamp (seconds) chosen to catch the athlete near the strongest position.
FRAME_AT = {
    "first_steps": 2.8,
    "core_foundations": 2.0,
    "pull_power": 2.8,
    "full_body_flow": 2.0,
    "bar_strength": 3.2,
    "explosive_athlete": 1.8,
}


def extract(name: str) -> None:
    source = VIDEOS / f"{name}.mp4"
    target = COVERS / f"{name}.jpg"
    at = FRAME_AT.get(name, 2.0)
    subprocess.run(
        [
            FFMPEG,
            "-y",
            "-loglevel",
            "error",
            "-ss",
            str(at),
            "-i",
            str(source),
            "-frames:v",
            "1",
            "-vf",
            "scale=1280:-2:flags=lanczos",
            "-q:v",
            "2",
            str(target),
        ],
        check=True,
    )
    with Image.open(target) as image:
        print(f"{target.name}: {image.size}")


def main() -> None:
    COVERS.mkdir(parents=True, exist_ok=True)
    for video in sorted(VIDEOS.glob("*.mp4")):
        extract(video.stem)


if __name__ == "__main__":
    main()
