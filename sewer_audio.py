# Som ambiente dos bueiros (feito aqui, sem baixar nada): água correndo no canal, gotas pingando com eco
# de túnel e um ronco grave bem baixo. Sai um .wav em loop (sem emenda); o ffmpeg converte para mp3.
# uso: python sewer_audio.py saida.wav
import sys
import numpy as np

SR = 44100
DUR = 36.0
rng = np.random.default_rng(11)
n = int(SR * DUR)
tail = int(SR * 3.0)
tot = n + tail


def lowpass(x, fc):
    X = np.fft.rfft(x)
    f = np.fft.rfftfreq(len(x), 1 / SR)
    X *= 1 / np.sqrt(1 + (f / fc) ** 4)
    return np.fft.irfft(X, len(x))


def bandpass(x, lo, hi):
    X = np.fft.rfft(x)
    f = np.fft.rfftfreq(len(x), 1 / SR)
    X *= (1 / np.sqrt(1 + (lo / np.maximum(f, 1)) ** 4)) * (1 / np.sqrt(1 + (f / hi) ** 4))
    return np.fft.irfft(X, len(x))


def norm(x):
    return x / (np.max(np.abs(x)) + 1e-9)


t = np.arange(tot) / SR
out = np.zeros((tot, 2))

# água correndo: ruído marrom grave + chiado médio que oscila devagar (borbulhas)
for ch in range(2):
    white = rng.standard_normal(tot)
    brown = np.cumsum(white)
    brown -= lowpass(brown, 8)          # tira o desvio muito lento
    flow = norm(lowpass(brown, 380)) * 0.32
    hiss = norm(bandpass(rng.standard_normal(tot), 900, 3200))
    mod = 0.55 + 0.45 * np.sin(2 * np.pi * (0.13 + 0.05 * ch) * t + ch) * np.sin(2 * np.pi * 0.37 * t)
    gurg = norm(bandpass(rng.standard_normal(tot), 180, 700)) * (0.5 + 0.5 * np.sin(2 * np.pi * 1.7 * t + ch * 2)) ** 3
    out[:, ch] += flow + hiss * 0.07 * mod + gurg * 0.10

# ronco grave distante
rumble = np.sin(2 * np.pi * 47 * t) * (0.5 + 0.5 * np.sin(2 * np.pi * 0.05 * t)) * 0.05
out[:, 0] += rumble
out[:, 1] += rumble

# gotas: "plink" curto que sobe de tom, em lugares diferentes (esquerda/direita)
drips = np.zeros((tot, 2))
pos = 0.4
while pos < DUR:
    f0 = rng.uniform(700, 1400)
    L = int(SR * 0.09)
    tt = np.arange(L) / SR
    freq = f0 * (1 + 1.4 * (1 - np.exp(-tt / 0.012)))
    ph = 2 * np.pi * np.cumsum(freq) / SR
    env = np.exp(-tt / rng.uniform(0.018, 0.035)) * (1 - np.exp(-tt / 0.0015))
    s = np.sin(ph) * env * rng.uniform(0.25, 0.6)
    i = int(pos * SR)
    pan = rng.uniform(0.15, 0.85)
    drips[i:i + L, 0] += s * (1 - pan)
    drips[i:i + L, 1] += s * pan
    pos += rng.uniform(0.35, 2.2)

# eco de túnel: resposta ao impulso com cauda que some em ~1,6 s
ir_len = int(SR * 1.8)
ti = np.arange(ir_len) / SR
for ch in range(2):
    ir = rng.standard_normal(ir_len) * np.exp(-ti / 0.32)
    ir[:int(SR * 0.012)] *= 0.2
    ir = lowpass(ir, 2600)
    ir /= np.sqrt(np.sum(ir ** 2))
    wet = np.fft.irfft(np.fft.rfft(drips[:, ch], tot + ir_len) * np.fft.rfft(ir, tot + ir_len))[:tot]
    out[:, ch] += drips[:, ch] * 0.7 + wet * 0.9
    flow_wet = np.fft.irfft(np.fft.rfft(out[:, ch], tot + ir_len) * np.fft.rfft(ir, tot + ir_len))[:tot]
    out[:, ch] = out[:, ch] * 0.75 + flow_wet * 0.25

# loop sem emenda: a cauda do fim entra por cima do começo
fade = np.linspace(0, 1, tail)[:, None]
loop = out[:n].copy()
loop[:tail] = loop[:tail] * fade + out[n:n + tail] * (1 - fade)
loop -= loop.mean(axis=0)
loop = loop / np.max(np.abs(loop)) * 0.7
pcm = (loop * 32767).astype('<i2')

import wave
w = wave.open(sys.argv[1], 'wb')
w.setnchannels(2)
w.setsampwidth(2)
w.setframerate(SR)
w.writeframes(pcm.tobytes())
w.close()
print('ok', sys.argv[1], '%.1f s' % DUR)
