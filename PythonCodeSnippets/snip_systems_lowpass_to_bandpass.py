import numpy as np
import matplotlib.pyplot as plt
from scipy import signal

N = 4  # ordem do protótipo (a ordem passa-faixa é 2N = 8)
B, A = signal.butter(N, 1, analog=True)  # protótipo com cutoff=1 rad/s
Bnew, Anew = signal.lp2bp(B, A, wo=50, bw=30)  # center=50 rad/s, bw=30 rad/s

print("Bnew =", Bnew)
print("Anew =", Anew)

w, h = signal.freqs(Bnew, Anew)

plt.figure()
plt.subplot(2, 1, 1)
plt.loglog(w, np.abs(h))
plt.title("Analog Bandpass Butterworth (wo = 50 rad/s, bw = 30 rad/s)")
plt.ylabel("Magnitude")
plt.grid(True, which="both")

plt.subplot(2, 1, 2)
plt.semilogx(w, np.unwrap(np.angle(h)) * 180.0 / np.pi)
plt.xlabel("Frequency (rad/s)")
plt.ylabel("Phase (degrees)")
plt.grid(True, which="both")
plt.tight_layout()
plt.show()
