import numpy as np
import matplotlib.pyplot as plt
from scipy import signal

# Especificações da banda passante dadas em tempo discreto:
Wp = np.pi * np.array([0.2, 0.4])  # Frequências da banda passante (rad)
Wr = np.pi * np.array([0.1, 0.5])  # Frequências da banda de rejeição (rad)
Apass = 3  # Atenuação máxima (ondulação) na banda passante (dB)
Astop = 30  # Atenuação mínima na banda de rejeição (dB)

# Escolhe uma frequência de amostragem conveniente
Fs = 0.5  # em Hertz

# Mapeia de tempo discreto para tempo contínuo usando pré-distorção (pre-warping)
wp = 2 * Fs * np.tan(Wp / 2)  # em rad/s
wr = 2 * Fs * np.tan(Wr / 2)  # em rad/s

# Projetar filtro analógico (analog=True impõe tempo contínuo)
N, w_design = signal.cheb2ord(wp, wr, Apass, Astop, analog=True)
Bs, As = signal.cheby2(N, Astop, w_design, btype="bandpass", analog=True)
print(f"N = {N}, w_design = {w_design}")

w_s, Hs = signal.freqs(Bs, As)
plt.figure(1)
plt.subplot(2, 1, 1)
plt.loglog(w_s, np.abs(Hs))
plt.title("Analog Chebyshev Type II Bandpass Filter")
plt.ylabel("Magnitude")
plt.grid(True, which="both")
plt.subplot(2, 1, 2)
plt.semilogx(w_s, np.unwrap(np.angle(Hs)) * 180.0 / np.pi)
plt.xlabel("Frequency (rad/s)")
plt.ylabel("Phase (degrees)")
plt.grid(True, which="both")

# Converter para tempo discreto usando bilinear
Bz, Az = signal.bilinear(Bs, As, Fs)
print("Bz =", Bz)
print("Az =", Az)

w_z, Hz = signal.freqz(Bz, Az)
plt.figure(2)
plt.subplot(2, 1, 1)
plt.plot(w_z / np.pi, 20 * np.log10(np.maximum(np.abs(Hz), 1e-12)))
plt.title("Digital Bandpass Filter via Bilinear Transform")
plt.ylabel("Magnitude (dB)")
plt.grid(True)
plt.subplot(2, 1, 2)
plt.plot(w_z / np.pi, np.unwrap(np.angle(Hz)) * 180.0 / np.pi)
plt.xlabel("Normalized Frequency (x pi rad/sample)")
plt.ylabel("Phase (degrees)")
plt.grid(True)

# Verifica alguns resultados:
s = 1j * wp
Hs_at_wp = 20 * np.log10(np.abs(np.polyval(Bs, s) / np.polyval(As, s)))
z = np.exp(1j * Wp)
H_at_Wp = 20 * np.log10(np.abs(np.polyval(Bz, z) / np.polyval(Az, z)))
z = np.exp(1j * Wr)
H_at_Wr = 20 * np.log10(np.abs(np.polyval(Bz, z) / np.polyval(Az, z)))

print("Hs_at_wp (dB) =", Hs_at_wp)
print("H_at_Wp (dB) =", H_at_Wp)
print("H_at_Wr (dB) =", H_at_Wr)
plt.show()
