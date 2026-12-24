import numpy as np
from scipy import linalg, signal


def ak_levinson_durbin(R, p):
    """Levinson-Durbin recursion compatible with MATLAB levinson."""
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
    """Reference Yule-Walker solver via SciPy Toeplitz linear systems."""
    a_coeffs = linalg.solve_toeplitz(r[:p], -r[1 : p + 1])
    A = np.concatenate(([1.0], a_coeffs))
    E = float(np.real(np.dot(A, r[: p + 1])))
    K = np.zeros(p, dtype=float)
    for m in range(1, p + 1):
        a_m = linalg.solve_toeplitz(r[:m], -r[1 : m + 1])
        K[m - 1] = a_m[-1]
    return A, E, K


if __name__ == "__main__":
    N = 1000  # Number of samples
    P = 3  # AR model order

    # Generate A(z) that leads to a stable synthesis filter 1/A(z)
    rng = np.random.default_rng(0)
    theta = 2.0 * np.pi * rng.random(P // 2)  # angles
    poles_half = 0.999 * rng.random(P // 2) * np.exp(1j * theta)  # poles
    poles = np.concatenate([poles_half, np.conj(poles_half)])  # complex conjugates
    if P % 2 == 1:  # add extra real pole if order is odd number
        poles = np.append(poles, 0.8 * (2.0 * rng.random() - 1.0))
    A_true = np.real(np.poly(poles))  # guaranteed real and stable 1/A(z)

    # Generate AR process x[n] by filtering white noise
    sigma2 = 1.0  # driving noise variance
    w = np.sqrt(sigma2) * rng.standard_normal(N)  # white Gaussian noise
    x = signal.lfilter([1.0], A_true, w)  # AR process (synthesis filter)

    # Estimate biased autocorrelation (lags 0, 1, ..., P)
    r_full = signal.correlate(x, x, mode="full") / N
    mid = N - 1
    r = r_full[mid : mid + P + 1]

    # Estimate linear filter via reference solver and custom implementation
    A1, E1, K1 = yule_walker_reference(r, P)
    A2, E2, K2 = ak_levinson_durbin(r, P)

    print("Estimation errors: ||A1 - A2|| =", np.linalg.norm(A1 - A2))
    print("||K1 - K2|| =", np.linalg.norm(K1 - K2))
    print("|E1 - E2| =", abs(E1 - E2))
    print("True and estimated A(z):")
    print("A_true =", A_true)
    print("A1     =", A1)
