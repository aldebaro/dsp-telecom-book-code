import numpy as np
import matplotlib.pyplot as plt

def rectpuls(t, width):
    """Gera um pulso retangular com largura especificada."""
    return np.where(np.abs(t) <= width / 2, 1, 0)

# Intervalo de amostragem em segundos
Ts = 0.001
# Tempo discreto em segundos
t = np.arange(-1.6, 1.6, Ts)
# Largura de suporte deste retângulo em segundos
pulse_width = 0.2
# Define o sinal
x = (
    rectpuls(t, pulse_width)
    - 3 * rectpuls(t - 0.2, pulse_width)
    + 3 * rectpuls(t - 0.4, pulse_width)
)
# Plota como um sinal contínuo
plt.plot(t, x)
plt.xlabel("t")
plt.ylabel("x(t)")
plt.show()
