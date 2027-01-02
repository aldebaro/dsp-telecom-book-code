import numpy as np
import matplotlib.pyplot as plt


def ak_spectrum(x, Fs=2.0, min_mag_threshold_dB=50.0):
    """Calcula o espectro DTFS normalizado e o eixo de frequência."""
    x = np.asarray(x)
    if x.ndim != 1 or x.size == 0:
        raise ValueError("First argument must be a non-empty 1D vector.")

    X = np.fft.fft(x)
    Nfft = X.size
    X = X / Nfft  # normalizar (estritamente, o resultado é a DTFS)
    deltaF = Fs / Nfft  # resolução em frequência em Hz
    mag = np.abs(X)
    phase = np.unwrap(np.angle(X))

    # Assume que a fase é 0 quando a magnitude é muito pequena
    db_mag = 20.0 * np.log10(np.maximum(mag, 1e-300))
    min_mag_dB = np.max(db_mag) - min_mag_threshold_dB
    phase[db_mag < min_mag_dB] = 0.0
    X = mag * np.exp(1j * phase)

    if np.isrealobj(x):
        if Nfft % 2 == 0:
            f = np.arange(Nfft // 2 + 1) * deltaF
            X = X[: Nfft // 2 + 1].copy()
            X[1:-1] = 2.0 * X[1:-1]  # dobrar os bins não-DC e não-Nyquist
        else:
            f = np.arange(-Fs / 2.0 + deltaF / 2.0, Fs / 2.0, deltaF)
    else:
        if Nfft % 2 == 0:
            f = np.arange(-Fs / 2.0, Fs / 2.0, deltaF)
        else:
            f = np.arange(-Fs / 2.0 + deltaF / 2.0, Fs / 2.0, deltaF)

    return X, f


if __name__ == "__main__":
    Fs = 8000  # frequência de amostragem (Hz)
    Ts = 1.0 / Fs  # intervalo de amostragem (segundos)
    N = Fs * 14  # número de amostras assumindo uma duração de sinal de 14 segs
    n = np.arange(N)  # abscissa de tempo discreto
    t = n * Ts  # eixo de tempo contínuo discretizado (s)
    t0 = t[: N // 2]  # primeiro segmento de tempo
    t1 = t[N // 2 :]  # segundo segmento de tempo
    f0 = 1000  # frequência do cosseno (Hz)
    x0 = 500.0 * np.cos(2.0 * np.pi * f0 * t0 + 0.3)  # primeira metade
    f1 = 3500  # frequência do cosseno (Hz)
    x1 = 2.0 * np.cos(2.0 * np.pi * f1 * t1 + np.pi)  # segunda metade
    z = np.concatenate([x0, x1])  # concatenação de 2 cossenos

    Z, f = ak_spectrum(z, Fs)  # espectro para sinais de valores reais
    power_dBm = 10.0 * np.log10(np.maximum((np.abs(Z) ** 2) / 2.0, 1e-300)) + 30.0

    plt.figure()
    plt.subplot(211)
    plt.plot(f, power_dBm)  # potência senoidal média em dBm (1 Ohm)
    plt.ylabel("Power (dBm)")
    plt.axis([0, Fs / 2.0, -20, 100])
    plt.subplot(212)
    plt.plot(f, np.angle(Z))
    plt.xlabel("Frequency (Hz)")
    plt.ylabel("Phase (rad)")
    plt.tight_layout()
    plt.show()
