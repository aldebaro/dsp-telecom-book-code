import numpy as np
import matplotlib.pyplot as plt
from scipy import signal


def iirlp2bs(b, a, wo, wt):
    """Transformação passa-tudo de Constantinides de passa-baixas para rejeita-faixa digital.

    Parâmetros
    ----------
    b, a : array_like
        Coeficientes do filtro passa-baixas digital protótipo em z^{-1}.
    wo : float
        Frequência de corte normalizada do protótipo em (0, 1) (1.0 = pi rad).
    wt : array_like de comprimento 2
        Frequências de corte normalizadas desejadas para o rejeita-faixa [w1, w2] em (0, 1).
    """
    b = np.atleast_1d(np.asarray(b, dtype=float))
    a = np.atleast_1d(np.asarray(a, dtype=float))
    theta_p = np.pi * wo
    w1 = np.pi * wt[0]
    w2 = np.pi * wt[1]

    alpha = np.cos((w2 + w1) / 2.0) / np.cos((w2 - w1) / 2.0)
    k = np.tan((w2 - w1) / 2.0) * np.tan(theta_p / 2.0)

    c1 = -2.0 * alpha / (k + 1.0)
    c2 = (1.0 - k) / (k + 1.0)

    # Mapeamento passa-tudo z^{-1} -> N(z^{-1}) / D(z^{-1})
    num_ap = np.array([c2, c1, 1.0])  # c2 + c1*z^{-1} + z^{-2}
    den_ap = np.array([1.0, c1, c2])  # 1 + c1*z^{-1} + c2*z^{-2}

    max_len = max(len(b), len(a))
    b_pad = np.pad(b, (0, max_len - len(b)))
    a_pad = np.pad(a, (0, max_len - len(a)))
    order = max_len - 1

    def poly_pow(p, power):
        res = np.array([1.0])
        for _ in range(power):
            res = np.convolve(res, p)
        return res

    b_new = np.zeros(2 * order + 1, dtype=float)
    a_new = np.zeros(2 * order + 1, dtype=float)
    for m in range(order + 1):
        term = np.convolve(poly_pow(num_ap, m), poly_pow(den_ap, order - m))
        b_new += b_pad[m] * term
        a_new += a_pad[m] * term

    b_new /= a_new[0]
    a_new /= a_new[0]
    return b_new, a_new


Wc = 0.5  # frequência de corte (normalizada) do filtro protótipo
Wstop = [0.5, 0.8]  # frequências de corte da banda de rejeição
N = 3  # ordem do filtro protótipo

B, A = signal.butter(N, Wc)  # Protótipo Butterworth
Bnew, Anew = iirlp2bs(B, A, Wc, Wstop)  # Butterworth rejeita-faixa

B2, A2 = signal.ellip(N, 3, 30, Wc)  # Protótipo elíptico
Bnew2, Anew2 = iirlp2bs(B2, A2, Wc, Wstop)  # Elíptico rejeita-faixa

print("Butterworth BS Bnew =", Bnew)
print("Butterworth BS Anew =", Anew)
print("Elliptic BS Bnew2 =", Bnew2)
print("Elliptic BS Anew2 =", Anew2)

w, H1 = signal.freqz(Bnew, Anew, worN=1024)
_, H2 = signal.freqz(Bnew2, Anew2, worN=1024)

plt.figure()
plt.plot(w / np.pi, 20 * np.log10(np.maximum(np.abs(H2), 1e-12)), label="Elliptic BS")
plt.plot(w / np.pi, 20 * np.log10(np.maximum(np.abs(H1), 1e-12)), label="Butterworth BS")
plt.xlabel("Normalized Frequency (x pi rad/sample)")
plt.ylabel("Magnitude (dB)")
plt.title("LP to BS Frequency Transformation")
plt.ylim([-80, 5])
plt.grid(True)
plt.legend()
plt.show()
