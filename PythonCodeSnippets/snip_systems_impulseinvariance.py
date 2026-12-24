import numpy as np
import matplotlib.pyplot as plt
from scipy import signal

# Sampling period
Ts = 0.5

# Define H(s) = Bs / As
Bs = np.array([4.0])
As = np.poly([-2, -3])

# Impulse invariance conversion to H(z) via partial fraction expansion
rs, ps, ks = signal.residue(Bs, As)
pz = np.exp(ps * Ts)
rz = rs * Ts
Bz, Az = signal.invresz(rz, pz, ks)
Bz = np.real_if_close(Bz)
Az = np.real_if_close(Az)

# Create h(t) to compare
t = np.arange(0, 10 + Ts, Ts)
ht = 4 * (np.exp(-2 * t) - np.exp(-3 * t))

# Discrete-time h[n] from H(z) = Bz / Az
impulse = np.zeros(len(t))
impulse[0] = 1.0
hn = signal.lfilter(Bz, Az, impulse)

# Error from vectors
h_Error = Ts * ht - hn
print(f"mean square error (MSE) = {np.mean(h_Error ** 2)}")

# Compare curves
plt.plot(t, Ts * ht, label=r"$T_s \times h(t)$")
plt.plot(t, hn, "rx", label=r"$h(nT_s)$ that has same amplitudes of $h[n]$")
plt.legend()
plt.xlabel("time (s)")
plt.show()
