import numpy as np
import matplotlib.pyplot as plt
from scipy.signal import welch
from scipy.signal.windows import hamming
from scipy.fft import fft

N = 1024  # Número de amostras
x = 10 * np.cos(2 * 3 / 64 * np.arange(N))  # gerar um cosseno
Xk = (np.abs(fft(x)) / N) ** 2  # Espectro MS: |DTFS|^2
Fs = 2 * np.pi  # especifica a frequência de amostragem
myWindow = hamming(N)  # especifica uma janela de Hamming
_, H = welch(
    x, fs=Fs, window=myWindow, nfft=N, return_onesided=False
)  # Estimativa de Welch
H = Fs * H * np.sum(myWindow**2) / np.sum(myWindow) ** 2  # escalar para MS
plt.plot(Xk, marker="X")  # comparar
plt.plot(H, marker=".")
