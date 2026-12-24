import numpy as np
from scipy.signal import periodogram

# Defining variables
N = 1024
n = np.arange(N)  # Column vector n
A = 10
x = A * np.cos((2 * np.pi / 64) * n)  # Generating cosine with period 64
Fs = 500  # Fs = BW = 500 Hz
BW = Fs

# Unilateral periodogram
f_uni, S_uni = periodogram(x, fs=Fs, window="boxcar", nfft=N, detrend=False, return_onesided=True)

# Bilateral periodogram
f_bil, S_bil = periodogram(x, fs=Fs, window="boxcar", nfft=N, detrend=False, return_onesided=False)
f_bil = np.mod(f_bil, Fs)  # map negative frequencies to [Fs/2, Fs)

# Power for the unilateral periodogram
Power = (BW / N) * np.sum(S_uni)

# Power for the bilateral periodogram
Power2 = (BW / N) * np.sum(S_bil)

print(f"Power = {Power}")
print(f"Power2 = {Power2}")
print(f"length(f_uni) = {len(f_uni)}, f_uni[-1] = {f_uni[-1]}")
print(f"length(f_bil) = {len(f_bil)}, f_bil[-1] = {f_bil[-1]}")
