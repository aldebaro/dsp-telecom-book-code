import numpy as np
import matplotlib.pyplot as plt
from scipy import signal

# Passband specifications given in discrete-time:
Wp = np.pi * np.array([0.2, 0.4])  # Passband Frequencies (rad)
Wr = np.pi * np.array([0.1, 0.5])  # Stopband (rejection) Frequencies (rad)
Apass = 3  # Maximum passband attenuation (ripple) (dB)
Astop = 30  # Minimum stopband attenuation (dB)

# Choose convenient sampling frequency
Fs = 0.5  # in Hertz

# Map from discrete to continuous-time using pre-warping
wp = 2 * Fs * np.tan(Wp / 2)  # in rad/s
wr = 2 * Fs * np.tan(Wr / 2)  # in rad/s

# Design analog filter (analog=True imposes continuous-time)
N, w_design = signal.cheb2ord(wp, wr, Apass, Astop, analog=True)
Bs, As = signal.cheby2(N, Astop, w_design, btype="bandpass", analog=True)
print(f"N = {N}, w_design = {w_design}")

w_s, Hs = signal.freqs(Bs, As)
plt.figure(1)
plt.subplot(2, 1, 1)
plt.loglog(w_s, np.abs(Hs))
plt.title("Analog Chebyshev Type II Bandpass Filter")
plt.ylabel("Magnitude")
plt.grid(True, which="both")
plt.subplot(2, 1, 2)
plt.semilogx(w_s, np.unwrap(np.angle(Hs)) * 180.0 / np.pi)
plt.xlabel("Frequency (rad/s)")
plt.ylabel("Phase (degrees)")
plt.grid(True, which="both")

# Convert to discrete-time using bilinear
Bz, Az = signal.bilinear(Bs, As, Fs)
print("Bz =", Bz)
print("Az =", Az)

w_z, Hz = signal.freqz(Bz, Az)
plt.figure(2)
plt.subplot(2, 1, 1)
plt.plot(w_z / np.pi, 20 * np.log10(np.maximum(np.abs(Hz), 1e-12)))
plt.title("Digital Bandpass Filter via Bilinear Transform")
plt.ylabel("Magnitude (dB)")
plt.grid(True)
plt.subplot(2, 1, 2)
plt.plot(w_z / np.pi, np.unwrap(np.angle(Hz)) * 180.0 / np.pi)
plt.xlabel("Normalized Frequency (x pi rad/sample)")
plt.ylabel("Phase (degrees)")
plt.grid(True)

# Check some results:
s = 1j * wp
Hs_at_wp = 20 * np.log10(np.abs(np.polyval(Bs, s) / np.polyval(As, s)))
z = np.exp(1j * Wp)
H_at_Wp = 20 * np.log10(np.abs(np.polyval(Bz, z) / np.polyval(Az, z)))
z = np.exp(1j * Wr)
H_at_Wr = 20 * np.log10(np.abs(np.polyval(Bz, z) / np.polyval(Az, z)))

print("Hs_at_wp (dB) =", Hs_at_wp)
print("H_at_Wp (dB) =", H_at_Wp)
print("H_at_Wr (dB) =", H_at_Wr)
plt.show()
