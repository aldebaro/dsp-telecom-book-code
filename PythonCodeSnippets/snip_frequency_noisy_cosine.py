import numpy as np
import matplotlib.pyplot as plt
from scipy.signal import periodogram

N = 1024
A = 4  # Amplitude do cosseno de A Volts
Fs = 8000
Ts = 1 / Fs  # Frequência de amostragem (Hz) e período (s)
f0 = 915  # Frequência do cosseno em Hz
noise_power = 16  # Potência do ruído em Watts

# Gerar vetor de tempo
t = np.arange(N) * Ts

# Gerar cosseno com AWGN
noise = np.sqrt(noise_power) * np.random.randn(N)
x = A * np.cos(2 * np.pi * f0 * t) + noise

# Periodograma
f, P = periodogram(x, fs=Fs, window="boxcar", nfft=N, detrend=False, scaling="density")

# Plotar periodograma em escala dB
plt.plot(f, 10 * np.log10(P))
plt.xlabel('Frequency (Hz)')
plt.ylabel('Power/Frequency (dB/Hz)')
plt.show()
