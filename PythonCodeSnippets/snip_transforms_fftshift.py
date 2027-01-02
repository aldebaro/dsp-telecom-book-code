import numpy as np
from numpy.fft import fft, fftshift
import matplotlib.pyplot as plt

N = 12  # Período em amostras
n = np.arange(N)  # Vetor representando a abscissa
A = 10
x = A * np.cos(np.pi / 6 * n + np.pi / 3)  # Cosseno com amplitude de 10 V
X = (1 / N) * fft(x)  # Calcular a DFT e normalizar para obter a DTFS
k = np.arange(-N / 2, N / 2)  # Faixa com k negativo (assume N par)
X[abs(X) < 1e-12] = 0  # Descartar valores pequenos (erros numéricos)
X = fftshift(X)  # Reorganiza para representar frequências negativas.

plt.subplot(211)
plt.stem(k, abs(X), basefmt="")
plt.subplot(212)
plt.stem(k, np.angle(X), basefmt="")
plt.show()
