"""Genera la música y los efectos de sonido del juego (originales, estilo chiptune).

Uso: python3 tools/generate_audio.py
Crea archivos .wav en assets/audio/. Solo necesita numpy.
"""
from pathlib import Path
import wave

import numpy as np

RATE = 22050
OUT = Path(__file__).resolve().parent.parent / "assets" / "audio"
rng = np.random.default_rng(7)


def midi(n):
    return 440.0 * 2 ** ((n - 69) / 12)


def pulse(freq, n, duty=0.25, vibrato=0.0):
    t = np.arange(n) / RATE
    phase = np.cumsum(freq * (1 + vibrato * np.sin(2 * np.pi * 5.5 * t)) / RATE)
    return np.where((phase % 1.0) < duty, 1.0, -1.0)


def triangle(freq, n):
    phase = (np.arange(n) * freq / RATE) % 1.0
    return 4 * np.abs(phase - 0.5) - 1


def envelope(n, attack=0.01, release=0.08, sustain=0.75):
    env = np.full(n, sustain)
    a = max(1, int(attack * RATE))
    r = max(1, int(release * RATE))
    env[:a] = np.linspace(0, 1, a)[: n]
    if n > a:
        decay = min(n - a, int(0.06 * RATE))
        env[a:a + decay] = np.linspace(1, sustain, decay)
    env[-r:] *= np.linspace(1, 0, min(r, n))
    return env


def noise(n):
    return rng.uniform(-1, 1, n)


def lowpass(x, alpha):
    y = np.empty_like(x)
    acc = 0.0
    for i, v in enumerate(x):
        acc += alpha * (v - acc)
        y[i] = acc
    return y


def kick(n):
    t = np.arange(n) / RATE
    freq = 40 + 90 * np.exp(-t * 35)
    return np.sin(2 * np.pi * np.cumsum(freq) / RATE) * np.exp(-t * 18)


def snare(n):
    t = np.arange(n) / RATE
    return noise(n) * np.exp(-t * 22) * 0.8 + np.sin(2 * np.pi * 190 * t) * np.exp(-t * 30) * 0.4


def hat(n):
    t = np.arange(n) / RATE
    x = noise(n)
    return np.diff(x, prepend=0) * np.exp(-t * 90) * 0.35


def render(events, total_beats, bpm):
    beat = 60.0 / bpm
    out = np.zeros(int(total_beats * beat * RATE) + RATE)
    for start, dur, note, voice, vol in events:
        i = int(start * beat * RATE)
        n = int(dur * beat * RATE)
        if voice == "lead":
            s = pulse(midi(note), n, 0.25, 0.006) * envelope(n, 0.01, 0.06)
        elif voice == "harm":
            s = pulse(midi(note), n, 0.125, 0.006) * envelope(n, 0.01, 0.06)
        elif voice == "bass":
            s = triangle(midi(note), n) * envelope(n, 0.005, 0.03, 0.9)
        elif voice == "kick":
            s = kick(n)
        elif voice == "snare":
            s = snare(n)
        elif voice == "hat":
            s = hat(n)
        else:
            continue
        out[i:i + n] += s * vol
    return out[: int(total_beats * beat * RATE)]


def save(name, x, peak=0.8):
    x = np.asarray(x, dtype=np.float64)
    m = np.max(np.abs(x)) or 1.0
    data = (x / m * peak * 32767).astype(np.int16)
    path = OUT / name
    path.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(path), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes(data.tobytes())
    print("ok", path.relative_to(OUT.parent.parent), f"{len(x) / RATE:.1f}s")


def drums(events, bars, half_time=False):
    for bar in range(bars):
        b = bar * 4
        events += [(b, 0.5, 0, "kick", 0.9), (b + 2, 0.5, 0, "kick", 0.8)]
        events += [(b + 1, 0.4, 0, "snare", 0.5), (b + 3, 0.4, 0, "snare", 0.5)]
        if not half_time:
            events += [(b + 2.5, 0.5, 0, "kick", 0.6)]
        for k in range(8):
            events.append((b + k * 0.5, 0.25, 0, "hat", 0.5))


# --- Música ---------------------------------------------------------------------

D_MAJOR = {2, 4, 6, 7, 9, 11, 1}
A_MINOR = {9, 11, 0, 2, 4, 5, 7}


def third_below(note, scale):
    """La nota dos grados abajo dentro de la escala (una tercera diatónica)."""
    steps = 0
    n = note
    while steps < 2:
        n -= 1
        if n % 12 in scale:
            steps += 1
    return n

