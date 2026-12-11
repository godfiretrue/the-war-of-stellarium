#!/usr/bin/env python3
"""Generate the project's short UI/battle sound effects from scratch.

No downloads, no third-party modules: just stdlib wave + math. Regenerate with

    py scripts/tools/generate_sfx.py

Outputs mono 22050 Hz, 16-bit WAV files into assets/audio/. Every cue has a
short fade-in/out so it never clicks at the sample boundary.
"""

import math
import os
import struct
import wave

RATE = 22050
OUT_DIR = os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(
    os.path.abspath(__file__)))), "assets", "audio")


def envelope(t, duration, attack=0.005, release=0.03):
    if t < attack:
        return t / attack
    if t > duration - release:
        return max(0.0, (duration - t) / release)
    return 1.0


def write_wav(name, duration, sample_fn):
    frames = bytearray()
    count = int(RATE * duration)
    for i in range(count):
        t = i / RATE
        value = sample_fn(t, duration) * envelope(t, duration) * 0.55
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


def tone(freq):
    return lambda t, d: math.sin(2 * math.pi * freq * t)


def sweep(start, end):
    def sample(t, d):
        phase = 2 * math.pi * (start * t + (end - start) * t * t / (2 * d))
        return math.sin(phase)
    return sample


def chord(freqs):
    return lambda t, d: sum(math.sin(2 * math.pi * f * t) for f in freqs) / len(freqs)


def arpeggio(freqs, step):
    def sample(t, d):
        index = min(int(t / step), len(freqs) - 1)
        local = t - index * step
        decay = math.exp(-3.0 * local)
        return math.sin(2 * math.pi * freqs[index] * local) * decay
    return sample


def noise_burst(t, d):
    # Deterministic pseudo-noise: a simple LCG keeps regenerated files stable.
    seed = 12345 + int(t * RATE)
    seed = (1103515245 * seed + 12345) & 0x7FFFFFFF
    white = (seed / 0x3FFFFFFF) - 1.0
    return white * math.exp(-9.0 * t) * 0.7


def battle(t, d):
    return noise_burst(t, d) + 0.45 * sweep(180, 70)(t, d)


def defeat(t, d):
    return 0.6 * arpeggio([392, 349, 294, 220], 0.22)(t, d)


def main():
    write_wav("ui_click", 0.07, tone(880))
    write_wav("queue_order", 0.16, arpeggio([520, 780], 0.07))
    write_wav("recruit", 0.22, sweep(150, 260))
    write_wav("end_turn", 0.24, sweep(240, 110))
    write_wav("battle", 0.38, battle)
    write_wav("capture", 0.42, arpeggio([523, 659, 784], 0.12))
    write_wav("victory", 0.95, arpeggio([523, 659, 784, 1047], 0.22))
    write_wav("defeat", 0.95, defeat)


if __name__ == "__main__":
    main()
