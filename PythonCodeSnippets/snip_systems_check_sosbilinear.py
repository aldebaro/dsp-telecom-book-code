import numpy as np
from scipy import signal as scp

wn = 2  # frequência natural em rad/s
zeta = 0.5  # fator de amortecimento
Fs = 10 * wn / (2 * np.pi)  # Fs escolhido como 10 vezes a freq. natural em Hz
Wn = wn * (1 / Fs)  # converter a freq. angular de tempo contínuo para tempo discreto
if True:
    Bz, Az = scp.bilinear(
        wn**2, [1, 2 * zeta * wn, (wn**2)], Fs
    )  # para comparar abaixo
    Bz2 = np.multiply((Wn**2), [1, 2, 1])  # expressão deste livro-texto
    Az2 = [
        4 + 4 * zeta * Wn + (Wn**2),
        2 * (Wn**2) - 8,
        4 - 4 * zeta * Wn + (Wn**2),
    ]  # do livro-texto

else:
    [Bz, Az] = scp.bilinear(
        [2 * zeta * wn, wn**2], [1, 2 * zeta * wn, wn**2], Fs
    )  # comparar
    Bz2 = [4 * zeta * Wn + Wn**2, 2 * Wn**2, Wn * (Wn - 4 * zeta)]
    # do livro-texto
    Az2 = [
        4 + 4 * zeta * Wn + Wn**2,
        2 * Wn**2 - 8,
        4 - 4 * zeta * Wn + Wn**2,
    ]  # do livro-texto

# normalizar conforme feito por bilinear
Bz2 = np.multiply(Bz2, 1 / Az2[0])
Az2 = np.multiply(Az2, 1 / Az2[0])
print("Bz:", Bz, "Bz2:", Bz2)
print("Az:", Az, "Az2:", Az2)
