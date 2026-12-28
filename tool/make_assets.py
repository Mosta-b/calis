"""Generate the timer beep and the Calis launcher icon (no external assets needed).

Usage: python tool/make_assets.py
Requires: pillow
"""

from math import pi, sin, exp
from pathlib import Path
import struct
import wave

from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parents[1]
SOUNDS = ROOT / "assets" / "sounds"
ICONS = ROOT / "assets" / "icon"


def make_beep() -> None:
    SOUNDS.mkdir(parents=True, exist_ok=True)
    rate = 44100
    duration = 0.20
    frames = int(rate * duration)
    samples = []
    for i in range(frames):
        t = i / rate
        # Two short stacked tones with a soft decay sound clearer on phone speakers.
        envelope = min(1.0, t / 0.008) * exp(-7.5 * t)
        wave_value = 0.62 * sin(2 * pi * 880 * t) + 0.25 * sin(2 * pi * 1320 * t)
        samples.append(int(32767 * 0.55 * envelope * wave_value))
    path = SOUNDS / "beep.wav"
    with wave.open(str(path), "wb") as output:
        output.setnchannels(1)
        output.setsampwidth(2)
        output.setframerate(rate)
        output.writeframes(b"".join(struct.pack("<h", value) for value in samples))
    print(f"{path.relative_to(ROOT)}: {duration:.2f}s")


def make_icon() -> None:
    ICONS.mkdir(parents=True, exist_ok=True)
    for size in (1024,):
        # Full icon: dark rounded tile with a bold orange arch and lime accent.
        icon = Image.new("RGBA", (size, size), (0, 0, 0, 0))
        draw = ImageDraw.Draw(icon)
        draw.rounded_rectangle(
            (0, 0, size - 1, size - 1), radius=int(size * 0.23), fill=(11, 13, 17, 255)
        )
        # Soft glow behind the mark.
        glow = Image.new("RGBA", (size, size), (0, 0, 0, 0))
        gdraw = ImageDraw.Draw(glow)
        gdraw.ellipse(
            (size * 0.12, size * 0.12, size * 0.88, size * 0.88),
            fill=(255, 106, 43, 80),
        )
        glow = glow.filter(ImageFilter.GaussianBlur(size * 0.10))
        icon.alpha_composite(glow)

        draw = ImageDraw.Draw(icon)
        # The "C" arch: a thick partial ring, open on the right.
        inset = int(size * 0.20)
        width = int(size * 0.135)
        bbox = (inset, inset, size - inset, size - inset)
        draw.arc(bbox, start=38, end=322, fill=(255, 106, 43, 255), width=width)
        # Rounded end caps.
        r = width / 2
        for angle in (38, 322):
            from math import cos, sin, radians

            cx = (bbox[0] + bbox[2]) / 2 + (bbox[2] - bbox[0]) / 2 * cos(radians(angle))
            cy = (bbox[1] + bbox[3]) / 2 + (bbox[3] - bbox[1]) / 2 * sin(radians(angle))
            draw.ellipse((cx - r, cy - r, cx + r, cy + r), fill=(255, 106, 43, 255))
        # Lime bar inside the arch, like a rep counter.
        bar = (int(size * 0.39), int(size * 0.46), int(size * 0.61), int(size * 0.535))
        draw.rounded_rectangle(bar, radius=int(size * 0.037), fill=(199, 240, 58, 255))
        dot = int(size * 0.052)
        draw.ellipse(
            (int(size * 0.655), int(size * 0.46), int(size * 0.655) + 2 * dot, int(size * 0.46) + 2 * dot),
            fill=(245, 242, 235, 255),
        )
        icon.save(ICONS / "app_icon.png")

        # Adaptive foreground: transparent layer with the mark kept in the safe zone.
        fg = Image.new("RGBA", (size, size), (0, 0, 0, 0))
        fg.alpha_composite(icon.crop((int(size * 0.16), int(size * 0.16), int(size * 0.84), int(size * 0.84))).resize((size, size), Image.LANCZOS))
        fg.save(ICONS / "app_icon_foreground.png")
    print("assets/icon/app_icon.png + adaptive foreground")


if __name__ == "__main__":
    make_beep()
    make_icon()
