import numpy as np
from scipy.signal import butter, lfilter
from fixedpoint import FixedPoint

# Definir parâmetros
N = 100  # Número de amostras
x = 20 * np.random.randn(N)  # gerar amostras aleatórias
M = 4  # Ordem do filtro

B, A = butter(M, 0.3)  # Projetar filtro IIR

# Definir elementos FixedPoint
bi = 3  # Número de bits para a parte inteira
bf = 5  # Número de bits para a parte fracionária

# Quantizar a entrada
xf = np.array(
    [float(FixedPoint(i, signed=True, m=bi, n=bf,
                      overflow_alert="ignore")) for i in x]
)

# Quantizar o numerador e o denominador do filtro
Bf = np.array(
    [float(FixedPoint(b, signed=True, m=bi, n=bf,
                      overflow_alert="ignore")) for b in B]
)
Af = np.array(
    [float(FixedPoint(a, signed=True, m=bi, n=bf,
                      overflow_alert="ignore")) for a in A]
)

y1 = lfilter(B, A, x)  # Saída com precisão dupla ("infinita")
y2 = lfilter(Bf, Af, x)  # Quantizados: apenas coeficientes do filtro
y3 = lfilter(Bf, Af, xf)  # Quantizados: entrada e coeficientes
y4 = lfilter(B, A, xf)  # Quantizado: apenas entrada

# Quantizados: entrada, saída e coeficientes
y5 = np.array(
    [float(FixedPoint(i, signed=True, m=bi, n=bf,
                      overflow_alert="ignore")) for i in y1]
)
