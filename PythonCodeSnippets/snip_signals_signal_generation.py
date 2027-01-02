import matplotlib.pyplot as plt
import numpy as np

Fs=8000 # frequência de amostragem (Hz)
Ts=1/Fs # intervalo de amostragem (segundos)
f0=400 # frequência do cosseno (Hz)
N=100 # número de amostras desejadas
n=np.arange(N) # gera a abscissa em tempo discreto, de n=0 a N-1
t=n*Ts # eixo de tempo contínuo discretizado (s)
x=6* np.cos (2*np.pi*f0*t) # amplitude = 6 V e frequência = f0 Hz
plt.stem(n,x) # plota o sinal em tempo discreto
plt.show() # o plt exige este comando para exibir os gráficos