import numpy as np
import matplotlib.pyplot as plt
from lasse.util.ak_functions import ak_sinc_reconstruction

# Definir variáveis
max_n = 8 #n varia de -max_n a max_n
Ts=0.2 #intervalo de amostragem (em segundos)
A=4 #amplitude do cosseno, em Volts
Fs=1/Ts #frequência de amostragem (5 Hz)
fc=Fs/2 #frequência do cosseno (2.5 Hz)
oversampling_factor = 200 #fator de sobreamostragem
textra = 1 #uma vez extra (1 segundo) para visualizar sincs
# Gerar sinal xn amostrado a Fs
n=np.arange(-max_n,max_n + 1) #eixo de tempo discreto original como inteiros
t=np.arange(-max_n,max_n + 1)*Ts #eixo de tempo amostrado original em segundos
xn=A*np.cos(2*np.pi*fc*t - np.pi/2) #cosseno amostrado em Fs
# Gerar versão sobreamostrada de xn
oversampled_Ts = Ts/oversampling_factor #novo valor de Ts
oversampled_n = np.arange(n[0]*oversampling_factor,n[-1]*oversampling_factor + 1)
oversampled_t = oversampled_n*oversampled_Ts #tempo em segundos
oversampled_xn=A*np.cos(2*np.pi*fc*oversampled_t - np.pi/2) #cosseno sobreamostrado
# Reconstrói o sinal a partir das amostras armazenadas em xn e compara com 
# o "ground truth" oversampled_xn
ak_sinc_reconstruction(n,xn,Ts,oversampled_n,oversampled_xn,textra)
plt.show()