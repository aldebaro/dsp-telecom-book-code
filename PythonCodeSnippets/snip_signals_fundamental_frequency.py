import matplotlib.pyplot as plt
import numpy as np
import pylab as pl
import scipy.signal as sp
from scipy.io.wavfile import write as wr

Fs = 44100  # frequência de amostragem
Ts = 1 / Fs  # intervalo de amostragem
minFOFrenquency = 80  # frequência F0 mínima em Hz
maxFOFrenquency = 300  # frequência F0 mínima em Hz
minFOPeriod = 1 / minFOFrenquency  # F0 correspondente (s)
maxFOPeriod = 1 / maxFOFrenquency  # F0 correspondente (s)
Nbegin = round(maxFOPeriod / Ts)  # número de defasagens (lags) para a freq. máx.
Nend = round(minFOPeriod / Ts)  # número de defasagens (lags) para a freq. mín.
# testar com um cosseno
y = np.cos(2 * np.pi * 300 * np.arange(0, 2 * Fs - 1) * Ts)  # 300 Hz, duração de 2 s
# Plotar y
plt.subplot(211)
plt.plot(Ts * np.arange(0, len(y)), y)
plt.xlabel("time(s)")
plt.ylabel("Signal y(t)")

# ACF com defasagem (lag) máxima Nend
lags = plt.acorr(y, normed=False, maxlags=Nend)[0]  # Retornando defasagens (lags)
R = plt.acorr(y, normed=False, maxlags=Nend)[1] / len(y)  # retornando R -> enviesada

firstIndex = np.where(lags == Nbegin)  # Encontrar o índice da defasagem (lag)
Rpartial = R[firstIndex[0][0] :]  # Apenas a região de interesse
Rmax = np.max(Rpartial)  # Máximo de Rpartial
relative_index_max = np.where(Rpartial == Rmax)
# Rpartial era apenas parte de R, portanto é necessário recalcular o índice
index_max = firstIndex + relative_index_max
lag_max = lags[index_max[0][0]]
# autocorrelação com abscissa normalizada
plt.subplot(212)
plt.plot(lags * Ts, R)
plt.plot(lag_max * Ts, Rmax, "X")  # mostrar o ponto
plt.xlabel("lag(s)")
plt.ylabel("Autocorrelation of y(t)")
plt.show()

F0 = 1 / (lag_max * Ts)  # frequência F0 estimada (Hz)
print(
    f"Rmax = {round(Rmax, 4)} lag_max= {round(lag_max, 4)} T= {round(lag_max*Ts, 4)}(s) Freq. = {F0} Hz\n"
)

# reproduz a freq. 3*F0
t = np.arange(0, 2, Ts)
aux = np.cos(2 * np.pi * 3 * F0 * t)
wr("Teste.wav", Fs, aux)  # Obter o áudio de exemplo na pasta
