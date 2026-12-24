import numpy as np
import matplotlib.pyplot as plt
from scipy import signal

Fs = 1000.0  # sampling frequency in Hz
fc = 50.0  # filter cutoff frequency in Hz
B, A = signal.butter(4, fc / (Fs / 2.0))  # 4th-order Butterworth filter

N = 100  # number of samples in impulse response hn
impulse = np.zeros(N)
impulse[0] = 1.0
hn = signal.lfilter(B, A, impulse)  # impulse response
Hf = np.fft.fftshift(np.fft.fft(hn))  # sampled DTFT

# Two-sided ENBW matching MATLAB's enbw(hn, Fs) (~102.42 Hz);
# the one-sided ENBW is equivalentBW / 2 (~51.21 Hz).
equivalentBW = Fs * np.sum(hn ** 2) / (np.sum(hn) ** 2)
print(f"2-sided ENBW = {equivalentBW:.6f} Hz (1-sided ENBW = {equivalentBW / 2:.6f} Hz)")

freq = np.arange(-Fs / 2, Fs / 2, Fs / N)
HfdB = 20 * np.log10(np.maximum(np.abs(Hf), 1e-12))
maxHfMagnitude = np.max(HfdB)
thresholdPlot = 160.0  # dB
minHfMagnitude = max(maxHfMagnitude - thresholdPlot, np.min(HfdB))

plt.figure()
plt.plot(freq, HfdB, label="Actual filter")
plt.plot(
    [-equivalentBW, -equivalentBW],
    [minHfMagnitude, maxHfMagnitude],
    "r--",
    linewidth=2,
    label="Equivalent",
)
plt.plot(
    [equivalentBW, equivalentBW],
    [minHfMagnitude, maxHfMagnitude],
    "r--",
    linewidth=2,
)
plt.plot(
    [-equivalentBW, equivalentBW],
    [maxHfMagnitude, maxHfMagnitude],
    "r--",
    linewidth=2,
)
plt.axis([-Fs / 2, Fs / 2, minHfMagnitude, maxHfMagnitude + 1])
plt.xlabel("f (Hz)")
plt.ylabel("dB")
plt.title(f"ENBW = {equivalentBW:.2f} Hz (2-sided)")
plt.legend()
plt.grid(True)
plt.show()
