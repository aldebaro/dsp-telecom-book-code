import numpy as np
import matplotlib.pyplot as plt
import sincRec_fuction as sR

## Definir variáveis
Ts=0.1 #intervalo de amostragem (em segundos)
Fs=1/Ts #frequência de amostragem (5 Hz)
oversampling_factor = 200 #fator de sobreamostragem
textra = 0.5 #uma vez extra (2 segundos) para visualizar sincs
graph_overlay = False #permite plotar gráficos sobrepostos
sinc_support = 0.2 #suporte da sinc em segundos
n= np.arange(-8,12+1)#segmento de amostras de interesse
## Gerar sinal xn amostrado a Fs
t=n*Ts #eixo de tempo discreto em segundos
xn = np.sinc(t/sinc_support) - 3*np.sinc((t-0.2)/sinc_support) + \
    3*np.sinc((t-0.4)/sinc_support) #definir o sinal amostrado
## Gerar versão sobreamostrada de xn
oversampled_Ts = Ts/oversampling_factor #novo valor de Ts
oversampled_n = np.arange(n[0]*oversampling_factor,n[-1]*oversampling_factor + 1)
oversampled_t = oversampled_n*oversampled_Ts #tempo em segundos
oversampled_xn = np.sinc(oversampled_t/sinc_support) - \
                3*np.sinc((oversampled_t-0.2)/sinc_support) + \
                3*np.sinc((oversampled_t-0.4)/sinc_support) #sinal sobreamostrado
## Reconstrói o sinal a partir das amostras armazenadas em xn e compara com 
## o "ground truth" oversampled_xn

a=sR.ak_sinc_reconstruction(n,xn,Ts,oversampled_n,oversampled_xn,textra, graph_overlay) #Armazenar toda a saída
