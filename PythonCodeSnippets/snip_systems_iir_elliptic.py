import numpy as np
from scipy import signal

# Specifications given in continuous-time:
Fp = 100.0  # Passband Frequency (Hz)
Fr = 150.0  # Stopband Frequency (Hz)
Apass = 4.0  # Maximum passband attenuation (ripple) (dB)
Astop = 20.0  # Minimum stopband attenuation (dB)
Fs = 500.0  # in Hertz

# Convert to discrete-time using the fundamental relation w = W * Fs
Wp = 2 * np.pi * Fp / Fs  # in rad
Wr = 2 * np.pi * Fr / Fs  # in rad

# Convert to continuous-time using pre-warping (illustrating another Fs2)
Fs2 = 0.5
wp = 2 * Fs2 * np.tan(Wp / 2)  # in rad/s
wr = 2 * Fs2 * np.tan(Wr / 2)  # in rad/s

# Design analog filter (analog=True imposes continuous-time)
N, w_passband = signal.ellipord(wp, wr, Apass, Astop, analog=True)
Bs, As = signal.ellip(N, Apass, Astop, w_passband, analog=True)
print(f"Analog order N = {N}, w_passband = {w_passband}")

# Convert to discrete-time using bilinear
Bz, Az = signal.bilinear(Bs, As, Fs2)
print("Bz =", Bz)
print("Az =", Az)

# Check values at wp, wr, Wp, and Wr:
s_wp = 1j * wp
Hs_at_wp = 20 * np.log10(np.abs(np.polyval(Bs, s_wp) / np.polyval(As, s_wp)))
s_wr = 1j * wr
Hs_at_wr = 20 * np.log10(np.abs(np.polyval(Bs, s_wr) / np.polyval(As, s_wr)))
z_Wp = np.exp(1j * Wp)
Hz_at_Wp = 20 * np.log10(np.abs(np.polyval(Bz, z_Wp) / np.polyval(Az, z_Wp)))
z_Wr = np.exp(1j * Wr)
Hz_at_Wr = 20 * np.log10(np.abs(np.polyval(Bz, z_Wr) / np.polyval(Az, z_Wr)))

print(f"Hs_at_wp = {Hs_at_wp:.4f} dB, Hs_at_wr = {Hs_at_wr:.4f} dB")
print(f"Hz_at_Wp = {Hz_at_Wp:.4f} dB, Hz_at_Wr = {Hz_at_Wr:.4f} dB")

# Direct digital design (hiding the bilinear step):
N2, W_passband = signal.ellipord(Wp / np.pi, Wr / np.pi, Apass, Astop)
Bz2, Az2 = signal.ellip(N2, Apass, Astop, W_passband)
print(f"Direct digital N = {N2}, W_passband = {W_passband}")
print("Bz2 =", Bz2)
print("Az2 =", Az2)
