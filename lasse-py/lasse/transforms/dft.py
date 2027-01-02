"""
Funções de DSP
"""

import numpy as np


def ak_fftmtx(N, option=1):
    """
    # function [Ah, A] = ak_fftmtx(N, option)
    #Matrizes de FFT direta Ah e inversa A com 3 opções para
    #os fatores de normalização:
    #1 (padrão) ->matrizes ortonormais
    #2->série de Fourier em tempo discreto (DT) convencional
    #3->usada no Matlab/Octave, corresponde a amostras da DTFT
    #Exemplo que dá o mesmo resultado que o Matlab/Octave:
    # Ah=ak_fftmtx(4,3); x=[1:4]'; Ah*x, fft(x)
    """
    W = np.exp(-1j * 2 * np.pi / N)  # fator de rotação (twiddle factor) W_N
    Ah = np.zeros((N, N), dtype=np.complex128)  # pré-aloca espaço em memória
    for n in range(N):  # criar a matriz com os fatores de giro (twiddle factors)
        for k in range(N):
            Ah[k, n] = W ** (n * k)
    A = None
    # escolha entre três normalizações diferentes
    if option == 1:  # ortonormal (também chamada de unitária)
        Ah = Ah / np.sqrt(N)
        A = np.conj(Ah)
    elif option == 2:  # ler X(k) em Volts caso x(n) esteja em Volts
        A = np.conj(Ah)
        Ah = Ah / N
    elif option == 3:  # como no Matlab/Octave: Ah = Ah
        A = np.conj(Ah) / N
    else:
        raise Exception("Invalid option value: " + str(option))
    return Ah, A


def test_ak_fftmtx():
    Ah, A = ak_fftmtx(3, 1)
    print("Ah = ", Ah)
    print("A = ", A)
    identity_matrix = np.matmul(Ah, A)
    print("Should be close to an identity matrix=", identity_matrix)


if __name__ == "__main__":
    test_ak_fftmtx()
