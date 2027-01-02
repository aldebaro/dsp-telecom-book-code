import numpy as np
from scipy import signal

# Especificações dadas em tempo contínuo:
Fp = 100.0  # Frequência da banda passante (Hz)
Fr = 150.0  # Frequência da banda de rejeição (Hz)
Apass = 4.0  # Atenuação máxima (ondulação) na banda passante (dB)
Astop = 20.0  # Atenuação mínima na banda de rejeição (dB)
Fs = 500.0  # em Hertz

# Converter para tempo discreto usando a relação fundamental w = W * Fs
Wp = 2 * np.pi * Fp / Fs  # em rad
Wr = 2 * np.pi * Fr / Fs  # em rad

# Converter para tempo contínuo usando pré-distorção (ilustrando outro Fs2)
Fs2 = 0.5
wp = 2 * Fs2 * np.tan(Wp / 2)  # em rad/s
wr = 2 * Fs2 * np.tan(Wr / 2)  # em rad/s

# Projetar filtro analógico (analog=True impõe tempo contínuo)
N, w_passband = signal.ellipord(wp, wr, Apass, Astop, analog=True)
Bs, As = signal.ellip(N, Apass, Astop, w_passband, analog=True)
print(f"Analog order N = {N}, w_passband = {w_passband}")

# Converter para tempo discreto usando bilinear
Bz, Az = signal.bilinear(Bs, As, Fs2)
print("Bz =", Bz)
print("Az =", Az)

# Verifica os valores em wp, wr, Wp e Wr:
s_wp = 1j * wp
Hs_at_wp = 20 * np.log10(np.abs(np.polyval(Bs, s_wp) / np.polyval(As, s_wp)))
s_wr = 1j * wr
Hs_at_wr = 20 * np.log10(np.abs(np.polyval(Bs, s_wr) / np.polyval(As, s_wr)))
z_Wp = np.exp(1j * Wp)
Hz_at_Wp = 20 * np.log10(np.abs(np.polyval(Bz, z_Wp) / np.polyval(Az, z_Wp)))
z_Wr = np.exp(1j * Wr)
Hz_at_Wr = 20 * np.log10(np.abs(np.polyval(Bz, z_Wr) / np.polyval(Az, z_Wr)))

print(f"Hs_at_wp = {Hs_at_wp:.4f} dB, Hs_at_wr = {Hs_at_wr:.4f} dB")
print(f"Hz_at_Wp = {Hz_at_Wp:.4f} dB, Hz_at_Wr = {Hz_at_Wr:.4f} dB")

# Projeto digital direto (ocultando a etapa bilinear):
N2, W_passband = signal.ellipord(Wp / np.pi, Wr / np.pi, Apass, Astop)
Bz2, Az2 = signal.ellip(N2, Apass, Astop, W_passband)
print(f"Direct digital N = {N2}, W_passband = {W_passband}")
print("Bz2 =", Bz2)
print("Az2 =", Az2)
