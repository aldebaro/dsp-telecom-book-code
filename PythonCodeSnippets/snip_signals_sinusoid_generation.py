import matplotlib.pyplot as plt
import numpy as np
import pylab as pl
from scipy.io import wavfile

Fs = 8000  # Definindo uma frequência de amostragem (Hz)
Ts = 1 / Fs  # Definindo um período de amostragem (segundos)
N = 20000  # Número de amostras
f0 = 600  # Frequência do cosseno em Hz
# Primeiro método para gerar um cosseno com frequência igual a 600 Hz
t = np.arange(0, (N - 1) * Ts, Ts)  # Tempo contínuo discretizado (segundos)
x1 = 500 * np.cos(2 * np.pi * f0 * t)
# Segundo método: trabalhar em tempo discreto
w0 = 2 * np.pi * f0 * Ts  # w0 é a frequência angular em tempo discreto (radianos)
n = np.arange(0, N - 1, 1)  # Usando um eixo em tempo discreto
x2 = 500 * np.cos(w0 * n)  # Obtendo esse cosseno agora com este novo método
# Obtendo o erro entre esses dois métodos
Error = x1 - x2
print("Average error =", np.mean(Error))
plt.plot(n, Error)
pl.show()
wavfile.write("output.wav", Fs, x1.astype(np.int16))  # salvar o primeiro sinal em um arquivo wav. 

#Obs: Se você não ouvir o áudio, tente aumentar (x100) a amplitude do cosseno


