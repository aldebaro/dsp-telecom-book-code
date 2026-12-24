import numpy as np
import matplotlib.pyplot as plt


def rect_dtft(Omega, N):
    """DTFT of an N-point causal rectangular window."""
    Omega = np.asarray(Omega, dtype=float)
    w_div_2 = Omega / 2.0
    s = np.sin(w_div_2)
    res = np.empty_like(Omega, dtype=complex)
    idx = np.abs(s) < 1e-12
    res[~idx] = (np.sin(N * w_div_2[~idx]) / s[~idx]) * np.exp(
        -1j * w_div_2[~idx] * (N - 1)
    )
    # Use L'Hopital rule to avoid 0/0 = NaN
    res[idx] = (
        N
        * (np.cos(N * w_div_2[idx]) / np.cos(w_div_2[idx]))
        * np.exp(-1j * w_div_2[idx] * (N - 1))
    )
    return res


def snip_frequency_fftCosineExample(N, alpha):
    """Superimpose the DTFT and FFT of a rectangularly windowed cosine."""
    A = 6.0  # cosine amplitude
    if alpha > N / 2.0:
        raise ValueError("alpha cannot be larger than N/2")

    Wc = (alpha * 2.0 * np.pi) / N  # cosine frequency in radians

    # Calculate DTFT values in a fine grid
    M = 1000
    Omega = np.linspace(-np.pi, np.pi, M)
    Omega = np.sort(np.concatenate([Omega, [-Wc, Wc, 0.0]]))
    Xw = (A / 2.0) * (rect_dtft(Omega + Wc, N) + rect_dtft(Omega - Wc, N))

    # Calculate DFT
    n = np.arange(N)
    x = A * np.cos(Wc * n)
    Xfft = np.fft.fftshift(np.fft.fft(x))
    deltaW = 2.0 * np.pi / N
    if N % 2 == 0:
        W_fft = np.arange(-N // 2, N // 2) * deltaW
    else:
        W_fft = np.arange(-(N - 1) // 2, (N + 1) // 2) * deltaW

    # Plot and calculate scalloping loss
    plt.figure()
    plt.plot(Omega, np.abs(Xw), label="DTFT")
    plt.stem(W_fft, np.abs(Xfft), linefmt="r-", markerfmt="ro", basefmt=" ", label="DFT")
    plt.xlabel(r"Angular frequency $\Omega$ (rad)")
    plt.ylabel(r"$|X_w(e^{j\Omega})|$")
    plt.legend()
    plt.grid(True)
    plt.autoscale(enable=True, axis="both", tight=True)

    max_fft = float(np.max(np.abs(Xfft)))
    scalloping_loss = A * N / 2.0 - max_fft
    print(f"N={N}, alpha={alpha}: Max(abs(FFT))={max_fft:.6g}")
    print(f"Scalloping loss in DTFT={scalloping_loss:.6g}")
    return max_fft, scalloping_loss


if __name__ == "__main__":
    snip_frequency_fftCosineExample(8, 2)
    snip_frequency_fftCosineExample(32, 8.5)
    plt.show()
