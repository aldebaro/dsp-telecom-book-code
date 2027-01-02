import numpy as np
from scipy.signal import welch
from scipy.fftpack import fft

N = 1000
x = 10 * np.cos(2 * np.pi / 64 * np.arange(N))  # gerar um cosseno
Xk = (np.abs(fft(x, N)) / N) ** 2  # Espectro MS |Xk|^2
Fs = 2 * np.pi
window = np.hamming(128)  # especifica Fs e a janela
f, Pxx = welch(
    x, Fs, window=window, nperseg=128, return_onesided=False
)  # Estimativa de Welch
H = 2 * np.pi * Pxx * np.sum(window**2) / np.sum(window) ** 2  # escalar para MS
print("Peak from pwelch = {} Watts".format(np.max(H)))
print("Peak when using one FFT = {} W".format(np.max(Xk)))
