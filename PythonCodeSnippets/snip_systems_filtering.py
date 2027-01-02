from scipy.signal import butter, lfilter, freqz, group_delay
import numpy as np
import matplotlib.pyplot as plt

# Filtro IIR
B, A = butter(8, 0.3)

# obter h[n], truncado em 50 amostras
delta = np.zeros(50)
delta[0] = 1.0
h = lfilter(B, A, delta)

# plota o atraso de grupo do filtro
w, gd = group_delay((B, A))
plt.figure()
plt.plot(w, gd)
plt.title("Group delay")

# sinal de entrada a ser filtrado, em Volts
x = np.concatenate((np.arange(1, 21), np.arange(20, 0, -1)))

# FFT de x, a ser lida em Volts
X = np.fft.fft(x) / len(x)

# convolução y=x*h
y = np.convolve(x, h)
