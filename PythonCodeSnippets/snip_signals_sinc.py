import matplotlib.pyplot as plt
import numpy as np
from scipy.special import sinc

Ts = 0.001  # intervalo de amostragem (em segundos)
xi = 0.2  # suporte da sinc em segundos
gamma = 0.5  # deslocamento no tempo
t = np.arange(-1.6, 1.6+Ts, Ts)  # definir eixo de tempo discreto com resolução fina
x = 3 * sinc((t - gamma) / xi)  # definir o sinal x(t)
plt.plot(t, x)
plt.show()