import numpy as np
import matplotlib.pyplot as plt
import sincRec_fuction as sR

'''
Signal Reconstruction using SINC fuction
Illustrate perfect sinc reconstruction: ak_sinc_reconstruction(n, x, Ts,n_oversampled, xo, textra)

Inputs:
n - vector with integers as abscissa of x
x - samples of signal to be reconstructed
Ts - sampling interval (in seconds)
n_oversampled - vector with integers as abscissa of oversampled x
xo - oversampled x, to be used for comparison purposes
textra - extra time (in s) to be added for visualization purposes

Outputs:
x_reconstructed - reconstructed signal
x_parcels - matrix with individual sincs used in x_reconstructed
t_oversampled - discrete-time in seconds, corresponding to input n_oversampled 
multiplied by the oversampled Ts
t_oversampled_expanded - similar to t_oversampled but with 
the addition of textra in the beginning and end    
'''

# Definir variáveis
max_n = 8  # n varia de -max_n a max_n
Ts = 0.2  # intervalo de amostragem (em segundos)
A = 4  # amplitude do cosseno, em Volts
Fs = 1 / Ts  # frequência de amostragem (5 Hz)
fc = Fs / 4  # frequência do cosseno (1.25 Hz)
oversampling_factor = 200  # fator de sobreamostragem
textra = 1 # uma vez extra (1 segundo) para visualizar sincs
graph_overlay = False #permite plotar gráficos sobrepostos

# Gerar sinal xn amostrado a Fs
n = np.arange(-max_n, max_n + 1)  # eixo de tempo discreto original como inteiros
t = n * Ts  # eixo de tempo amostrado original em segundos
xn = A * np.cos(2 * np.pi * fc * t)  # cosseno amostrado em Fs

# Gerar versão sobreamostrada de xn
oversampled_Ts = Ts / oversampling_factor  # novo valor de Ts
oversampled_n = np.arange(int(n[0] * oversampling_factor), int(n[-1] * oversampling_factor) + 1)
oversampled_t = oversampled_n * oversampled_Ts  # tempo em segundos
oversampled_xn = A * np.cos(2 * np.pi * fc * oversampled_t)  # cosseno sobreamostrado


# Reconstrói o sinal a partir das amostras armazenadas em xn e compara com
# o "ground truth" oversampled_xn
a=sR.ak_sinc_reconstruction(n, xn, Ts, oversampled_n, oversampled_xn, textra, graph_overlay) #Armazenar toda a saída
