import numpy as np
import matplotlib.pyplot as plt
from scipy import signal

h = np.array([1.5, -2.0, 5.0, -2.0, 1.5])  # coeficientes do FIR simétrico
N = 8  # número de pontos da FFT
Fs = 44100  # frequência de amostragem (Hz)

H = np.fft.fft(h, N)  # calcular a FFT de N pontos
f = Fs / N * np.arange(0, N // 2 + 1)  # abscissa em Hz (largura do bin Fs/N)
p = np.unwrap(np.angle(H[: N // 2 + 1]))  # fase desenrolada (unwrapped) em rad

plt.figure()
plt.plot(f, p, "o-")
plt.xlabel("f (Hz)")
plt.ylabel("Phase (rad)")
plt.title("Unwrapped Phase of Symmetric FIR Filter")
plt.grid(True)

# índices baseados em 0 k1=1, k2=3 correspondem a k1=2, k2=4 baseados em 1 no MATLAB
k1 = 1
k2 = 3

# Calcular a derivada como a inclinação. Converter de Hz para rad/s primeiro:
groupDelay = -(p[k2] - p[k1]) / (2 * np.pi * (f[k2] - f[k1]))  # em segundos
groupDelayInSamples = np.round(2 * groupDelay * Fs) / 2  # quantizar com step=0.5

# Compara com scipy.signal.group_delay para frequências positivas
w, gd = signal.group_delay((h, [1.0]), w=2 * np.pi * f / Fs)

print(f"groupDelay = {groupDelay} s")
print(f"groupDelayInSamples = {groupDelayInSamples}")
print("scipy group_delay (samples) =", gd)
plt.show()
