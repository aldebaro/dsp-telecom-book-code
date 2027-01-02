import numpy as np
from scipy.signal import firwin

Fs = 44100  # freq. de amostragem (todas as freqs. em Hz)
N = 100  # ordem do filtro (N+1 coeficientes)
Fc1 = 8400  # Primeira frequência de corte
Fc2 = 13200  # Segunda frequência de corte

# Calcula as frequências de corte normalizadas
Wn = np.array([Fc1, Fc2]) / (Fs / 2)

# Gerar os coeficientes do filtro FIR usando o método 'stop' e janela de Hamming
B = firwin(N+1, Wn, pass_zero='bandstop', window='hamming')

# B são os coeficientes do filtro resultante

print(B)