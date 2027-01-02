import numpy as np
import matplotlib.pyplot as plt
from scipy import signal

Fs = 1000.0  # frequência de amostragem em Hz
fc = 50.0  # frequência de corte do filtro em Hz
B, A = signal.butter(4, fc / (Fs / 2.0))  # Filtro Butterworth de 4ª ordem

N = 100  # número de amostras na resposta ao impulso hn
impulse = np.zeros(N)
impulse[0] = 1.0
hn = signal.lfilter(B, A, impulse)  # resposta ao impulso
Hf = np.fft.fftshift(np.fft.fft(hn))  # DTFT amostrada

# ENBW bilateral correspondente a enbw(hn, Fs) do MATLAB (~102.42 Hz);
# a ENBW unilateral é equivalentBW / 2 (~51.21 Hz).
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
