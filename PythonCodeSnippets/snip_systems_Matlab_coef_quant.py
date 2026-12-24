import numpy as np
import matplotlib.pyplot as plt
from scipy.signal import ellipord, ellip, zpk2tf


def quantize_signed_fixed(x, bi, bf):
    """Quantize real array x to signed fixed-point Q(bi).(bf) (nearest + saturate)."""
    scale = 2.0**bf
    min_val = -(2.0**bi)
    max_val = (2.0**bi) - (1.0 / scale)
    xq = np.round(np.asarray(x, dtype=float) * scale) / scale
    return np.clip(xq, min_val, max_val)


# Design the 8th-order elliptic bandpass filter (as in snip_systems_coefficient_quantization)
Apass = 5       # maximum passband ripple (dB)
Astop = 40      # minimum stopband attenuation (dB)
Fs = 500        # sampling frequency (Hz)
Wr1, Wp1 = 10 / (Fs / 2), 20 / (Fs / 2)
Wp2, Wr2 = 120 / (Fs / 2), 140 / (Fs / 2)
N, Wp = ellipord([Wp1, Wp2], [Wr1, Wr2], Apass, Astop)
z, p, k = ellip(N, Apass, Astop, Wp, btype="band", output="zpk")
B, A = zpk2tf(z, p, k)

bi = 7           # number of bits for integer part
bf = 8           # number of bits for fractional part
b = bi + bf + 1  # total number of bits, including sign bit (16-bit signed Q7.8)
Bq = quantize_signed_fixed(B, bi, bf)  # quantize coefficients of B(z) using Q7.8
Aq = quantize_signed_fixed(A, bi, bf)  # quantize coefficients of A(z) using Q7.8

# Plot pole-zero diagram of the quantized filter (equivalent to MATLAB's zplane(double(Bq), double(Aq)))
zeros_q = np.roots(Bq)
poles_q = np.roots(Aq)
theta = np.linspace(0, 2 * np.pi, 512)

fig, ax = plt.subplots()
ax.plot(np.cos(theta), np.sin(theta), "k--", linewidth=0.8)
ax.plot(np.real(zeros_q), np.imag(zeros_q), "bo", fillstyle="none", label="Zeros")
ax.plot(np.real(poles_q), np.imag(poles_q), "rx", markersize=8, label="Poles")
ax.axhline(0, color="gray", linewidth=0.5)
ax.axvline(0, color="gray", linewidth=0.5)
ax.set_aspect("equal", "box")
ax.set_xlabel("Real Part")
ax.set_ylabel("Imaginary Part")
ax.set_title(f"Pole-Zero Plot of Q{bi}.{bf} ({b}-bit) Quantized Filter")
ax.legend()
ax.grid(True)
plt.show()
