#!/usr/bin/env python3
"""A tiny original ambient bed for the promo video (no external audio)."""

from __future__ import annotations

import math
import wave
from pathlib import Path

import numpy as np

OUT = Path(__file__).resolve().parent / "soundtrack.wav"
SR = 44100
DURATION = 28.0
CHORDS = [
    [130.81, 164.81, 196.00, 246.94, 261.63],  # Cmaj7
    [110.00, 130.81, 164.81, 196.00, 220.00],  # Am7
    [87.31, 110.00, 130.81, 164.81, 174.61],   # Fmaj7
    [98.00, 123.47, 146.83, 164.81, 196.00],   # G6
]


def main() -> None:
    n = int(SR * DURATION)
    t = np.arange(n) / SR
    left = np.zeros(n, dtype=np.float64)
    right = np.zeros(n, dtype=np.float64)

    chord_len = DURATION / len(CHORDS)
    for index, chord in enumerate(CHORDS):
        start = int(index * chord_len * SR)
        end = int(min(DURATION, (index + 1) * chord_len + 1.0) * SR)
        local_t = np.arange(end - start) / SR
        env = np.minimum(1.0, local_t / 1.2) * np.minimum(1.0, (chord_len + 1.0 - local_t) / 1.4)
        env = np.clip(env, 0, 1) ** 1.4

        segment_l = np.zeros(end - start)
        segment_r = np.zeros(end - start)
        for note_index, freq in enumerate(chord):
            phase = 2 * math.pi * freq * local_t
            voice = np.sin(phase) + 0.35 * np.sin(phase * 2.002) + 0.12 * np.sin(phase * 0.5)
            pan = 0.5 + 0.18 * math.sin(note_index * 1.7 + index)
            segment_l += voice * (1 - pan)
            segment_r += voice * pan

        segment_l *= env * 0.045
        segment_r *= env * 0.045
        left[start:end] += segment_l
        right[start:end] += segment_r

    # Very soft air / vinyl texture.
    rng = np.random.default_rng(19)
    noise = rng.normal(0, 1, n)
    smooth = np.convolve(noise, np.ones(48) / 48, mode="same")
    left += smooth * 0.006
    right += np.roll(smooth, 37) * 0.006

    # Master fades.
    fade_in = np.minimum(1, t / 1.8)
    fade_out = np.minimum(1, (DURATION - t) / 2.4)
    master = np.clip(fade_in * fade_out, 0, 1)
    left *= master
    right *= master

    peak = max(np.max(np.abs(left)), np.max(np.abs(right)), 1e-9)
    scale = 0.55 / peak
    left = np.clip(left * scale, -1, 1)
    right = np.clip(right * scale, -1, 1)

    stereo = np.column_stack([left, right])
    pcm = (stereo * 32767).astype(np.int16)
    with wave.open(str(OUT), "wb") as wf:
        wf.setnchannels(2)
        wf.setsampwidth(2)
        wf.setframerate(SR)
        wf.writeframes(pcm.tobytes())
    print(f"wrote {OUT}")


if __name__ == "__main__":
    main()
