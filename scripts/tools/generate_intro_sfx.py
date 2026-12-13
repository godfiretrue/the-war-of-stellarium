#!/usr/bin/env python3
"""Generate the Warp Studio intro cues from scratch.

Same approach as generate_sfx.py: stdlib wave + math only, no downloads, and
deterministic output so regenerating never changes the bytes. Run with

    py scripts/tools/generate_intro_sfx.py

Outputs mono 22050 Hz, 16-bit WAV files into assets/audio/.
"""

import math
import os
import struct
import wave

RATE = 22050
OUT_DIR = os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(
    os.path.abspath(__file__)))), "assets", "audio")


def envelope(t, duration, attack, release):
    if t < attack:
        return t / max(attack, 1e-6)
    if t > duration - release:
        return max(0.0, (duration - t) / max(release, 1e-6))
    return 1.0


def write_wav(name, duration, sample_fn, attack, release, gain):
    frames = bytearray()
    for i in range(int(RATE * duration)):
        t = i / RATE
        value = sample_fn(t, duration) * envelope(t, duration, attack, release) * gain
        value = max(-1.0, min(1.0, value))
        frames.extend(struct.pack("<h", int(value * 32767)))
    os.makedirs(OUT_DIR, exist_ok=True)
    path = os.path.join(OUT_DIR, name + ".wav")
    with wave.open(path, "wb") as wav:
        wav.setnchannels(1)
        wav.setsampwidth(2)
        wav.setframerate(RATE)
        wav.writeframes(frames)
    print("wrote", path)


def swell(t, d):
    # A low tone that rises across the reveal, with a quiet fifth above it.
    p = t / d
    base = 55.0 + 125.0 * p * p
    return (0.7 * math.sin(2 * math.pi * base * t)
            + 0.3 * math.sin(2 * math.pi * base * 1.5 * t))


def chime(t, d):
    # Three soft partials with an exponential tail, no transient click.
    decay = math.exp(-4.5 * t)
    return decay * (
        0.5 * math.sin(2 * math.pi * 784.0 * t)
        + 0.3 * math.sin(2 * math.pi * 1046.5 * t)
        + 0.2 * math.sin(2 * math.pi * 1318.5 * t)
    )


def tail(t, d):
    decay = math.exp(-3.6 * t)
    return decay * (
        0.6 * math.sin(2 * math.pi * 659.25 * t)
        + 0.4 * math.sin(2 * math.pi * 440.0 * t)
    )


def short_cue(t, d):
    # Reduced-animation path: one quiet, brief swell instead of three cues.
    p = t / d
    freq = 110.0 + 90.0 * p
    return math.exp(-2.4 * t) * math.sin(2 * math.pi * freq * t)


def main():
    write_wav("intro_swell", 1.5, swell, 0.55, 0.45, 0.42)
    write_wav("intro_chime", 0.75, chime, 0.008, 0.2, 0.5)
    write_wav("intro_tail", 0.7, tail, 0.01, 0.35, 0.32)
    write_wav("intro_short", 1.0, short_cue, 0.05, 0.35, 0.38)


if __name__ == "__main__":
    main()