# Las trompetas del mariachi tocan en terceras: la voz "harm" va una tercera abajo.

def menu_theme():
    # Re mayor, heroico. Progresión: D G A D | Bm G A D
    chords = [(62, [62, 66, 69]), (67, [67, 71, 74]), (69, [69, 73, 76]), (62, [62, 66, 69]),
              (59, [59, 62, 66]), (67, [67, 71, 74]), (69, [69, 73, 76]), (62, [62, 66, 69])]
    melody = [
        [(0, 1, 74), (1, 0.5, 78), (1.5, 0.5, 76), (2, 2, 74)],
        [(0, 1, 74), (1, 1, 79), (2, 1, 78), (3, 1, 76)],
        [(0, 1.5, 76), (1.5, 0.5, 78), (2, 1, 79), (3, 1, 81)],
        [(0, 3, 78), (3, 1, 74)],
        [(0, 1, 74), (1, 0.5, 78), (1.5, 0.5, 74), (2, 2, 71)],
        [(0, 1, 79), (1, 1, 78), (2, 1, 76), (3, 1, 74)],
        [(0, 1, 73), (1, 1, 76), (2, 1, 81), (3, 1, 79)],
        [(0, 4, 78)],
    ]
    ev = []
    for bar, (root, triad) in enumerate(chords):
        b = bar * 4
        for k in range(4):
            ev.append((b + k, 0.9, root - 12 if k % 2 == 0 else root - 5, "bass", 0.55))
        for start, dur, note in melody[bar]:
            ev.append((b + start, dur, note, "lead", 0.32))
            ev.append((b + start, dur, third_below(note, D_MAJOR), "harm", 0.18))
    drums(ev, len(chords), half_time=True)
    return render(ev, len(chords) * 4, 112)


def combat_theme():
    # La menor con cadencia andaluza: Am G F E (dos vueltas, la segunda más aguda).
    roots = [57, 55, 53, 52]
    riff = {
        57: [(0, 0.5, 76), (0.5, 0.5, 72), (1, 0.5, 69), (1.5, 0.5, 72), (2, 1, 76), (3, 0.5, 77), (3.5, 0.5, 76)],
        55: [(0, 0.5, 74), (0.5, 0.5, 71), (1, 0.5, 67), (1.5, 0.5, 71), (2, 1, 74), (3, 0.5, 76), (3.5, 0.5, 74)],
        53: [(0, 0.5, 72), (0.5, 0.5, 69), (1, 0.5, 65), (1.5, 0.5, 69), (2, 1, 72), (3, 0.5, 74), (3.5, 0.5, 72)],
        52: [(0, 1, 71), (1, 0.5, 68), (1.5, 0.5, 71), (2, 1, 74), (3, 1, 76)],
    }
    ev = []
    bars = 8
    for bar in range(bars):
        root = roots[bar % 4]
        b = bar * 4
        lift = 12 if bar >= 4 else 0
        for k in range(8):
            note = root - 12 if k % 2 == 0 else root
            ev.append((b + k * 0.5, 0.45, note - 12 + 12 * (k == 7), "bass", 0.5))
        scale = A_MINOR | {8} if root == 52 else A_MINOR
        if root == 52:
            scale = scale - {7}
        for start, dur, note in riff[root]:
            played = note + lift - 12 * (lift > 0 and note > 76)
            ev.append((b + start, dur * 0.95, played, "lead", 0.3))
            ev.append((b + start, dur * 0.95, third_below(played, scale), "harm", 0.15))
    drums(ev, bars)
    return render(ev, bars * 4, 150)


def victory_fanfare():
    ev = [
        (0, 0.5, 74, "lead", 0.35), (0.5, 0.5, 78, "lead", 0.35), (1, 0.5, 81, "lead", 0.35),
        (1.5, 0.5, 86, "lead", 0.35), (2, 0.75, 85, "lead", 0.35), (2.75, 0.25, 83, "lead", 0.35),
        (3, 3, 86, "lead", 0.38),
        (0, 0.5, 71, "harm", 0.18), (0.5, 0.5, 74, "harm", 0.18), (1, 0.5, 78, "harm", 0.18),
        (1.5, 0.5, 83, "harm", 0.18), (2, 0.75, 81, "harm", 0.18), (2.75, 0.25, 79, "harm", 0.18),
        (3, 3, 81, "harm", 0.2), (3, 3, 78, "harm", 0.12),
        (0, 2, 50, "bass", 0.5), (2, 1, 57, "bass", 0.5), (3, 3, 50, "bass", 0.55),
        (0, 0.5, 0, "kick", 0.8), (2, 0.5, 0, "kick", 0.8), (3, 0.5, 0, "kick", 0.9), (3, 0.5, 0, "snare", 0.6),
    ]
    return render(ev, 6.5, 120)


