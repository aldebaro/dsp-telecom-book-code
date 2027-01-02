# Dados os valores máximo e mínimo
X_min = -1
X_max = 3

b = 2  # Número de bits do quantizador
M = 2 ** b  # Número de níveis de saída

# Calculando o passo de quantização
delta = abs((X_max - X_min) / (M - 1))
print(delta)

# Obter os valores de saída
quantizer_levels = []
for i in range(M):
    quantizer_levels.append(X_min + i * delta)

# Verificar se 0 está presente nos valores de saída
is_zero_represented = 0 in quantizer_levels

# Se não estiver presente, force a saída a conter 0
if not is_zero_represented:

    # Obter o número de valores negativos de saída
    num_negatives = 0
    for i in quantizer_levels:
        if i < 0:
            num_negatives += 1

    # Reatribui o valor mínimo para que 0 seja representado
    X_min = -1 * num_negatives * delta
    print(X_min, num_negatives)

    # Mais uma vez, encontre os valores de saída
    new_quantizer_levels = []
    for i in range(M):
        new_quantizer_levels.append(X_min + i * delta)

    print(new_quantizer_levels)
