#  import matplotlib.pyplot as plt
import time as tm

import numpy as np
import scipy.fft as sp

n = 2**20  # obtendo o comprimento da FFT

xs = np.float32(np.random.rand(n))  # Gerar sinal aleatório com precisão simples
xd = np.random.rand(n)  # Gerar sinal aleatório com precisão dupla

tic = tm.time()  # iniciando o tempo
xs = sp.fft(xs)  # Fazendo uma FFT com precisão simples
toc = tm.time()  # parando o tempo
# Visualizando o tempo
print(f"single precision: ")
print("Elapsed time is " + str(toc - tic) + " seconds.")

tic = tm.time()  # iniciando o tempo
xd = sp.fft(xd)  # Fazendo uma FFT com precisão dupla
toc = tm.time()  # parando o tempo
# Visualizando o tempo
print(f"double precision: ")
print("Elapsed time is " + str(toc - tic) + " seconds.")
