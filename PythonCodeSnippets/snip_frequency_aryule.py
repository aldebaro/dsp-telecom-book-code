import numpy as np
import matplotlib.pyplot as plt
from scipy.signal import lfilter, freqz
from scipy.signal import welch
from aryule_function import aryule

N = 100000
x = np.random.randn(N)  # WGN com média zero e variância unitária
Px = np.mean(np.abs(x) ** 2)  # potência do sinal de entrada
B = [4.0]  # numerador do filtro
A = [1.0, 0.5, 0.98]  # denominador do filtro
Fs = 1  # frequência de amostragem Fs = BW = 1 DHz
y = lfilter(B, A, x)  # realização de um processo AR(2)
Py = np.mean(np.abs(y) ** 2)  # potência de saída

for P in range(1, 5):  # varie a ordem do filtro
    f, Sy = welch(y, window="boxcar", nperseg=N, fs=Fs, noverlap=0, return_onesided=False)
    w, Hthe = freqz(B, A, worN=N, whole=True)
    Ahat, Perror, rc = aryule(y, P)  # estimar filtro de ordem P
    w, Hhat = freqz(np.sqrt(Perror), Ahat, worN=N, whole=True)

    plt.figure()
    plt.plot(np.fft.fftshift(2 * np.pi * f) + np.pi, 10 * np.log10(Sy), "r")
    plt.plot(w, 10 * np.log10(Px * np.abs(Hthe) ** 2), "k--")
    plt.plot(w, 10 * np.log10(np.abs(Hhat) ** 2), "b")
    plt.legend(["Welch", "Theoretical", "AR"])
    plt.show()
