import numpy as np
import matplotlib.pyplot as plt

# Generate time-domain signal
Ts = 0.0001  # resolution in time
t = np.arange(0.0, 30.0 + Ts / 2.0, Ts)  # time axis
a = 0.9  # decay constant
x = np.exp(-a * t)  # signal

plt.figure()
plt.subplot(211)
plt.plot(t, x)
plt.xlabel("t (s)")
plt.ylabel("x(t) amplitude")

# Generate ESD
f = np.linspace(-2.0, 2.0, 1000)  # frequency axis
Gf = 1.0 / ((2.0 * np.pi * f) ** 2 + a ** 2)  # ESD
plt.subplot(212)
plt.plot(f, Gf)
plt.xlabel("f (Hz)")
plt.ylabel("ESD (J/Hz)")
plt.tight_layout()

# Confirm Parseval theorem
energy_equation = 1.0 / (2.0 * a)  # theoretical
energy_time = np.trapezoid(np.abs(x) ** 2, t)  # integration in time
df = 0.0001  # resolution in frequency
min_f = -1000.0
max_f = 1000.0
f_grid = np.arange(min_f, max_f + df / 2.0, df)  # frequency axis
Gf_grid = 1.0 / ((2.0 * np.pi * f_grid) ** 2 + a ** 2)
energy_frequency = np.trapezoid(Gf_grid, f_grid)  # integration in frequency

print(f"Theoretical energy = {energy_equation:.6f} Joules")
print(f"Integration in time = {energy_time:.6f} Joules")
print(f"Integration in frequency = {energy_frequency:.6f} J")

# Energy in given frequency band
min_f_band = 0.2
max_f_band = 1.0
f_band = np.arange(min_f_band, max_f_band + df / 2.0, df)
Gf_band = 1.0 / ((2.0 * np.pi * f_band) ** 2 + a ** 2)
energy_band = 2.0 * np.trapezoid(Gf_band, f_band)  # two-sided factor of 2
print(f"Energy in band = {energy_band:.6f} Joules")

plt.show()
