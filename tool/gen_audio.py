import numpy as np, wave, os
from pathlib import Path

SR = 44100
OUT = str(Path(__file__).resolve().parent.parent / "assets" / "audio")
os.makedirs(OUT, exist_ok=True)

def write(name, data):
    data = np.clip(data, -1, 1)
    pcm = (data * 32767).astype("<i2")
    with wave.open(os.path.join(OUT, name), "wb") as f:
        f.setnchannels(1); f.setsampwidth(2); f.setframerate(SR)
        f.writeframes(pcm.tobytes())

def bandpass(x, lo, hi):
    n = len(x)
    X = np.fft.rfft(x)
    freqs = np.fft.rfftfreq(n, 1/SR)
    return np.fft.irfft(X * ((freqs > lo) & (freqs < hi)), n)

rng = np.random.default_rng(11)

# 1) 撕胶带（保持）
dur = 0.42
n = int(SR * dur)
t = np.linspace(0, dur, n, endpoint=False)
noise = rng.standard_normal(n)
crackle = np.zeros(n)
pos = 0
while pos < n:
    step = int(SR * rng.uniform(0.006, 0.018))
    amp = rng.uniform(0.35, 1.0)
    length = int(SR * rng.uniform(0.003, 0.010))
    seg = np.exp(-np.linspace(0, 6, length)) * amp
    end = min(pos + length, n)
    crackle[pos:end] += seg[:end-pos]
    pos += step
body = bandpass(noise * crackle, 900, 6500)
env = np.sin(np.pi * np.clip(t / dur, 0, 1)) ** 0.7
tape = body * env * 0.55 + bandpass(noise, 150, 700) * env * 0.06
write("tape_peel.wav", tape)

# 2) 中性笔在纸上写字：短促的沙沙声，几段笔画组成
dur2 = 0.44
n2 = int(SR * dur2)
t2 = np.linspace(0, dur2, n2, endpoint=False)
scratch = np.zeros(n2)
pos = 0
while pos < n2:
    seg_len = int(SR * rng.uniform(0.05, 0.11))
    end = min(pos + seg_len, n2)
    if end <= pos:
        break
    # 单段笔画：噪声 + 轻微起伏
    seg = rng.standard_normal(end - pos)
    wiggle = 0.55 + 0.45 * np.abs(np.sin(np.linspace(0, rng.uniform(2, 5) * np.pi, end - pos)))
    scratch[pos:end] += seg * wiggle
    pos = end + int(SR * rng.uniform(0.015, 0.045))  # 笔画之间的停顿

scratch = bandpass(scratch, 1400, 7500)
# 整体起落包络，避免突然出现
overall = np.minimum(1, t2 / 0.03) * np.minimum(1, (dur2 - t2) / 0.05)
pen = scratch * overall * 0.30
# 一点点纸纤维的低频
pen += bandpass(rng.standard_normal(n2), 300, 900) * overall * 0.015
write("pen_scratch.wav", pen)

for f in ("marker_squeak.wav",):
    p = os.path.join(OUT, f)
    if os.path.exists(p):
        os.remove(p)
print(sorted(os.listdir(OUT)))
