import numpy as np
import matplotlib.pyplot as plt
from scipy.signal import periodogram

N = 1024
A = 4  # Cosine amplitude of A Volts
Fs = 8000
Ts = 1 / Fs  # Sampling frequency (Hz) and period (s)
f0 = 915  # Cosine frequency in Hz
noise_power = 16  # Noise power in Watts

# Generate time vector
t = np.arange(N) * Ts

# Generate cosine with AWGN
noise = np.sqrt(noise_power) * np.random.randn(N)
x = A * np.cos(2 * np.pi * f0 * t) + noise

# Periodogram
f, P = periodogram(x, fs=Fs, window="boxcar", nfft=N, detrend=False, scaling="density")

# Plot periodogram on a dB scale
plt.plot(f, 10 * np.log10(P))
plt.xlabel('Frequency (Hz)')
plt.ylabel('Power/Frequency (dB/Hz)')
plt.show()
