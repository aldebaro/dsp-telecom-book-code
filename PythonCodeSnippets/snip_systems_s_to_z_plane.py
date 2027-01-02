import numpy as np
import matplotlib.pyplot as plt
from scipy import signal

# Definir parâmetros
chebyshev_filter_type = 1  # 1 tem ondulação (ripple) na banda passante, 2 na banda de rejeição
filter_order = 4  # Ordem do filtro H(s)
z_to_s_mapping = "s = z * Fs"  # alguma transformação

if chebyshev_filter_type == 1:
    w_filter = 8  # frequência da banda passante (rad/s)
    passband_ripple = 1  # ondulação (ripple) máxima na banda passante (dB)
    Bs, As = signal.cheby1(filter_order, passband_ripple, w_filter, analog=1)
elif chebyshev_filter_type == 2:
    w_filter = 15  # frequência da banda de rejeição (rad/s)
    stopband_ripple = 40  # ondulação abaixo do valor de pico na banda passante (dB)
    Bs, As = signal.cheby2(filter_order, stopband_ripple, w_filter, analog=1)

Fs = (20 * w_filter) / (2 * np.pi)  # escolha a frequência de amostragem (Hz)

# Plotar H(s) e a correspondente H(z)
slim = 20
aux1 = np.linspace(-slim, slim, 100)
Xs, Ys = np.meshgrid(aux1, aux1)
s = Xs + 1j * Ys
Hs = np.divide(np.polyval(Bs, s), np.polyval(As, s))

zlim = 10
Xz, Yz = np.meshgrid(
    np.linspace(-zlim, zlim, 100) / Fs, np.linspace(-zlim, zlim, 100) / Fs
)
z = Xz + 1j * Yz

# para cada ponto z no plano Z, encontra s e o valor correspondente H(s)
# s = (2 * Fs * (z - 1)) / (z + 1)  # use bilinear transformation
exec(z_to_s_mapping)  # para cada z, encontra o s correspondente
Hz = np.divide(np.polyval(Bs, s), np.polyval(As, s))

# Plotar em dB
fig1 = plt.figure(1)
ax1 = fig1.add_subplot(111, projection="3d")
ax1.plot_surface(Xs, Ys, 20 * np.log10(np.abs(Hs)), cmap="viridis")
ax1.set_xlabel("Re{s} (σ)")
ax1.set_ylabel("Im{s} (jω)")
ax1.set_zlabel("20 log10 |H(s)|")

fig2 = plt.figure(2)
ax2 = fig2.add_subplot(111, projection="3d")
ax2.plot_surface(Xz, Yz, 20 * np.log10(np.abs(Hz)), cmap="viridis")
ax2.set_xlabel("Re{z}")
ax2.set_ylabel("Im{z}")
ax2.set_zlabel("20 log10 |H(z)|")

# As respostas em frequência
fig3, (ax3, ax4, ax5) = plt.subplots(3, 1, figsize=(8, 12))

# H(s) é na verdade H(jw) aqui
s_w = 1j * np.linspace(-slim, slim, 100)
Hs_w = np.divide(np.polyval(Bs, s_w), np.polyval(As, s_w))
ax3.plot(np.imag(s_w), 20 * np.log10(np.abs(Hs_w)))
ax3.set_xlabel("ω (rad/s)")
ax3.set_ylabel("20 log10 |H(jω)|")

# encontrar o mapeamento de s para Z sobre o eixo imaginário de Z
z_w = 1j * np.linspace(-np.pi, np.pi, 100)
exec(z_to_s_mapping)
Hz_new_w = np.divide(np.polyval(Bs, s), np.polyval(As, s))
ax4.plot(np.imag(z_w), 20 * np.log10(np.abs(Hz_new_w)))
ax4.set_xlabel("Im{z}")
ax4.set_ylabel("20 log10 |H(Im{z})|")

# encontrar o mapeamento de s para Z sobre o círculo unitário
z_W = np.exp(1j * np.linspace(-np.pi, np.pi, 100))
exec(z_to_s_mapping)
Hz_W = np.divide(np.polyval(Bs, s), np.polyval(As, s))
ax5.plot(np.angle(z_W), 20 * np.log10(np.abs(Hz_W)))
ax5.set_xlabel("Ω (rad)")
ax5.set_ylabel("20 log10 |H(e^{jΩ})|")

plt.tight_layout()
plt.show()