def defeat_jingle():
    ev = [(0, 1, 69, "lead", 0.3), (1, 1, 68, "lead", 0.3), (2, 1, 67, "lead", 0.3), (3, 3, 66, "lead", 0.3),
          (0, 4, 45, "bass", 0.5), (3, 3, 38, "bass", 0.5)]
    return render(ev, 6.5, 100)


# --- Efectos ------------------------------------------------------------------------

def sfx_hit():
    n = int(0.18 * RATE)
    t = np.arange(n) / RATE
    return lowpass(noise(n), 0.35) * np.exp(-t * 28) + kick(n) * 0.8


def sfx_heavy_hit():
    n = int(0.35 * RATE)
    t = np.arange(n) / RATE
    return lowpass(noise(n), 0.2) * np.exp(-t * 14) + kick(n) * 1.2


def sfx_swing():
    n = int(0.16 * RATE)
    t = np.arange(n) / RATE
    env = np.sin(np.pi * t / t[-1])
    return np.diff(lowpass(noise(n), 0.5), prepend=0) * env * 3


def sfx_bell():
    n = int(1.6 * RATE)
    t = np.arange(n) / RATE
    out = np.zeros(n)
    for f, a, d in [(830, 1.0, 2.2), (1245, 0.6, 3.0), (2090, 0.35, 4.0), (2700, 0.2, 5.0)]:
        out += np.sin(2 * np.pi * f * t) * a * np.exp(-t * d)
    return out


def sfx_count():
    n = int(0.12 * RATE)
    t = np.arange(n) / RATE
    return (noise(n) * np.exp(-t * 60) + np.sin(2 * np.pi * 120 * t) * np.exp(-t * 40)) * 1.0


def sfx_cheer():
    n = int(2.2 * RATE)
    t = np.arange(n) / RATE
    swell = np.minimum(1, t / 0.4) * np.exp(-np.maximum(0, t - 1.0) * 1.8)
    crowd = lowpass(noise(n), 0.12) * (1 + 0.3 * np.sin(2 * np.pi * 7 * t))
    return crowd * swell


def sfx_boo():
    n = int(1.6 * RATE)
    t = np.arange(n) / RATE
    swell = np.minimum(1, t / 0.3) * np.exp(-np.maximum(0, t - 0.8) * 2.0)
    low = lowpass(noise(n), 0.04) * 2.5
    hum = sum(np.sin(2 * np.pi * f * t + rng.uniform(0, 6)) for f in [110, 117, 123, 131]) * 0.15
    return (low + hum) * swell


def sfx_finisher():
    n = int(0.7 * RATE)
    t = np.arange(n) / RATE
    freq = 200 + 900 * (t / t[-1]) ** 2
    return pulse(freq, n, 0.5) * 0.5 * np.minimum(1, (t[-1] - t) * 8)


def sfx_crash():
    n = int(0.5 * RATE)
    t = np.arange(n) / RATE
    return kick(n) * 1.3 + lowpass(noise(n), 0.15) * np.exp(-t * 8)


def sfx_click():
    n = int(0.05 * RATE)
    return pulse(1320, n, 0.5) * np.exp(-np.arange(n) / RATE * 60) * 0.5


def sfx_rest():
    n = int(0.5 * RATE)
    t = np.arange(n) / RATE
    return lowpass(noise(n), 0.08) * np.sin(np.pi * t / t[-1]) * 1.5


if __name__ == "__main__":
    save("music/menu.wav", menu_theme(), 0.7)
    save("music/combat.wav", combat_theme(), 0.7)
    save("music/victory.wav", victory_fanfare(), 0.75)
    save("music/defeat.wav", defeat_jingle(), 0.7)
    save("sfx/hit.wav", sfx_hit())
    save("sfx/heavy_hit.wav", sfx_heavy_hit())
    save("sfx/swing.wav", sfx_swing(), 0.5)
    save("sfx/bell.wav", sfx_bell(), 0.6)
    save("sfx/count.wav", sfx_count())
    save("sfx/cheer.wav", sfx_cheer(), 0.6)
    save("sfx/boo.wav", sfx_boo(), 0.55)
    save("sfx/finisher.wav", sfx_finisher(), 0.5)
    save("sfx/crash.wav", sfx_crash())
    save("sfx/click.wav", sfx_click(), 0.35)
    save("sfx/rest.wav", sfx_rest(), 0.4)
