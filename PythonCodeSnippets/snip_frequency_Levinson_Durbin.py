import numpy as np
from scipy import linalg, signal


def ak_levinson_durbin(R, p):
    """Recursão de Levinson-Durbin compatível com levinson do MATLAB."""
    R = np.asarray(R).ravel()
    dtype = np.result_type(R, float)
    A = np.zeros(p + 1, dtype=dtype)
    K = np.zeros(p, dtype=dtype)
    E = np.zeros(p + 1, dtype=float)

    A[0] = 1.0
    E[0] = float(np.real(R[0]))

    for i in range(1, p + 1):
        if i == 1:
            lam = -R[1] / E[0]
        else:
            lam = -(R[i] + np.dot(A[1:i], R[i - 1 : 0 : -1])) / E[i - 1]

        K[i - 1] = lam
        A_prev = A.copy()
        A[1 : i + 1] = A_prev[1 : i + 1] + lam * np.conj(A_prev[i - 1 :: -1])
        E[i] = E[i - 1] * (1.0 - np.abs(lam) ** 2)

    return A, float(E[-1]), K


def yule_walker_reference(r, p):
    """Solucionador de referência de Yule-Walker via sistemas lineares de Toeplitz do SciPy."""
    a_coeffs = linalg.solve_toeplitz(r[:p], -r[1 : p + 1])
    A = np.concatenate(([1.0], a_coeffs))
    E = float(np.real(np.dot(A, r[: p + 1])))
    K = np.zeros(p, dtype=float)
    for m in range(1, p + 1):
        a_m = linalg.solve_toeplitz(r[:m], -r[1 : m + 1])
        K[m - 1] = a_m[-1]
    return A, E, K


if __name__ == "__main__":
    N = 1000  # Número de amostras
    P = 3  # Ordem do modelo AR

    # Gerar A(z) que leva a um filtro de síntese estável 1/A(z)
    rng = np.random.default_rng(0)
    theta = 2.0 * np.pi * rng.random(P // 2)  # ângulos
    poles_half = 0.999 * rng.random(P // 2) * np.exp(1j * theta)  # polos
    poles = np.concatenate([poles_half, np.conj(poles_half)])  # conjugados complexos
    if P % 2 == 1:  # adicionar polo real extra se a ordem for um número ímpar
        poles = np.append(poles, 0.8 * (2.0 * rng.random() - 1.0))
    A_true = np.real(np.poly(poles))  # 1/A(z) garantidamente real e estável

    # Gerar processo AR x[n] filtrando ruído branco
    sigma2 = 1.0  # variância do ruído excitador
    w = np.sqrt(sigma2) * rng.standard_normal(N)  # ruído gaussiano branco
    x = signal.lfilter([1.0], A_true, w)  # Processo AR (filtro de síntese)

    # Estimar autocorrelação polarizada (defasagens (lags) 0, 1, ..., P)
    r_full = signal.correlate(x, x, mode="full") / N
    mid = N - 1
    r = r_full[mid : mid + P + 1]

    # Estimar filtro linear via solucionador de referência e implementação personalizada
    A1, E1, K1 = yule_walker_reference(r, P)
    A2, E2, K2 = ak_levinson_durbin(r, P)

    print("Estimation errors: ||A1 - A2|| =", np.linalg.norm(A1 - A2))
    print("||K1 - K2|| =", np.linalg.norm(K1 - K2))
    print("|E1 - E2| =", abs(E1 - E2))
    print("True and estimated A(z):")
    print("A_true =", A_true)
    print("A1     =", A1)
