import numpy as np
import matplotlib.pyplot as plt
from scipy.signal import lfilter, freqz
from scipy.signal import welch
from aryule_function import aryule

N = 100000
x = np.random.randn(N)  # WGN com média zero e variância unitária
Fs = 600  # frequência de amostragem assumida em Hz
y = lfilter([4], [1, 0.5, 0.98], x)  # realização de um processo AR(2)

A, Perror, rc = aryule(y, 2)  # estimar filtro via LPC
noverlap = 50
Nfft = 2048
f, Pxx = welch(y, fs=Fs, nperseg=Nfft, noverlap=noverlap)
w, H = freqz(1, A, worN=Nfft)
N0div2 = Perror / Fs
Shat = N0div2 * (np.abs(H) ** 2)
Shat = np.concatenate(([Shat[0]], 2 * Shat[1:]))

# Plotar a PSD
plt.plot(f, 10 * np.log10(Pxx), label="Welch PSD")
plt.plot(w * Fs / (2 * np.pi), 10 * np.log10(Shat), "k", label="Estimated PSD (AR)")
plt.xlabel("Frequency [Hz]")
plt.ylabel("Power/Frequency [dB/Hz]")
plt.title("Welch Power Spectral Density Estimate")
plt.grid()
plt.tight_layout()
plt.show()
