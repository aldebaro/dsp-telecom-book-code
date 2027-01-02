import numpy as np
from scipy import signal


def calculateQfactors(p):
    """Calcular e exibir os fatores Q para polos complexos do semiplano superior."""
    p_pos = p[np.imag(p) > 0]
    q_vals = np.abs(p_pos) / (2 * (-np.real(p_pos)))
    order = np.argsort(q_vals)
    for pole, Q in zip(p_pos[order], q_vals[order]):
        print(f"Poles={np.real(pole):.4f} +/- j{np.imag(pole):.4f} => Q={Q:.5g}")


def ak_showQfactors():
    N = 6  # ordem do filtro
    Wc = 100  # frequência de corte

    print("- Butterworth filter:")
    _, p, _ = signal.butter(N, Wc, analog=True, output="zpk")
    calculateQfactors(p)

    print("- Chebyshev 1 filter:")
    Rp = 1  # ondulação (ripple) máxima na banda passante (dB)
    _, p, _ = signal.cheby1(N, Rp, Wc, analog=True, output="zpk")
    calculateQfactors(p)

    print("- Elliptic filter:")
    Rs = 30  # atenuação mínima na banda de rejeição (dB)
    Wp = Wc  # frequência natural elíptica igual à frequência de corte
    _, p, _ = signal.ellip(N, Rp, Rs, Wp, analog=True, output="zpk")
    calculateQfactors(p)


if __name__ == "__main__":
    ak_showQfactors()
