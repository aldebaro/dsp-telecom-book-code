import numpy as np

a = np.float64(
    0
)  # a é definido como um float com precisão de 64 bits após o ponto decimal
for i in range(20):
    a += np.float64(0.1)  # 20 vezes 0.1 deve ser igual a 2
print(a)  # Valor final de a
print(bool(a == 2))  # verificar se a é 2 retorna False devido a erro numérico
