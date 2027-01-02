import numpy as np
from matplotlib import pyplot as plt

T0 = 0.2  # ciclo de trabalho ("duty cycle") do pulso (intervalo com amplitude não nula): 0.2 s
Ts = 2e-3  # intervalo de amostragem: 2 ms
N = T0/Ts  # número de amostras para representar o "ciclo de trabalho" (duty cycle) do pulso
A = 4  # amplitude do pulso: 4 Volts
pulse = A * np.hstack([np.zeros(int(N)),
                       np.ones(int(N)), np.zeros(int(4*N))])  # pulso
triangle = Ts*np.convolve(pulse, pulse)  # convolução contínua (aprox.)
print(f'Convolution peak at {T0} is {(A**2)*T0}')
plt.subplots_adjust(hspace=0.4)
myaxis = [-0.2, 0.6, -1, 5]  # mostrar este intervalo
plt.subplot(2, 1, 1)
t = Ts * (np.arange(0, len(pulse)) - N + 1)  # eixo do tempo, criar tempo "negativo"
plt.plot(t, pulse, color='g')
plt.ylabel('p(t)')
plt.axis(myaxis)
plt.title('Pulse')
plt.subplot(212)
t = Ts * (np.arange(0, len(triangle)) - 2 * N + 1)
h = plt.plot(t, triangle)
plt.ylabel('p(t)*p(t)')
plt.annotate(
    'peak',
    xy=(0.2, 3.2),
    xytext=(0.5, 2),
    arrowprops=dict(arrowstyle="->", facecolor='black'),
    horizontalalignment='center', verticalalignment='bottom')
plt.xlabel('time (s)')
plt.axis(myaxis)
plt.title('Convolution')
plt.show()
