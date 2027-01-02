import warnings
import numpy as np


def ak_spectralDistortion(x, y, Nfft=None, thresholdIndB=60.0):
    """Retorna a distorção espectral (SD) em dB entre os sinais x e y.

    Os sinais x e y podem ser reais ou complexos. Se Nfft for None, o
    maior comprimento entre x e y é usado. thresholdIndB define um piso
    abaixo do valor de pico do espectro logarítmico para evitar problemas com log(0) (padrão 60 dB).
    """
    x = np.asarray(x).ravel()
    y = np.asarray(y).ravel()
    x = x.astype(np.complex128 if np.iscomplexobj(x) else np.float64)
    y = y.astype(np.complex128 if np.iscomplexobj(y) else np.float64)

    if Nfft is None:
        Nfft = max(len(x), len(y))
    Nfft = int(Nfft)

    if len(x) == 0 and len(y) == 0:
        warnings.warn("SD=0. Both signals are empty. Returning.", stacklevel=2)
        return 0.0
    if Nfft <= 0:
        raise ValueError("Nfft must be a positive integer.")

    powerX = float(np.mean(np.abs(x) ** 2)) if len(x) > 0 else 0.0
    powerY = float(np.mean(np.abs(y) ** 2)) if len(y) > 0 else 0.0

    if powerX == 0.0 and powerY == 0.0:
        warnings.warn("SD=0. Both signals have zero energy. Returning.", stacklevel=2)
        return 0.0
    if powerX == 0.0:
        warnings.warn("Signal x (first argument) has zero energy.", stacklevel=2)
    if powerY == 0.0:
        warnings.warn("Signal y (second argument) has zero energy.", stacklevel=2)
    if len(x) > Nfft:
        warnings.warn("Length of first signal is larger than Nfft.", stacklevel=2)
    if len(y) > Nfft:
        warnings.warn("Length of second signal is larger than Nfft.", stacklevel=2)

    X = np.abs(np.fft.fft(x, n=Nfft))
    Y = np.abs(np.fft.fft(y, n=Nfft))
    with np.errstate(divide="ignore"):
        logX = 20.0 * np.log10(X)
        logY = 20.0 * np.log10(Y)

    maximumValue = max(float(np.max(logX)), float(np.max(logY)))
    if not np.isfinite(maximumValue):
        return 0.0
    minimumValue = maximumValue - float(thresholdIndB)
    logX = np.maximum(logX, minimumValue)
    logY = np.maximum(logY, minimumValue)
    distortion = float(np.sqrt(np.mean((logX - logY) ** 2)))
    return distortion


if __name__ == "__main__":
    x1 = np.array([1.0, 2.0, 3.0, 4.0])
    y1 = np.array([1.0, 2.0, 3.0, 4.0])
    sd_same = ak_spectralDistortion(x1, y1)
    assert np.isclose(sd_same, 0.0, atol=1e-12)

    y2 = np.array([2.0, 4.0, 6.0, 8.0])
    sd_2x = ak_spectralDistortion(x1, y2)
    assert np.isclose(sd_2x, 20.0 * np.log10(2.0), atol=1e-12)

    y3 = np.array([1.0, 0.0, 3.0, 0.0])
    sd_diff = ak_spectralDistortion(x1, y3, Nfft=16, thresholdIndB=60.0)
    assert np.isfinite(sd_diff) and sd_diff > 0.0

    with warnings.catch_warnings():
        warnings.simplefilter("ignore")
        sd_zeros = ak_spectralDistortion(np.zeros(3), np.zeros(3))
        sd_xzero = ak_spectralDistortion(np.zeros(3), np.array([1.0, 2.0, 3.0]), Nfft=8)
        sd_trunc = ak_spectralDistortion([0.0, 0.0, 1.0], [0.0, 0.0, 1.0], Nfft=2)
    assert sd_zeros == 0.0
    assert np.isfinite(sd_xzero) and sd_xzero > 0.0
    assert sd_trunc == 0.0

    print(f"sd_same  = {sd_same:.15f} dB")
    print(f"sd_2x    = {sd_2x:.15f} dB")
    print(f"sd_diff  = {sd_diff:.15f} dB")
    print(f"sd_zeros = {sd_zeros:.15f} dB")
    print(f"sd_xzero = {sd_xzero:.15f} dB")
    print(f"sd_trunc = {sd_trunc:.15f} dB")
