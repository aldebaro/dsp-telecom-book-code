import matplotlib.pyplot as plt
import numpy as np


def main():
    N = 1024
    A = 10
    n = np.arange(N)
    x = A * np.cos(2 * np.pi / 64 * n)  # Gerar cosseno
    Fs = 8000  # Frequência de amostragem
    rectWindow = np.ones(N)  # Array de uns de tamanho N
    x = x.reshape(-1, 1)
    rectWindow = rectWindow.reshape(-1, 1)  # Adicionando uma dimensão em cada elemento
    df = Fs / N  # Largura do bin da FFT
    P, w = plt.psd(
        x.flatten(), NFFT=N, Fs=Fs, window=rectWindow.flatten(), scale_by_freq=False
    )  # Periodograma
    Power = np.sum(P) * df  # Calcular novamente, para comparar com Power

    print("Power:", Power)  # Plotagem com escala linear

    plt.plot(w, P)
    plt.xlabel("f (Hz)")
    plt.ylabel("S(f)")
    plt.legend()
    plt.show()


if __name__ == "__main__":
    main()
