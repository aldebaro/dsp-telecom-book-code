'''
Referências:
https://docs.scipy.org/doc/scipy/reference/generated/scipy.signal.firls.html
'''
from scipy.signal import freqz, firls
from matplotlib import pyplot as plt
import numpy as np

f = np.array([[0, 0.25], [0.3, 0.55], [0.6, 0.85], [0.9, 1]]) # frequências
A = np.array([[1, 1], [0, 0], [1, 1], [0, 0]]) # amplitudes desejadas
M = 20  # ordem do filtro
numtaps = M+1  # número de taps, que é a ordem FIR mais 1. Precisa ser ímpar
W = [1000, 1, 1, 1]  # pesos, a primeira banda passante é priorizada

B = firls(numtaps, f, A, weight=W)  # Projetar filtro FIR usando firls
w, Hz = freqz(B)  # Calcula a resposta em frequência em tempo discreto
plt.plot(w,np.abs(Hz)) # plotar a magnitude
