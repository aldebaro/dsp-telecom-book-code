import numpy as np
import matplotlib.pyplot as plt
from scipy.signal import freqz


def force_stable_minimum_phase(B, tol=1e-3):
    """Return a minimum-phase polynomial Bmin with the same magnitude response as B."""
    B = np.asarray(B, dtype=float)
    B_roots = np.roots(B)
    outside = np.abs(B_roots) > 1.0
    B_roots[outside] = 1.0 / np.conj(B_roots[outside])
    on_circle = np.abs(np.abs(B_roots) - 1.0) < tol
    B_roots[on_circle] = (1.0 - tol) * np.exp(1j * np.angle(B_roots[on_circle]))
    Bmin = np.poly(B_roots)
    Bmin = np.sqrt(np.sum(B**2) / np.sum(np.abs(Bmin) ** 2)) * Bmin
    return np.real(Bmin)


B_roots = [
    2 * np.exp(1j * np.pi / 4),
    2 * np.exp(-1j * np.pi / 4),
    0.7 * np.exp(1j * np.pi / 8),
    0.7 * np.exp(-1j * np.pi / 8),
]
B = np.real(np.poly(B_roots))  # construct B(z) of H(z) = B(z)/A(z)
A = np.real(np.poly([0.4, 0.5, 0.6, 0.5j, -0.5j, 0.3j, -0.3j]))  # arbitrary
Bmin = force_stable_minimum_phase(B)  # move zeros inside unit circle

w, H = freqz(B, A)              # frequency response for original H(z)
w, Hmin = freqz(Bmin, A)        # frequency response for minimum-phase H(z)
w_norm = w / np.pi

fig, (ax1, ax2) = plt.subplots(2, 1, sharex=True)
ax1.plot(w_norm, np.abs(H), label="non-min")
ax1.plot(w_norm, np.abs(Hmin), "--", label="min-phase")
ax1.set_ylabel("Magnitude")
ax1.legend()
ax1.grid(True)

ax2.plot(w_norm, np.unwrap(np.angle(H)), label="non-min")
ax2.plot(w_norm, np.unwrap(np.angle(Hmin)), "--", label="min-phase")
ax2.set_xlabel(r"Normalized Frequency ($\times \pi$ rad/sample)")
ax2.set_ylabel("Phase (rad)")
ax2.grid(True)

plt.tight_layout()
plt.show()
