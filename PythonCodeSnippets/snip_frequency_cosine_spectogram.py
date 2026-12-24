import numpy as np
import matplotlib.pyplot as plt


def ak_spectrum(x, Fs=2.0, min_mag_threshold_dB=50.0):
    """Compute normalized DTFS spectrum and frequency axis."""
    x = np.asarray(x)
    if x.ndim != 1 or x.size == 0:
        raise ValueError("First argument must be a non-empty 1D vector.")

    X = np.fft.fft(x)
    Nfft = X.size
    X = X / Nfft  # normalize (strictly, the result is the DTFS)
    deltaF = Fs / Nfft  # frequency resolution in Hz
    mag = np.abs(X)
    phase = np.unwrap(np.angle(X))

    # Assume phase is 0 when magnitude is too small
    db_mag = 20.0 * np.log10(np.maximum(mag, 1e-300))
    min_mag_dB = np.max(db_mag) - min_mag_threshold_dB
    phase[db_mag < min_mag_dB] = 0.0
    X = mag * np.exp(1j * phase)

    if np.isrealobj(x):
        if Nfft % 2 == 0:
            f = np.arange(Nfft // 2 + 1) * deltaF
            X = X[: Nfft // 2 + 1].copy()
            X[1:-1] = 2.0 * X[1:-1]  # double non-DC, non-Nyquist bins
        else:
            f = np.arange(-Fs / 2.0 + deltaF / 2.0, Fs / 2.0, deltaF)
    else:
        if Nfft % 2 == 0:
            f = np.arange(-Fs / 2.0, Fs / 2.0, deltaF)
        else:
            f = np.arange(-Fs / 2.0 + deltaF / 2.0, Fs / 2.0, deltaF)

    return X, f


if __name__ == "__main__":
    Fs = 8000  # sampling frequency (Hz)
    Ts = 1.0 / Fs  # sampling interval (seconds)
    N = Fs * 14  # number of samples assuming a signal duration of 14 secs
    n = np.arange(N)  # discrete-time abscissa
    t = n * Ts  # discretized continuous-time axis (sec.)
    t0 = t[: N // 2]  # first time segment
    t1 = t[N // 2 :]  # second time segment
    f0 = 1000  # cosine frequency (Hz)
    x0 = 500.0 * np.cos(2.0 * np.pi * f0 * t0 + 0.3)  # first half
    f1 = 3500  # cosine frequency (Hz)
    x1 = 2.0 * np.cos(2.0 * np.pi * f1 * t1 + np.pi)  # second half
    z = np.concatenate([x0, x1])  # concatenation of 2 cosines

    Z, f = ak_spectrum(z, Fs)  # spectrum for real-valued signals
    power_dBm = 10.0 * np.log10(np.maximum((np.abs(Z) ** 2) / 2.0, 1e-300)) + 30.0

    plt.figure()
    plt.subplot(211)
    plt.plot(f, power_dBm)  # average sinusoidal power in dBm (1 Ohm)
    plt.ylabel("Power (dBm)")
    plt.axis([0, Fs / 2.0, -20, 100])
    plt.subplot(212)
    plt.plot(f, np.angle(Z))
    plt.xlabel("Frequency (Hz)")
    plt.ylabel("Phase (rad)")
    plt.tight_layout()
    plt.show()
