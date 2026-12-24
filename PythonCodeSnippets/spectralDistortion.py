from pathlib import Path
import warnings
import numpy as np
import matplotlib.pyplot as plt
from scipy.signal import freqz
from scipy.signal.windows import hamming


def _resolve_speech_file(filename):
    """Resolve data file relative to repo root with CWD fallbacks."""
    repo_root = Path(__file__).resolve().parent.parent
    candidates = [
        repo_root / "Applications" / "SpeechAnalysis" / filename,
        Path("Applications") / "SpeechAnalysis" / filename,
        Path(filename),
    ]
    for path in candidates:
        if path.is_file():
            return path
    raise FileNotFoundError(f"Could not find speech data file: {filename}")


def ak_spectralDistortion(x, y, Nfft=None, thresholdIndB=60.0):
    """Return the spectral distortion (SD) in dB between signals x and y."""
    x = np.asarray(x).ravel()
    y = np.asarray(y).ravel()
    x = x.astype(np.complex128 if np.iscomplexobj(x) else np.float64)
    y = y.astype(np.complex128 if np.iscomplexobj(y) else np.float64)

    if Nfft is None:
        Nfft = max(len(x), len(y))
    Nfft = int(Nfft)

    powerX = float(np.mean(np.abs(x) ** 2)) if len(x) > 0 else 0.0
    powerY = float(np.mean(np.abs(y) ** 2)) if len(y) > 0 else 0.0
    if powerX == 0.0 and powerY == 0.0:
        warnings.warn("SD=0. Both signals have zero energy. Returning.", stacklevel=2)
        return 0.0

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
    return float(np.sqrt(np.mean((logX - logY) ** 2)))


def _aryule(x, order):
    """Estimate AR parameters (A, Pe) using biased autocorrelation and Levinson-Durbin."""
    x = np.asarray(x).ravel()
    n = len(x)
    dtype = np.complex128 if np.iscomplexobj(x) else np.float64
    x = x.astype(dtype)

    R = np.zeros(order + 1, dtype=dtype)
    for k in range(order + 1):
        R[k] = np.dot(x[k:], np.conj(x[: n - k])) / n

    A = np.zeros(order + 1, dtype=dtype)
    A[0] = 1.0
    E = float(np.real(R[0]))
    for i in range(1, order + 1):
        if i == 1:
            lam = -R[1] / E
        else:
            lam = -(R[i] + np.dot(A[1:i], R[i - 1 : 0 : -1])) / E
        A_prev = A.copy()
        A[1 : i + 1] = A_prev[1 : i + 1] + lam * np.conj(A_prev[i - 1 :: -1])
        E = E * (1.0 - float(np.abs(lam) ** 2))
    return A, E


def ak_ARSpectralDistortion(
    x,
    y,
    lpcOrder=10,
    Nfft=None,
    thresholdIndB=60.0,
    takeErrorPowerInAccount=0,
):
    """Return the autoregressive (AR) spectral distortion in dB."""
    x = np.asarray(x).ravel()
    y = np.asarray(y).ravel()
    x = x.astype(np.complex128 if np.iscomplexobj(x) else np.float64)
    y = y.astype(np.complex128 if np.iscomplexobj(y) else np.float64)

    if Nfft is None:
        Nfft = max(len(x), len(y))
    Nfft = int(Nfft)

    powerX = float(np.mean(np.abs(x) ** 2)) if len(x) > 0 else 0.0
    powerY = float(np.mean(np.abs(y) ** 2)) if len(y) > 0 else 0.0
    if powerX == 0.0 and powerY == 0.0:
        warnings.warn("SD=0. Both signals have zero energy. Returning.", stacklevel=2)
        return 0.0

    if powerX != 0.0:
        xw = x * hamming(len(x), sym=True)
        Ax, Pex = _aryule(xw, lpcOrder)
        _, Hx = freqz(1.0, Ax, worN=Nfft, whole=True)
        Px_spec = Pex * (np.abs(Hx) ** 2) if takeErrorPowerInAccount == 1 else (np.abs(Hx) ** 2)
        with np.errstate(divide="ignore"):
            logX = 10.0 * np.log10(Px_spec)
    else:
        logX = np.full(Nfft, -np.inf, dtype=np.float64)

    if powerY != 0.0:
        yw = y * hamming(len(y), sym=True)
        Ay, Pey = _aryule(yw, lpcOrder)
        _, Hy = freqz(1.0, Ay, worN=Nfft, whole=True)
        Py_spec = Pey * (np.abs(Hy) ** 2) if takeErrorPowerInAccount == 1 else (np.abs(Hy) ** 2)
        with np.errstate(divide="ignore"):
            logY = 10.0 * np.log10(Py_spec)
    else:
        logY = np.full(Nfft, -np.inf, dtype=np.float64)

    maximumValue = max(float(np.max(logX)), float(np.max(logY)))
    if not np.isfinite(maximumValue):
        return 0.0
    minimumValue = maximumValue - float(thresholdIndB)
    logX = np.maximum(logX, minimumValue)
    logY = np.maximum(logY, minimumValue)
    return float(np.sqrt(np.mean((logX - logY) ** 2)))


