"""
Génère tous les effets sonores et musiques de TurboDéfis (synthèse procédurale).

Usage :  python tools/generate_audio.py
Dépendance : numpy  (pip install numpy)

Les fichiers .wav sont écrits dans assets/audio/. Tout est synthétisé :
aucun sample externe, donc aucun problème de droits.
"""
from __future__ import annotations

import os
import wave

import numpy as np

SR = 44100          # fréquence d'échantillonnage des effets
MUSIC_SR = 32000    # fréquence des musiques (plus léger)
OUT_DIR = os.path.join(os.path.dirname(__file__), "..", "assets", "audio")
RNG = np.random.default_rng(42)


# --------------------------------------------------------------------------
# Outils de base
# --------------------------------------------------------------------------
def t_axis(duration: float, sr: int = SR) -> np.ndarray:
    return np.arange(int(duration * sr)) / sr


def env_exp(duration: float, decay: float, sr: int = SR, attack: float = 0.004) -> np.ndarray:
    t = t_axis(duration, sr)
    env = np.exp(-t / max(decay, 1e-4))
    a = int(attack * sr)
    if a > 0:
        env[:a] *= np.linspace(0.0, 1.0, a)
    return env


def sweep(f0: float, f1: float, duration: float, sr: int = SR, curve: str = "exp") -> np.ndarray:
    """Phase d'un oscillateur dont la fréquence glisse de f0 à f1."""
    t = t_axis(duration, sr)
    if curve == "exp":
        freq = f0 * (f1 / f0) ** (t / duration)
    else:
        freq = f0 + (f1 - f0) * (t / duration)
    return 2 * np.pi * np.cumsum(freq) / sr


def osc(kind: str, phase: np.ndarray) -> np.ndarray:
    if kind == "sine":
        return np.sin(phase)
    if kind == "square":
        return np.sign(np.sin(phase))
    if kind == "saw":
        return 2.0 * ((phase / (2 * np.pi)) % 1.0) - 1.0
    if kind == "tri":
        return 2.0 * np.abs(2.0 * ((phase / (2 * np.pi)) % 1.0) - 1.0) - 1.0
    if kind == "pulse":
        return np.where((phase / (2 * np.pi)) % 1.0 < 0.25, 1.0, -1.0)
    raise ValueError(kind)


def tone(freq: float, duration: float, kind: str = "sine", sr: int = SR) -> np.ndarray:
    return osc(kind, 2 * np.pi * freq * t_axis(duration, sr))


def noise(duration: float, sr: int = SR) -> np.ndarray:
    return RNG.uniform(-1.0, 1.0, int(duration * sr))


def lowpass(x: np.ndarray, cutoff: float, sr: int = SR) -> np.ndarray:
    """Filtre passe-bas à un pôle (simple et suffisant ici)."""
    alpha = 1.0 - np.exp(-2.0 * np.pi * cutoff / sr)
    y = np.empty_like(x)
    acc = 0.0
    for i, v in enumerate(x):
        acc += alpha * (v - acc)
        y[i] = acc
    return y


def highpass(x: np.ndarray, cutoff: float, sr: int = SR) -> np.ndarray:
    return x - lowpass(x, cutoff, sr)


def mix(*parts: np.ndarray) -> np.ndarray:
    length = max(len(p) for p in parts)
    out = np.zeros(length)
    for p in parts:
        out[: len(p)] += p
    return out


def concat(*parts: np.ndarray) -> np.ndarray:
    return np.concatenate(parts)


def place(buffer: np.ndarray, sound: np.ndarray, at: float, gain: float = 1.0, sr: int = SR) -> None:
    start = int(at * sr)
    if start >= len(buffer):
        return
    end = min(len(buffer), start + len(sound))
    buffer[start:end] += sound[: end - start] * gain


def normalize(x: np.ndarray, peak: float = 0.89) -> np.ndarray:
    m = np.max(np.abs(x))
    return x if m < 1e-9 else x * (peak / m)


def fade_out(x: np.ndarray, duration: float = 0.01, sr: int = SR) -> np.ndarray:
    n = min(len(x), int(duration * sr))
    if n > 0:
        x = x.copy()
        x[-n:] *= np.linspace(1.0, 0.0, n)
    return x


