import numpy as np
import matplotlib.pyplot as plt


# Função personalizada para imitar a rectpuls do MATLAB
def rectpuls(t, width):
    return np.where(np.abs(t) <= width / 2, 1, 0)


# Simulando um sinal em tempo contínuo usando plot
Ts = 0.001  # Intervalo de amostragem em segundos
t = np.arange(-0.8, 0.8 + Ts, Ts)  # Tempo discreto em segundos
pulse_width = 0.2  # Suporte deste rect em segundos
tc = 0.4  # Centro (em segundos) deste rect
A = 2.5  # Amplitude (em Volts) deste rect
x = A * rectpuls(t - tc, pulse_width)

plt.subplot(2, 1, 1)
plt.plot(t, x)  # Plotar como um sinal em tempo contínuo
plt.xlabel("t")
plt.ylabel("x(t)")

# Tornando explícito que o sinal é de tempo discreto usando stem
n = np.arange(-10, 11)  # Tempo discreto em segundos
pulse_width = 5  # Suporte deste rect em amostras
nc = -3  # Centro (em amostras) deste rect
A = 7  # Amplitude (em Volts) deste rect
x = A * rectpuls(n - nc, pulse_width)

plt.subplot(2, 1, 2)
plt.stem(n, x)  # Plotar como um sinal em tempo discreto
plt.xlabel("n")
plt.ylabel("x[n]")

plt.show()
