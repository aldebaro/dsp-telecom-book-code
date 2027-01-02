import numpy as np
import matplotlib.pyplot as plt

# Gerar sinal no domínio do tempo
Ts = 0.0001  # resolução no tempo
t = np.arange(0.0, 30.0 + Ts / 2.0, Ts)  # eixo do tempo
a = 0.9  # constante de decaimento
x = np.exp(-a * t)  # sinal

plt.figure()
plt.subplot(211)
plt.plot(t, x)
plt.xlabel("t (s)")
plt.ylabel("x(t) amplitude")

# Gerar ESD
f = np.linspace(-2.0, 2.0, 1000)  # eixo de frequência
Gf = 1.0 / ((2.0 * np.pi * f) ** 2 + a ** 2)  # ESD
plt.subplot(212)
plt.plot(f, Gf)
plt.xlabel("f (Hz)")
plt.ylabel("ESD (J/Hz)")
plt.tight_layout()

# Confirma o teorema de Parseval
energy_equation = 1.0 / (2.0 * a)  # teórico
energy_time = np.trapezoid(np.abs(x) ** 2, t)  # integração no tempo
df = 0.0001  # resolução em frequência
min_f = -1000.0
max_f = 1000.0
f_grid = np.arange(min_f, max_f + df / 2.0, df)  # eixo de frequência
Gf_grid = 1.0 / ((2.0 * np.pi * f_grid) ** 2 + a ** 2)
energy_frequency = np.trapezoid(Gf_grid, f_grid)  # integração na frequência

print(f"Theoretical energy = {energy_equation:.6f} Joules")
print(f"Integration in time = {energy_time:.6f} Joules")
print(f"Integration in frequency = {energy_frequency:.6f} J")

# Energia na banda de frequência dada
min_f_band = 0.2
max_f_band = 1.0
f_band = np.arange(min_f_band, max_f_band + df / 2.0, df)
Gf_band = 1.0 / ((2.0 * np.pi * f_band) ** 2 + a ** 2)
energy_band = 2.0 * np.trapezoid(Gf_band, f_band)  # fator de 2 bilateral
print(f"Energy in band = {energy_band:.6f} Joules")

plt.show()
