import numpy as np
from numpy.fft import fft
import matplotlib.pyplot as plt

N1 = 5  # núm. de amostras não nulas no pulso (aperiódico)
x = np.concatenate((np.ones(N1), np.zeros(2)))  # Sinal x[n]
halfN = 512
N = 2 * halfN  # Metade da dimensão da DFT e N
k = np.arange(N)  # Índices das componentes de freq.
wk = k * 2 * np.pi / N  # Frequências angulares
Xk_fft = fft(x, N)  # Usa 2N-DFT para obter N frequências positivas.
Xk_fft = Xk_fft[0:halfN]  # Descartar frequências negativas.
wk = (np.arange(halfN)) * (2 * np.pi / N)  # Grade de freq. positivas

plt.subplot(211)
plt.plot(wk, 20 * np.log10(abs(Xk_fft)))  # Em dB
plt.subplot(212)
plt.plot(wk, np.angle(Xk_fft) * 180 / np.pi)  # Em graus
plt.show()
