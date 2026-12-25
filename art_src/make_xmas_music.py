"""Makes mus_xmas.ogg: Jingle Bells and Deck the Halls (carols in the public domain), arranged
and played by this script.
Run:  python art_src/make_xmas_music.py mus_xmas.ogg
It prints the loop's start and end in seconds, for xmas_init() in scr_xmas.
"""
import sys
import numpy as np, soundfile as sf
from scipy.signal import fftconvolve, butter, sosfilt

SR = 44100
rng = np.random.default_rng(12)
N = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}


def midi(n):
    a = 1 if "#" in n else (-1 if "b" in n else 0)
    return 12 * (int(n[-1]) + 1) + N[n[0]] + a


def hz(m): return 440 * 2 ** ((m - 69) / 12)


def env(n, a, d, r=0.03):
    t = np.arange(n) / SR
    e = np.minimum(1, t / a) * np.exp(-t / d)
    k = min(n, int(r * SR)); e[-k:] *= np.linspace(1, 0, k)
    return e


def bell(m, dur):                   # glockenspiel
    n = int(SR * min(2.2, dur + 1.1)); t = np.arange(n) / SR; f = hz(m)
    s = sum(a * np.sin(2 * np.pi * f * k * t) * np.exp(-t * d) for k, a, d in ((1, 1, 2.6), (2.756, .38, 6), (5.404, .18, 12)))
    return s * env(n, .001, 9)


def flute(m, dur):
    n = int(SR * dur * .96); t = np.arange(n) / SR; f = hz(m)
    ph = 2 * np.pi * f * t + .035 * f / 6 * np.sin(2 * np.pi * 5.6 * t) * np.minimum(1, t * 4) * .4
    s = np.sin(ph) + .25 * np.sin(2 * ph) + .08 * np.sin(3 * ph)
    return s * np.minimum(1, t / .03) * np.minimum(1, (n - np.arange(n)) / (SR * .05))


def pluck(m, dur):                  # pizzicato strings
    n = int(SR * .5); t = np.arange(n) / SR; f = hz(m)
    return sum(np.sin(2 * np.pi * f * k * t) / k ** 1.3 * np.exp(-t * (5 + 3 * k)) for k in range(1, 7)) * env(n, .003, 5)


def strings(m, dur):
    n = int(SR * (dur + .12)); t = np.arange(n) / SR; s = 0
    for c in (-7, 0, 6):
        f = hz(m + c / 100); s = s + sum(np.sin(2 * np.pi * f * k * t + c) / k for k in range(1, 8))
    return s / 3 * np.minimum(1, t / .09) * np.minimum(1, (n - np.arange(n)) / (SR * .14))


def bass(m, dur):
    n = int(SR * dur * .9); t = np.arange(n) / SR; f = hz(m)
    return (np.sin(2 * np.pi * f * t) + .45 * np.sin(4 * np.pi * f * t) + .15 * np.sin(6 * np.pi * f * t)) * env(n, .006, .45)


HP = butter(4, 6500, "hp", fs=SR, output="sos")
def sleigh(v):
    n = int(SR * .16); t = np.arange(n) / SR
    s = sosfilt(HP, rng.normal(size=n)) * np.exp(-t * 26) * .7
    for f in (7100, 8350, 9620, 11800): s += .25 * np.sin(2 * np.pi * f * t + rng.random() * 6) * np.exp(-t * 20)
    return s * v
def kick():
    n = int(SR * .2); t = np.arange(n) / SR
    return np.sin(2 * np.pi * (48 * t + 9 * (1 - np.exp(-t * 32)) / 3)) * np.exp(-t * 17)
def snare(v):
    n = int(SR * .14); t = np.arange(n) / SR
    return (sosfilt(butter(2, [900, 7000], "bp", fs=SR, output="sos"), rng.normal(size=n)) * np.exp(-t * 28) + .3 * np.sin(2 * np.pi * 190 * t) * np.exp(-t * 34)) * v


CH = {"C": "C3 E4 G4", "G": "G2 D4 G4", "G7": "G2 F4 B4", "F": "F2 A3 F4", "Am": "A2 C4 E4", "D7": "D3 F#4 C4", "Dm": "D3 F4 A4", "E7": "E2 G#4 D4", "Em": "E2 G4 B4", "A7": "A2 C#4 G4"}
# (tune: "note:beats", chords one per bar)
JB_V = ("G4 E5 D5 C5 G4:3 G4:.5 G4:.5 G4 E5 D5 C5 A4:4 A4 F5 E5 D5 B4:4 G5 G5 F5 D5 E5:4 "
        "G4 E5 D5 C5 G4:4 G4 E5 D5 C5 A4:3 A4 A4 F5 E5 D5 G5 G5 G5 G5 A5 G5 F5 D5 C5:2 G5:2", "C C C F F G7 G7 C C C C F F G7 G7 C")
