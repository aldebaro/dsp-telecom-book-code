import numpy as np
import matplotlib.pyplot as plt
from scipy.signal import periodogram

N = 300  # number of samples and FFT size
power_x = 600  # desired noise power in Watts
Fs = 1  # sampling frequency = BW = 1 Hertz

# Gaussian white noise
x = np.sqrt(power_x) * np.random.randn(N)

# Actual obtained power
actual_power = np.mean(x**2)
print(f'The actual obtained power: {actual_power}')

# Periodogram (two-sided, rectangular window)
F, Sk = periodogram(x, fs=Fs, window="boxcar", nfft=N, detrend=False, return_onesided=False)
F = np.mod(F, Fs)

# Plot periodogram
plt.subplot(211)
plt.plot(2 * np.pi * F, Sk)

# Theoretical PSD
Sx_th = power_x * np.ones(len(F))

# Mean of Sk (coincides with actual_power)
print(f'Mean of Sk: {np.mean(Sk)}')

# Periodogram standard deviation
print(f'Periodogram standard deviation: {np.std(Sk)}')

# Plot theoretical PSD
plt.plot(2 * np.pi * F, Sx_th, 'r:', linewidth=3)
plt.xlabel('Angular frequency (rad)')
plt.ylabel('PSD (W/DHz)')
plt.show()
