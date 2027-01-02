import numpy as np
import matplotlib.pyplot as plt
from scipy.signal import periodogram

N = 128
n = np.arange(N)  # número de amostras
Fs = 2000  # largura de banda em Hertz, equivalente à frequência de amostragem
dW = (2 * np.pi) / N  # Largura do bin da FFT em radianos, para definir cossenos
k1, k2 = N // 4, N // 8
W1, W2 = k1 * dW, k2 * dW  # definir frequências em radianos
x = 10 * np.cos(W1 * n) + 1 * np.cos(W2 * n)  # soma de cossenos centrados em bins

Sdef = (np.abs(np.fft.fft(x)) ** 2) / (N * Fs)  # periodograma pela definição
Sdef = np.concatenate(([Sdef[0]], 2 * Sdef[1 : N // 2], [Sdef[N // 2]]))  # unilateral
f, S = periodogram(x, fs=Fs, window="boxcar", nfft=N, detrend=False)

Power_freq = (Fs / N) * np.sum(S)  # estimar potência (watts) no domínio da frequência
Power_time = np.mean(x**2)  # estimar potência (watts) no domínio do tempo
print(f"Power_freq = {Power_freq:.4f} W, Power_time = {Power_time:.4f} W")

plt.plot(f, 10 * np.log10(Sdef), "-x", label="via definition")
plt.plot(f, 10 * np.log10(S), "-ro", label="via SciPy")
plt.legend()
plt.xlabel("f (Hz)")
plt.ylabel("S(f) (dBW/Hz)")
plt.grid(True)
plt.show()
