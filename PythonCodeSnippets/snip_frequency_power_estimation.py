import numpy as np


def main():
    N = 1024  # número de amostras
    n = np.arange(N)  # vetor coluna
    dw = 2 * np.pi / N  # Largura do bin da FFT

    A = 10  # amplitude do cosseno
    x = A * np.cos((2 * np.pi / 64) * n)  # cosseno com período 64

    Sms = np.abs(np.fft.fft(x) / N) ** 2  # Espectro MS |DTFS{X}|^2
    S = np.abs(np.fft.fft(x)) ** 2 / N  # Periodograma (|FFT{x}|^2)/2

    # 1) Obter Sms a partir do periodograma
    Sms2 = S / N  # Exemplo de obtenção a partir do periodograma

    # 2) Alternativa para calcular a potência (potência em Watts = A^2/2)
    Power = np.sum(Sms)  # a) a partir do espectro MS
    Power2 = 1 / (2 * np.pi) * (sum(S) * dw)  # b) assumindo PSD em tempo discreto

    Fs = 1  # c) assumindo PSD em tempo contínuo (Fs é 1 Hz)
    df = Fs / N  # Neste caso c), a largura do bin é df = 1/N Hz

    Power3 = df * sum(S)  # Power = power2 = power3

    print("Compare Sms from spectrum")
    print(Sms)
    print("With obtaining from periodogram")
    print(Sms2)

    print("Power: ", Power)
    print("Power2: ", Power2)
    print("Power3: ", Power3)


if __name__ == "__main__":
    main()
