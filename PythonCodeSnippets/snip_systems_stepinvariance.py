import numpy as np
import matplotlib.pyplot as plt
from scipy import signal

# # Ilustra o método de invariância ao degrau para converter um H(s) de polo único
Ts = 0.5  # taxa de amostragem
a = 10  # polo
Bs = a
As = [1, a]

# Note o atraso z^{-1} em Bz abaixo para alinhar u[n] com u(t).
# Tente usar Bz = [1 - np.exp(-a * Ts)] em vez disso.
Bz = [0, 1 - np.exp(-a * Ts)]
Az = [1, -np.exp(-a * Ts)]

t = np.arange(0, 10 + Ts, Ts)
qt = 1 - np.exp(-a * t)  # q(t) é a resposta do sistema a u(t)

un = np.ones(2 * len(t))

# Convertendo a função de transferência para
# espaço de estados para usar com dimpulse
s1 = signal.dlti(Bz, Az, dt=Ts)
t, hn = signal.dimpulse(s1, n=len(t))

hn = hn[0][:, 0]

qn = np.convolve(un, hn, mode="full")[: len(t)]
q_Error = qt - qn

print(f"mean square error (MSE) = {np.mean(q_Error**2)}")

plt.plot(t, qt)
plt.plot(t, qn, "rx")  # comparar curvas
plt.legend(["q(t)", "q[n]"])
plt.xlabel("time (s)")
plt.show()
