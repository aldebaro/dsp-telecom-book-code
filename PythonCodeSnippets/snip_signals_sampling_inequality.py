import matplotlib.pyplot as plt
import numpy as np

Fs = 20  # Frequência de amostragem
Ts = 1 / Fs  # Período de amostragem
f0 = Fs / 2  # A frequência de um sinal deve ser no máximo metade da frequência de amostragem.
t = np.arange(0, 1, Ts)  # Eixo de tempo discreto, 0 a 1 segundo
theta1 = np.pi / 4  # Definir um ângulo
A1 = 1 / (np.cos(theta1))  # Definir uma amplitude
X1 = A1 * np.cos(
    2 * np.pi * f0 * t + theta1
)  # Definir um cosseno que não obedece ao teorema da amostragem
theta2 = 0  # Definir outro ângulo, diferente de theta1
A2 = 1 / (np.cos(theta2))  # Definir uma amplitude
X2 = A2 * np.cos(
    2 * np.pi * f0 * t + theta2
)  # Definir um cosseno que não obedece ao teorema da amostragem
plt.figure()
plt.title("Sampling theorem was not obeyed. Cannot distinguish the 2 signals!")
plt.plot(t, X1, "go-")
plt.plot(t, X2, "rx-")
plt.show()
