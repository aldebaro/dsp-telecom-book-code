import numpy as np
import matplotlib.pyplot as plt
from scipy import signal

h = np.array([1.5, -2.0, 5.0, -2.0, 1.5])  # coefficients of symmetric FIR
N = 8  # number of FFT points
Fs = 44100  # sampling frequency (Hz)

H = np.fft.fft(h, N)  # calculate FFT of N points
f = Fs / N * np.arange(0, N // 2 + 1)  # abscissa in Hz (bin width Fs/N)
p = np.unwrap(np.angle(H[: N // 2 + 1]))  # unwrapped phase in rad

plt.figure()
plt.plot(f, p, "o-")
plt.xlabel("f (Hz)")
plt.ylabel("Phase (rad)")
plt.title("Unwrapped Phase of Symmetric FIR Filter")
plt.grid(True)

# 0-based indices k1=1, k2=3 correspond to MATLAB 1-based k1=2, k2=4
k1 = 1
k2 = 3

# Calculate derivative as the slope. Convert from Hz to rad/s first:
groupDelay = -(p[k2] - p[k1]) / (2 * np.pi * (f[k2] - f[k1]))  # in seconds
groupDelayInSamples = np.round(2 * groupDelay * Fs) / 2  # quantize with step=0.5

# Compare against scipy.signal.group_delay for positive frequencies
w, gd = signal.group_delay((h, [1.0]), w=2 * np.pi * f / Fs)

print(f"groupDelay = {groupDelay} s")
print(f"groupDelayInSamples = {groupDelayInSamples}")
print("scipy group_delay (samples) =", gd)
plt.show()