JB_C = ("E5 E5 E5:2 E5 E5 E5:2 E5 G5 C5:1.5 D5:.5 E5:4 F5 F5 F5:1.5 F5:.5 F5 E5 E5 E5:.5 E5:.5 {} ", "C C C C F C ")
JB = (JB_C[0].format("E5 D5 D5 E5 D5:2 G5:2") + JB_C[0].format("G5 G5 F5 D5 C5:4"), JB_C[1] + "D7 G7 " + JB_C[1] + "G7 C")
DH = ("G5:1.5 F5:.5 E5 D5 C5 D5 E5 C5 D5:.5 E5:.5 F5:.5 D5:.5 E5:1.5 D5:.5 C5 B4 C5:2 " * 2 +
      "D5:1.5 E5:.5 F5 D5 E5:1.5 F5:.5 G5 D5 E5:.5 F#5:.5 G5 A5:.5 B5:.5 C6 B5 A5 G5:2 "
      "G5:1.5 F5:.5 E5 D5 C5 D5 E5 C5 A5:.5 A5:.5 A5:.5 A5:.5 G5:1.5 F5:.5 E5 D5 C5:2",
      "C C G7 C C C G7 C G C G G C C F C")
BPM = 176
B = 60 / BPM
L = int(SR * 130); mix = np.zeros((L, 2))


def put(s, t, g, pan=0.0):
    i = int(t * SR); s = s[:max(0, L - i)]
    mix[i:i + len(s), 0] += s * g * np.sqrt((1 - pan) / 2); mix[i:i + len(s), 1] += s * g * np.sqrt((1 + pan) / 2)


def parse(tune): return [(midi(w.split(":")[0]), float(w.split(":")[1]) if ":" in w else 1.0) for w in tune.split()]


def section(t0, tune, chords, key=0, lead="bell", full=True, beats=4, pickup=0):
    t = t0
    for k, (m, d) in enumerate(parse(tune)):
        m += key
        if lead in ("bell", "both"): put(bell(m + 12, d * B), t, .20, .25)
        if lead in ("flute", "both"): put(flute(m + (0 if lead == "both" else 12), d * B), t, .15, -.2)
        if full: put(strings(m - 12 if m > 72 else m, d * B), t, .035, -.4)
        t += d * B
    t1 = t0 + pickup * B
    ch = chords.split() if isinstance(chords, str) else chords
    for c, name in enumerate(ch):
        root, a, b = [midi(x) + key for x in CH[name].split()]
        tb = t1 + c * beats * B
        for k in range(beats):
            tk = tb + k * B
            if k % (2 if beats == 4 else 3) == 0: put(bass(root if k == 0 else root + (7 if beats == 4 else 0) - (12 if root + 7 > 52 + key else 0), B * 1.1), tk, .34); put(kick(), tk, .42)
            else:
                for q, p in ((a, .35), (b, .5), (root + 24, .1)): put(pluck(q, B), tk, .10, p)
                if full: put(snare(.5), tk, .16, -.1)
            put(sleigh(1), tk, .10, .15); put(sleigh(.55), tk + B / 2, .10, .15)
        if full:
            for q in (a, b): put(strings(q, beats * B), tb, .022, .3)
    return max(t, t1 + len(ch) * beats * B)


t = 0.05
for k in range(16): put(sleigh(.5 + k / 30), t + k * B / 2, .13, .15)      # the sleigh comes nearer
t += 8 * B
t = section(t, *JB, lead="both")
loop_a = t
t = section(t, *JB_V, lead="flute", full=False)
t = section(t, *JB, lead="both")
t = section(t, *DH, key=2, lead="bell")
t = section(t, *JB, key=2, lead="both")
loop_b = t
section(t, JB_V[0], JB_V[1], lead="flute", full=False)                     # what follows a late jump back
end = int((loop_b + 3.4) * SR)
# A small hall round it all.
n = int(SR * 1.1); ir = rng.normal(size=(n, 2)) * np.exp(-np.arange(n) / SR * 5.2)[:, None]
ir = sosfilt(butter(1, 4200, fs=SR, output="sos"), ir, axis=0); ir /= np.sqrt((ir ** 2).sum(0))
wet = np.stack([fftconvolve(mix[:, c], ir[:, c])[:L] for c in range(2)], 1)
out = mix + wet * .22
# The loop's end runs into its start: the start's sound is faded in just before the end.
x = int(.05 * SR); a, b = int(loop_a * SR), int(loop_b * SR)
w = np.linspace(0, 1, x)[:, None]
out[b - x:b] = out[b - x:b] * (1 - w) + out[a - x:a] * w
out[b:b + 3 * SR] = out[a:a + 3 * SR]
out = out[:end]; out[-int(.3 * SR):] *= np.linspace(1, 0, int(.3 * SR))[:, None]
out = np.tanh(out / np.abs(out).max() * 1.5) * .8
out *= .115 / np.sqrt((out ** 2).mean())           # as loud as the other tunes
with sf.SoundFile(sys.argv[1], "w", SR, 2, format="OGG", subtype="VORBIS") as fo:
    for i in range(0, len(out), SR): fo.write(out[i:i + SR].astype(np.float32))
print("loop: [%.6f, %.6f]  length %.1f s  rms %.3f" % (loop_a, loop_b, len(out) / SR, np.sqrt((out ** 2).mean())))
