import numpy as np
import matplotlib.pyplot as plt
from scipy import signal


def ak_levinson_durbin(R, p):
    """Levinson-Durbin recursion compatible with MATLAB levinson."""
    R = np.asarray(R).ravel()
    A = np.zeros(p + 1, dtype=float)
    K = np.zeros(p, dtype=float)
    E = np.zeros(p + 1, dtype=float)
    A[0] = 1.0
    E[0] = float(np.real(R[0]))

    for i in range(1, p + 1):
        if i == 1:
            lam = -R[1] / E[0]
        else:
            lam = -(R[i] + np.dot(A[1:i], R[i - 1 : 0 : -1])) / E[i - 1]
        K[i - 1] = lam
        A_prev = A.copy()
        A[1 : i + 1] = A_prev[1 : i + 1] + lam * A_prev[i - 1 :: -1]
        E[i] = E[i - 1] * (1.0 - lam ** 2)

    return A, float(E[-1]), K


rng = np.random.default_rng(0)

# Generate H(z) - case 1 - AR model (IIR)
p1 = 0.5
p2 = 0.3 + 1j * 0.2
p3 = 0.3 - 1j * 0.2
p4 = 0.9 * np.exp(1j * 2.0)
p5 = 0.9 * np.exp(-1j * 2.0)
Asystem = np.real(np.poly([p1, p2, p3, p4, p5]))  # denominator of H(z)
Bsystem = np.array([1.0])  # numerator of all-pole H(z)
imp = np.zeros(200)
imp[0] = 1.0
h = signal.lfilter(Bsystem, Asystem, imp)  # H(z) impulse response

# Generate x[n] and y[n]
Fs = 8000.0  # sampling frequency
Py_desired = 3.0  # desired power in Watts for y[n]
S = 100000  # number of samples for y[n]
Eh = np.sum(h ** 2)  # energy of the system's impulse response
print("Eh =", Eh)
x = np.sqrt(Py_desired / Eh) * rng.standard_normal(S)  # white Gaussian noise
y = signal.lfilter(Bsystem, Asystem, x)  # generate y[n]
Px = np.mean(x ** 2)
Py = np.mean(y ** 2)
print("Px =", Px, "Py =", Py)

# LPC analysis for estimating the PSD of y[n]
P = 5  # matched AR order
r_full = signal.correlate(y, y, mode="full") / len(y)
mid = len(y) - 1
r = r_full[mid : mid + P + 1]
A, Perror, _ = ak_levinson_durbin(r, P)

N0over2 = Perror / Fs  # bilateral PSD Sx(w)
N0 = 2.0 * N0over2  # unilateral PSD Sy(w) = N0 / |A(z)|^2
Nfft = 1024  # number of FFT points

f, Hw = signal.freqz([1.0], A, worN=Nfft, fs=Fs)
Sy = N0 * (np.abs(Hw) ** 2)  # unilateral PSD estimated via AR modeling

f2, Swelch = signal.welch(
    y,
    window=signal.windows.hamming(Nfft),
    nperseg=Nfft,
    fs=Fs,
    detrend=False,
    return_onesided=True,
)
f3, Hsystem = signal.freqz(Bsystem, Asystem, worN=Nfft, fs=Fs)
Sy_theoretical = (Px / (Fs / 2.0)) * (np.abs(Hsystem) ** 2)

plt.figure()
plt.plot(f2, 10.0 * np.log10(np.maximum(Swelch, 1e-300)), label="Welch")
plt.plot(f3, 10.0 * np.log10(np.maximum(Sy_theoretical, 1e-300)), label="Theoretical")
plt.plot(f, 10.0 * np.log10(np.maximum(Sy, 1e-300)), label="AR")
plt.xlabel("Frequency (Hz)")
plt.ylabel("PSD (dBW/Hz)")
plt.legend()
plt.show()
