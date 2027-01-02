import numpy as np
import matplotlib.pyplot as plt
import sincRec_fuction as sR

def rectpuls(t, width):
    """Gera um pulso retangular com largura especificada."""
    return np.where(np.abs(t) <= width / 2, 1, 0)

## Definir variáveis
Ts=0.2 #intervalo de amostragem (em segundos)
Fs=1/Ts #frequência de amostragem (5 Hz)
oversampling_factor = 200 #fator de sobreamostragem
textra = 0 #uma vez extra (1 segundo) para visualizar sincs
pulse_width = 0.2 #suporte dos retângulos (rects) em segundos
graph_overlay = True #permite plotar gráficos sobrepostos
## Gerar sinal xn amostrado a Fs
n= np.arange(-3,3+1)
xn=np.array([0, 0, 0, 1, -3, 3, 0]) #sinal com apenas três amostras não nulas
## Gerar versão sobreamostrada de xn
oversampled_Ts = Ts/oversampling_factor #novo valor de Ts
oversampled_n = np.arange(n[0]*oversampling_factor,n[-1]*oversampling_factor+1)
oversampled_t = oversampled_n*oversampled_Ts #tempo em segundos

oversampled_xn = rectpuls(oversampled_t,pulse_width) - \
                3*rectpuls(oversampled_t-Ts,pulse_width) + \
                3*rectpuls(oversampled_t-2*Ts,pulse_width) #definir o sinal
## Reconstrói o sinal a partir das amostras armazenadas em xn e compara com 
## o "ground truth" oversampled_xn
a=sR.ak_sinc_reconstruction(n,xn,Ts,oversampled_n,oversampled_xn,textra,graph_overlay)
