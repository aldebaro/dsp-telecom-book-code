from scipy.io import wavfile
import numpy as np
import matplotlib.pyplot as plt

# Lê o arquivo wav
Fs, h = wavfile.read("impulseResponses.wav")

# quando o segundo \delta[n] ocorre em impulses.wav
nstart = 11026

# o segmento termina antes do terceiro \delta[n] em impulses.wav
nend = 22050

# segmentar e converter h para double
h = h[nstart:nend].astype(float)

# é conveniente tornar N um número par para usar N/2
N = len(h) - 1

# calcular a FFT
H = np.fft.fft(h, N)

# desenrolar a fase (unwrap) para frequências positivas.
p = np.unwrap(np.angle(H[: N // 2 + 1]))

# criar abscissa em kHz. Fs/N é a largura do bin
f = Fs / N * np.arange(0, N / 2 + 1) / 1000

# plotar
plt.plot(f, p)
plt.xlabel("f (kHz)")
plt.ylabel("angle{H(f)} (rad)")

# escolha quaisquer 2 pontos
k1 = 1500
k2 = 4000

# Calcular a derivada como a inclinação. Converter de kHz para rad/s primeiro:
groupDelayInSeconds = -np.arctan2(p[k2] - p[k1], 2 * np.pi * 1000 * (f[k2] - f[k1]))
