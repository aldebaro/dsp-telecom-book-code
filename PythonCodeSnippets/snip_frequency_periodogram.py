import numpy as np
import matplotlib.pyplot as plt
from scipy.signal import periodogram

N = 16
alpha = 2
A = 10
n = np.arange(N)
x = A * np.cos((2 * np.pi * alpha / N) * n)  # gerar cosseno
BW = 1  # é um sinal em tempo discreto, assumir BW=1 Hz
Sk = (1 / (N * BW)) * np.abs(np.fft.fft(x)) ** 2  # Periodograma conforme definido no texto
Power = (BW / N) * np.sum(Sk)  # Obter potência a partir do periodograma

_, Smatlab = periodogram(x, fs=BW, nfft=N, return_onesided=False)  # de f=0 a 1 dHz
M = len(Smatlab)  # periodograma usou preenchimento com zeros (zero-padding) e PSD unilateral
dhertz = (1 / N) * np.arange(-N / 2, N / 2)  # frequência normalizada
Power2 = (BW / N) * np.sum(Smatlab)  # Potência a partir da função periodograma

W = 2 * np.pi * dhertz  # converter a abscissa para Omega em radianos

# plotar o periodograma
plt.figure()
plt.subplot(211)
plt.stem(W, np.fft.fftshift(Smatlab))
plt.stem(W, np.fft.fftshift(Sk), 'xr')
plt.show()