def save(name: str, x: np.ndarray, sr: int = SR, peak: float = 0.89) -> None:
    os.makedirs(OUT_DIR, exist_ok=True)
    data = np.clip(normalize(fade_out(x, sr=sr), peak), -1.0, 1.0)
    pcm = (data * 32767).astype("<i2")
    path = os.path.join(OUT_DIR, f"{name}.wav")
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(sr)
        w.writeframes(pcm.tobytes())
    print(f"  {name}.wav  ({len(data) / sr:.2f}s)")


def note(n: str) -> float:
    """'C4' -> fréquence en Hz."""
    names = {"C": 0, "C#": 1, "D": 2, "D#": 3, "E": 4, "F": 5, "F#": 6,
             "G": 7, "G#": 8, "A": 9, "A#": 10, "B": 11}
    pitch, octave = n[:-1], int(n[-1])
    midi = 12 * (octave + 1) + names[pitch]
    return 440.0 * 2 ** ((midi - 69) / 12)


def pluck(freq: float, duration: float, kind: str = "tri", decay: float = 0.15, sr: int = SR) -> np.ndarray:
    return tone(freq, duration, kind, sr) * env_exp(duration, decay, sr)


# --------------------------------------------------------------------------
# Effets sonores
# --------------------------------------------------------------------------
def make_sfx() -> None:
    print("Effets sonores :")
    # Interface
    save("ui_hover", pluck(1320, 0.06, "sine", 0.02) * 0.6)
    save("ui_click", mix(pluck(880, 0.09, "tri", 0.03), pluck(1760, 0.09, "sine", 0.02) * 0.5))
    save("ui_back", concat(pluck(660, 0.07, "tri", 0.03), pluck(440, 0.1, "tri", 0.04)))
    save("join", concat(pluck(note("C5"), 0.07, "pulse", 0.05), pluck(note("G5"), 0.16, "pulse", 0.08)) * 0.7)

    # Compte à rebours
    save("tick", mix(pluck(1900, 0.05, "sine", 0.012), highpass(noise(0.03), 3000) * env_exp(0.03, 0.006) * 0.4))
    save("countdown", pluck(note("A5"), 0.25, "square", 0.09) * 0.5)
    save("go", mix(pluck(note("A5"), 0.5, "square", 0.2), pluck(note("E6"), 0.5, "square", 0.2) * 0.6) * 0.5)
    save("whistle", tone(2350, 0.32, "sine") * (1 + 0.4 * np.sin(2 * np.pi * 28 * t_axis(0.32))) * env_exp(0.32, 0.25) * 0.5)

    # Annonce d'un nouveau défi : whoosh montant + scintillement
    whoosh = lowpass(noise(0.55), 1800) * np.sin(np.linspace(0, np.pi, int(0.55 * SR))) ** 2
    sparkle = np.zeros(int(0.6 * SR))
    for i, n in enumerate(["C6", "E6", "G6", "C7"]):
        place(sparkle, pluck(note(n), 0.25, "sine", 0.08), 0.28 + i * 0.05, 0.5)
    save("challenge_intro", mix(whoosh * 0.8, sparkle))

    # Résultats
    succ = np.zeros(int(0.55 * SR))
    for i, n in enumerate(["C5", "E5", "G5", "C6"]):
        place(succ, pluck(note(n), 0.3, "tri", 0.12), i * 0.06)
    save("success", succ)

    fail_phase = sweep(420, 140, 0.5)
    fail = (osc("saw", fail_phase) * 0.6 + osc("square", fail_phase * 1.01) * 0.3)
    fail = lowpass(fail, 1400) * env_exp(0.5, 0.3)
    save("fail", fail)

    elim = mix(
        lowpass(osc("saw", sweep(300, 60, 0.9)), 900) * env_exp(0.9, 0.5),
        lowpass(noise(0.9), 600) * env_exp(0.9, 0.25) * 0.5,
    )
    save("eliminated", elim)

    fanfare = np.zeros(int(1.6 * SR))
    seq = [("C5", 0.0, 0.15), ("E5", 0.15, 0.15), ("G5", 0.3, 0.15), ("C6", 0.45, 0.9)]
    for n, at, d in seq:
        place(fanfare, mix(pluck(note(n), d + 0.3, "square", d), pluck(note(n) * 1.5, d + 0.3, "tri", d) * 0.4), at, 0.6)
    save("victory", fanfare)

    # Personnages
    save("jump", osc("sine", sweep(300, 760, 0.16)) * env_exp(0.16, 0.08) * 0.8)
    save("land", lowpass(noise(0.1), 500) * env_exp(0.1, 0.03) + tone(90, 0.1) * env_exp(0.1, 0.04) * 0.6)
    save("dash", highpass(lowpass(noise(0.25), 4000), 600) * np.sin(np.linspace(0, np.pi, int(0.25 * SR))) ** 1.5)
    save("bump", mix(osc("sine", sweep(240, 70, 0.18)) * env_exp(0.18, 0.06), lowpass(noise(0.08), 2500) * env_exp(0.08, 0.02) * 0.6))
    save("steal", concat(pluck(note("E6"), 0.05, "pulse", 0.03), pluck(note("B6"), 0.12, "pulse", 0.05)) * 0.6)
    save("coin", concat(pluck(note("B5"), 0.06, "square", 0.04), pluck(note("E6"), 0.3, "square", 0.12)) * 0.45)
    save("respawn", osc("sine", sweep(500, 1500, 0.3)) * env_exp(0.3, 0.2) * 0.5)

    # Dangers
    boom = mix(
        lowpass(noise(1.2), 700) * env_exp(1.2, 0.35),
        osc("sine", sweep(110, 35, 1.2)) * env_exp(1.2, 0.4) * 0.9,
    )
    save("explosion", boom)
    save("impact", mix(osc("sine", sweep(140, 40, 0.5)) * env_exp(0.5, 0.15), lowpass(noise(0.4), 1100) * env_exp(0.4, 0.08) * 0.7))
    save("wave", lowpass(noise(0.7), 900) * np.sin(np.linspace(0, np.pi, int(0.7 * SR))) * 0.9 + osc("sine", sweep(80, 160, 0.7)) * env_exp(0.7, 0.4) * 0.5)
    save("warning", concat(*(tone(990, 0.09, "square") * env_exp(0.09, 0.07) for _ in range(1)), np.zeros(int(0.03 * SR))) * 0.35)
    save("lava", highpass(noise(0.45), 1800) * env_exp(0.45, 0.2) * 0.6 + lowpass(noise(0.45), 300) * env_exp(0.45, 0.1) * 0.5)
    save("fuse", highpass(noise(0.12), 2500) * env_exp(0.12, 0.05) * 0.5)
    save("pad", pluck(note("C5"), 0.35, "tri", 0.15))
    save("wrong", concat(tone(180, 0.12, "square") * 0.5, np.zeros(int(0.03 * SR)), tone(150, 0.2, "square") * env_exp(0.2, 0.12) * 0.5))


