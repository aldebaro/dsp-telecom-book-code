import numpy as np
import matplotlib.pyplot as plt
from scipy.signal import lfilter, freqz
from scipy.signal import welch
from aryule_function import aryule

N = 100000
x = np.random.randn(N)  # WGN com média zero e variância unitária
y = lfilter([4], [1, 0.5, 0.98], x)  # realização de um processo AR(2)
A, Perror, rc = aryule(y, 2)  # estimar filtro via LPC
# valores de entrada de pwelch
noverlap = 50
Nfft = 2048
Fs = 1

f, Pxx = welch(
    y,
    fs=Fs,
    window=np.hamming(Nfft),
    noverlap=noverlap,
    nperseg=Nfft,
    return_onesided=False,
)  # PSD
# Pxx = 2*np.pi*Pxx

w, H = freqz(1, A, worN=Nfft, whole=True)  # obter a resposta em frequência de H(z)
Shat = Perror * (np.abs(H) ** 2)  # obter a PSD estimada via modelo autorregressivo

plt.figure()
plt.plot(
    np.fft.fftshift(2 * np.pi * f) + np.pi, 10 * np.log10(Pxx), label="Estimated PSD"
)  # Plotar a PSD estimada
plt.plot(w, 10 * np.log10(Shat), label="AR Model PSD")  # Plotar a PSD do modelo AR
plt.xlabel(r"$\Omega$ (rad)")
plt.ylabel("S(e^{j$\Omega$})  dBW/Dhz")
plt.legend()
plt.axis("tight")
plt.show()