def endpointsDetector(x, L, S, silenceThresholddB):
    """Return boolean mask (length M) marking non-silence frames."""
    x = np.asarray(x, dtype=np.float64).ravel()
    M = int(np.ceil((len(x) - L) / S))
    power = np.zeros(M, dtype=np.float64)
    for i in range(M):
        firstSample = i * S
        lastSample = firstSample + L
        xf = x[firstSample:lastSample]
        power[i] = np.mean(xf ** 2)
    with np.errstate(divide="ignore"):
        powerdB = 10.0 * np.log10(power)
    maxPower = float(np.max(powerdB))
    threshold = maxPower - float(silenceThresholddB)
    return powerdB > threshold


def main():
    target_path = _resolve_speech_file("speech_ara11_eight_target.raw")
    synthetic_path = _resolve_speech_file("speech_ara11_eight_synthetic.raw")

    target = np.fromfile(target_path, dtype="<i2").astype(np.float64)
    synthetic = np.fromfile(synthetic_path, dtype="<i2").astype(np.float64)

    Nfft = 2048  # number of FFT points (must be the same for both SD)
    L = 200  # window length, i.e., number of samples per window (frame)
    S = 71  # window shift (in samples)
    M = int(np.ceil((len(target) - L) / S))  # number of frames discarding last one
    sd_all = np.full(M, np.nan, dtype=np.float64)
    sdAR_all = np.full(M, np.nan, dtype=np.float64)
    sdARp_all = np.full(M, np.nan, dtype=np.float64)

    silenceThresholddB = 30.0  # obtained using plots from endpointsDetector
    isNotSilence = endpointsDetector(target, L, S, silenceThresholddB)
    print(f"Valid frames = {int(np.sum(isNotSilence))}")

    for i in range(M):  # do not use last frame, because it may use zero padding
        if not isNotSilence[i]:
            continue  # skip because this is a silence frame
        firstSample = i * S
        lastSample = firstSample + L
        x = target[firstSample:lastSample]
        y = synthetic[firstSample:lastSample]
        sd_all[i] = ak_spectralDistortion(x, y, Nfft)
        sdAR_all[i] = ak_ARSpectralDistortion(x, y, 10, Nfft)
        sdARp_all[i] = ak_ARSpectralDistortion(x, y, 10, Nfft, 60.0, 1)
        print(
            f"#{i + 1}: SD={sd_all[i]:.4f}, AR SD={sdAR_all[i]:.4f} "
            f"and AR SD (power)= {sdARp_all[i]:.4f}"
        )

    sd_valid = sd_all[isNotSilence]
    sdAR_valid = sdAR_all[isNotSilence]
    sdARp_valid = sdARp_all[isNotSilence]
    SDmean = float(np.mean(sd_valid))
    SDARmean = float(np.mean(sdAR_valid))
    SDARpmean = float(np.mean(sdARp_valid))
    print(f"Averages: SD={SDmean:.4f}, AR SD={SDARmean:.4f} and AR SD with power={SDARpmean:.4f}")

    # Transparent quantization: mean <= 1 dB, no SD>4 dB and <=2% in [2,4]
    numValid = len(sdAR_valid)
    sdLargerThan4dB = 100.0 * float(np.sum(sdAR_valid > 4.0)) / numValid
    sdBetween2And4 = 100.0 * float(np.sum((sdAR_valid >= 2.0) & (sdAR_valid <= 4.0))) / numValid
    print(f"sdLargerThan4dB = {sdLargerThan4dB:.4f}%")
    print(f"sdBetween2And4 = {sdBetween2And4:.4f}%")

    plt.figure()
    plt.plot(sd_valid, label="SD")
    plt.plot(sdAR_valid, "r", label="AR SD")
    plt.plot(sdARp_valid, "k", label="AR SD with power")
    plt.legend()
    plt.xlabel("frame number")
    plt.ylabel("dB")
    plt.tight_layout()
    plt.show()


if __name__ == "__main__":
    main()