# --------------------------------------------------------------------------
# Musiques
# --------------------------------------------------------------------------
def kick(sr: int) -> np.ndarray:
    return osc("sine", sweep(130, 42, 0.28, sr)) * env_exp(0.28, 0.12, sr)


def snare(sr: int) -> np.ndarray:
    body = tone(185, 0.18, "tri", sr) * env_exp(0.18, 0.05, sr) * 0.5
    rattle = highpass(lowpass(noise(0.18, sr), 6000, sr), 900, sr) * env_exp(0.18, 0.06, sr)
    return body + rattle


def hat(sr: int, decay: float = 0.025) -> np.ndarray:
    return highpass(noise(0.06, sr), 6500, sr) * env_exp(0.06, decay, sr)


def render_track(bpm: float, bars: int, chords: list[list[str]], bass_roots: list[str],
                 melody: list[tuple[str, float, float]], energetic: bool) -> np.ndarray:
    sr = MUSIC_SR
    beat = 60.0 / bpm
    bar = beat * 4
    length = bars * bar
    out = np.zeros(int((length + 2.0) * sr))

    k, s, h, ho = kick(sr), snare(sr), hat(sr), hat(sr, 0.07)
    for b in range(bars):
        t0 = b * bar
        chord = chords[b % len(chords)]
        root = bass_roots[b % len(bass_roots)]
        # Batterie
        for i in range(4):
            place(out, k, t0 + i * beat, 0.95 if energetic else 0.7, sr)
        for i in (1, 3):
            place(out, s, t0 + i * beat, 0.55 if energetic else 0.35, sr)
        for i in range(8):
            place(out, ho if i % 2 else h, t0 + i * beat / 2, 0.22 if i % 2 else 0.12, sr)
        if energetic and b % 4 == 3:
            for i in range(4):
                place(out, s, t0 + 3 * beat + i * beat / 4, 0.25 + 0.08 * i, sr)
        # Basse : croches en octave
        for i in range(8):
            f = note(root) * (2.0 if i % 2 else 1.0)
            dur = beat / 2 * 0.9
            bass = lowpass(tone(f, dur, "saw", sr), 700 if energetic else 450, sr) * env_exp(dur, 0.18, sr)
            place(out, bass, t0 + i * beat / 2, 0.42, sr)
        # Accords en "stabs" sur les contretemps
        for i in range(4):
            at = t0 + i * beat + beat / 2
            dur = beat * 0.45
            stab = sum(pluck(note(n), dur, "saw", 0.09, sr) for n in chord)
            place(out, lowpass(stab, 2600, sr), at, 0.11 if energetic else 0.09, sr)
        # Nappe douce
        pad_dur = bar
        pad = sum(tone(note(n) / 2, pad_dur, "tri", sr) for n in chord)
        pad_env = np.minimum(1.0, np.minimum(t_axis(pad_dur, sr) / 0.3, (pad_dur - t_axis(pad_dur, sr)) / 0.3))
        place(out, pad * pad_env, t0, 0.045, sr)

    # Mélodie (deuxième moitié)
    half = (bars // 2) * bar
    for n, at, d in melody:
        for rep in range(2):
            start = half + rep * (bars // 4) * bar + at * beat
            if start < length:
                dur = d * beat
                lead = tone(note(n), dur, "pulse", sr) * env_exp(dur, max(0.08, dur * 0.6), sr)
                place(out, lowpass(lead, 3800, sr), start, 0.16, sr)

    # Bouclage parfait : on replie la "queue" sur le début
    main = out[: int(length * sr)].copy()
    tail = out[int(length * sr):]
    main[: len(tail)] += tail
    return main


def make_music() -> None:
    print("Musiques :")
    game = render_track(
        bpm=128, bars=16,
        chords=[["C4", "E4", "G4"], ["A3", "C4", "E4"], ["F3", "A3", "C4"], ["G3", "B3", "D4"]],
        bass_roots=["C2", "A1", "F1", "G1"],
        melody=[("E5", 0, 0.5), ("G5", 0.5, 0.5), ("C6", 1, 1), ("B5", 2, 0.5), ("G5", 2.5, 0.5),
                ("A5", 4, 1), ("E5", 5, 0.5), ("C5", 5.5, 0.5), ("F5", 8, 0.5), ("A5", 8.5, 0.5),
                ("C6", 9, 1), ("D6", 10.5, 0.5), ("B5", 12, 1), ("G5", 13, 1), ("D5", 14, 1)],
        energetic=True,
    )
    save("music_game", game, MUSIC_SR, peak=0.8)
    menu = render_track(
        bpm=100, bars=16,
        chords=[["F3", "A3", "C4", "E4"], ["G3", "B3", "D4"], ["E3", "G3", "B3"], ["A3", "C4", "E4"]],
        bass_roots=["F1", "G1", "E1", "A1"],
        melody=[("A5", 0, 1), ("G5", 1, 0.5), ("E5", 1.5, 0.5), ("D5", 2, 1.5),
                ("E5", 4, 1), ("G5", 5, 1), ("B5", 6, 1.5), ("A5", 8, 2), ("E5", 10, 1), ("C5", 12, 2)],
        energetic=False,
    )
    save("music_menu", menu, MUSIC_SR, peak=0.75)


if __name__ == "__main__":
    make_sfx()
    make_music()
    print("Terminé.")
