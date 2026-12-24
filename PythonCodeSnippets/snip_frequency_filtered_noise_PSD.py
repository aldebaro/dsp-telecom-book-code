import numpy as np
import matplotlib.pyplot as plt
from scipy.signal import welch, windows

rng = np.random.default_rng(0)
N = 3000  # total number of signal samples
L = 4  # number of non-zero samples of h[n]
power_x = 600.0  # noise power in Watts
x = np.sqrt(power_x) * rng.standard_normal(N)  # Gaussian white noise
h = np.ones(L)  # shaping pulse with square waveform
y = np.convolve(h, x)  # filter signal x with filter

Nfft = 256  # segment length M and also FFT dimension
Fs = 2.0 * np.pi  # sampling frequency for discrete-time PSD
w, Sy_pwelch = welch(
    y,
    window=windows.hamming(Nfft),
    nperseg=Nfft,
    fs=Fs,
    detrend=False,
    return_onesided=False,
)
w = np.mod(w, Fs)
idx = np.argsort(w)
w, Sy_pwelch = w[idx], Sy_pwelch[idx]

H = np.fft.fft(h, 4 * N)  # DTFT (sampled) of the impulse response
Sy_th = power_x * (np.abs(H) ** 2)  # PSD theoretical expression

plt.figure()
plt.plot(w, 2.0 * np.pi * Sy_pwelch, label="Welch")  # scale by 2*pi for discrete-time PSD
plt.plot(np.linspace(0.0, 2.0 * np.pi, len(H), endpoint=False), Sy_th, "r", label="Theoretical")
plt.xlabel("Angular frequency (rad)")
plt.ylabel("PSD")
plt.legend()
plt.show()
