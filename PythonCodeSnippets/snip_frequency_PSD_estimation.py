import numpy as np
import matplotlib.pyplot as plt
from scipy import signal


def ak_levinson_durbin(R, p):
    """Recursão de Levinson-Durbin compatível com levinson do MATLAB."""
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

# Gerar H(z) - caso 1 - modelo AR (IIR)
p1 = 0.5
p2 = 0.3 + 1j * 0.2
p3 = 0.3 - 1j * 0.2
p4 = 0.9 * np.exp(1j * 2.0)
p5 = 0.9 * np.exp(-1j * 2.0)
Asystem = np.real(np.poly([p1, p2, p3, p4, p5]))  # denominador de H(z)
Bsystem = np.array([1.0])  # numerador de H(z) apenas de polos
imp = np.zeros(200)
imp[0] = 1.0
h = signal.lfilter(Bsystem, Asystem, imp)  # Resposta ao impulso de H(z)

# Gerar x[n] e y[n]
Fs = 8000.0  # frequência de amostragem
Py_desired = 3.0  # potência desejada em Watts para y[n]
S = 100000  # número de amostras para y[n]
Eh = np.sum(h ** 2)  # energia da resposta ao impulso do sistema
print("Eh =", Eh)
x = np.sqrt(Py_desired / Eh) * rng.standard_normal(S)  # ruído gaussiano branco
y = signal.lfilter(Bsystem, Asystem, x)  # gerar y[n]
Px = np.mean(x ** 2)
Py = np.mean(y ** 2)
print("Px =", Px, "Py =", Py)

# Análise LPC para estimar a PSD de y[n]
P = 5  # ordem AR casada
r_full = signal.correlate(y, y, mode="full") / len(y)
mid = len(y) - 1
r = r_full[mid : mid + P + 1]
A, Perror, _ = ak_levinson_durbin(r, P)

N0over2 = Perror / Fs  # PSD bilateral Sx(w)
N0 = 2.0 * N0over2  # PSD unilateral Sy(w) = N0 / |A(z)|^2
Nfft = 1024  # número de pontos da FFT

f, Hw = signal.freqz([1.0], A, worN=Nfft, fs=Fs)
Sy = N0 * (np.abs(Hw) ** 2)  # PSD unilateral estimada via modelagem AR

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
