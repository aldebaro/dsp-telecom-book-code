import numpy as np
import matplotlib.pyplot as plt

Fs = 8000  # frequência de amostragem (Hz)
Ts = 1 / Fs  # intervalo de amostragem (segundos)
f0 = 2400  # frequência do cosseno (Hz)
N = 40  # número de amostras desejadas
n = np.arange(N)  # gera a abscissa em tempo discreto
t = n * Ts  # eixo de tempo contínuo discretizado (s)
x = 6 * np.cos(2 * np.pi * f0 * t)  # amplitude = 6 V e frequência = f0 Hz

# Plotar sinal em tempo discreto
plt.subplot(2, 1, 1)
plt.plot(t, x)

# Criar uma versão sobreamostrada do sinal x
oversampling_factor = 200
oversampled_Ts = Ts / oversampling_factor
oversampled_n = np.arange(n[0] * oversampling_factor, n[-1] * oversampling_factor + 1)
oversampled_t = oversampled_n * oversampled_Ts  # tempo discreto sobreamostrado
xo = 6 * np.cos(2 * np.pi * f0 * oversampled_t)  # sinal em tempo discreto sobreamostrado

# Gráfico do sinal sobreamostrado
plt.subplot(2, 1, 2)
plt.plot(oversampled_t, xo)

# Exibir os gráficos
plt.tight_layout()
plt.show()
