import numpy as np
from numpy.fft import fft
import matplotlib.pyplot as plt

N = 20  # Tamanho da DFT
N1 = 5  # núm. de amostras não nulas no pulso (aperiódico)
x = np.concatenate((np.ones(N1), np.zeros(N - N1)))  # sinal x[n]
N2 = 512  # núm. de amostras da expressão teórica da DTFT
k = np.arange(N2)  # Índices das componentes de freq.
wk = k * 2 * np.pi / N2  # Frequências angulares
Xk_fft = fft(x)  # Usa DFT de N pontos para amostrar a DTFT
Xk_theory = (np.sin(wk * N1 / 2) / np.sin(wk / 2)) * np.exp(-1j * wk * (N1 - 1) / 2)
Xk_theory[0] = N1  # Tratar 0/0 (NaN) em k=0

plt.subplot(211)
plt.stem(2 * np.pi * np.arange(N) / N, abs(Xk_fft), basefmt="")
plt.plot(wk, abs(Xk_theory), "r")
plt.subplot(212)
plt.stem(2 * np.pi * np.arange(N) / N, np.angle(Xk_fft), basefmt="")
plt.plot(wk, np.angle(Xk_theory), "r")
plt.show()
