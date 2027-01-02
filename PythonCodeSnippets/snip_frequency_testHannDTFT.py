import numpy as np
import matplotlib.pyplot as plt
from scipy import signal


def rect_win_dtft(w, N):
    """Retorna a DTFT de uma janela retangular causal de N pontos."""
    w = np.asarray(w, dtype=float)
    s = np.sin(0.5 * w)
    D = np.empty_like(w, dtype=complex)
    idx = np.abs(s) < 1e-12  # evitar 0/0 = NaN em múltiplos inteiros de 2*pi
    D[~idx] = (np.sin(0.5 * N * w[~idx]) / s[~idx]) * np.exp(
        -1j * 0.5 * w[~idx] * (N - 1)
    )
    D[idx] = (
        N
        * (np.cos(0.5 * N * w[idx]) / np.cos(0.5 * w[idx]))
        * np.exp(-1j * 0.5 * w[idx] * (N - 1))
    )
    return D


def snip_frequency_testHannDTFT():
    N = 9  # número de amostras da janela
    w, dtft_hann = signal.freqz(
        signal.windows.hann(N, sym=True), worN=512
    )  # DTFT de referência
    dtft_hann2 = (
        0.5 * rect_win_dtft(w, N)
        - 0.25 * rect_win_dtft(w + (2.0 * np.pi / (N - 1)), N)
        - 0.25 * rect_win_dtft(w - (2.0 * np.pi / (N - 1)), N)
    )
    max_err = np.max(np.abs(dtft_hann - dtft_hann2))
    print("max(|dtftHann - dtftHann2|) =", max_err)

    plt.figure()
    plt.plot(w, np.real(dtft_hann - dtft_hann2), label="Real error")
    plt.plot(w, np.imag(dtft_hann - dtft_hann2), label="Imag error")
    plt.xlabel("Angular frequency (rad)")
    plt.ylabel("DTFT error")
    plt.legend()
    plt.show()


if __name__ == "__main__":
    snip_frequency_testHannDTFT()
