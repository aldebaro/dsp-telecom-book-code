import numpy as np
from scipy.signal import periodogram

# Definindo variáveis
N = 1024
n = np.arange(N)  # Vetor coluna n
A = 10
x = A * np.cos((2 * np.pi / 64) * n)  # Gerando cosseno com período 64
Fs = 500  # Fs = BW = 500 Hz
BW = Fs

# Periodograma unilateral
f_uni, S_uni = periodogram(x, fs=Fs, window="boxcar", nfft=N, detrend=False, return_onesided=True)

# Periodograma bilateral
f_bil, S_bil = periodogram(x, fs=Fs, window="boxcar", nfft=N, detrend=False, return_onesided=False)
f_bil = np.mod(f_bil, Fs)  # mapear frequências negativas para [Fs/2, Fs)

# Potência para o periodograma unilateral
Power = (BW / N) * np.sum(S_uni)

# Potência para o periodograma bilateral
Power2 = (BW / N) * np.sum(S_bil)

print(f"Power = {Power}")
print(f"Power2 = {Power2}")
print(f"length(f_uni) = {len(f_uni)}, f_uni[-1] = {f_uni[-1]}")
print(f"length(f_bil) = {len(f_bil)}, f_bil[-1] = {f_bil[-1]}")
