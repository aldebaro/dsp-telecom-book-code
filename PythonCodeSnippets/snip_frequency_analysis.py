import matplotlib.pyplot as plt
import numpy as np


def main():
    # N é o número de amostras disponíveis
    N = 256
    # Comprimento da FFT
    n = np.arange(N)

    # Função cosseno
    x2 = 100 * np.cos((2 * np.pi * 37.5 / N) * n + np.pi / 4) + np.cos(
        (2 * np.pi * 32 / N) * n + np.pi / 3
    )

    # Espaçamento da DFT em radianos
    dw = (2 * np.pi) / N
    # Abscissa para gráficos compatível com fftshift
    w = np.arange(-np.pi, np.pi, dw)
    # Executar janelamento
    x = x2 * np.hamming(N)
    # Normalização para ter o mais forte em 0 dB
    factor = np.max(np.abs(np.fft.fft(x)))
    # Função FFT deslocada
    fft_shift = np.fft.fftshift(20 * np.log10(np.abs(np.fft.fft(x) / factor)))

    plt.plot(w, fft_shift)
    plt.xlabel("Frequency (radians/sample)")
    plt.ylabel("Magnitude (dB)")
    plt.title("FFT of Windowed Signal")
    plt.grid(True)
    plt.show()


if __name__ == "__main__":
    main()
