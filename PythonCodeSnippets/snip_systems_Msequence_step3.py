import numpy as np
from scipy.linalg import convolution_matrix


def M_sequence_step_3(max_index, h, M, R, max_R):
    Rsegment = R[max_index - M, max_index + M]/max_R  # segmento de R
    X = convolution_matrix(Rsegment, len(h))  # matriz de convolução
    z3 = X*h  # o centro de convolução de z3 é igual ao centro de z
    h_hat2 = z3[M+1:2*M+1]  # igual a h_hat
    A = np.tranpose(X)*X  # note que é aproximadamente a matriz identidade

    return h_hat2, A
