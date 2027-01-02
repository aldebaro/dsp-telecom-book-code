import numpy as np
import matplotlib.pyplot as plt
from scipy import signal

f_notch = 60.0  # frequência notch em Hz
BW_3dB = 4.0  # Largura de banda de 3 dB em Hz
Fs = 400.0  # frequência de amostragem em Hz
Omega_0 = 2 * np.pi * (f_notch / Fs)  # frequência angular digital
r = np.exp(-(BW_3dB / Fs) * np.pi)  # raio dos polos

notch_zeros = [np.exp(1j * Omega_0), np.exp(-1j * Omega_0)]
notch_poles = [r * np.exp(1j * Omega_0), r * np.exp(-1j * Omega_0)]
Bz_notch = np.real(np.poly(notch_zeros))  # numerador B(z)
Az_notch = np.real(np.poly(notch_poles))  # denominador A(z)

print("r =", r)
print("Bz_notch =", Bz_notch)
print("Az_notch =", Az_notch)

w, H = signal.freqz(Bz_notch, Az_notch, worN=512)
mag_dB = 20 * np.log10(np.maximum(np.abs(H), 1e-12))
phase_deg = np.unwrap(np.angle(H)) * 180.0 / np.pi

plt.figure()
plt.subplot(2, 1, 1)
plt.plot(w / np.pi, mag_dB)
plt.ylabel("Magnitude (dB)")
plt.title("Notch Filter Frequency Response (f_notch = 60 Hz, Fs = 400 Hz)")
plt.grid(True)

plt.subplot(2, 1, 2)
plt.plot(w / np.pi, phase_deg)
plt.xlabel("Normalized Frequency (x pi rad/sample)")
plt.ylabel("Phase (degrees)")
plt.grid(True)
plt.tight_layout()
plt.show()
