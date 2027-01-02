x = 2.3  # definindo uma entrada
output_levels = [-4, -1, 0, 3]  # Definindo os níveis de saída

# Obtendo os erros quadráticos de cada nível de saída em relação à entrada
squared_errors = []
for i in range(4):
    squared_errors.append((output_levels[i] - x) ** 2)

# Obtendo o índice do nível de saída que tem o menor erro quadrático
value_min = min(squared_errors)
index_min = min(range(len(squared_errors)), key=squared_errors.__getitem__)

# Colocar o nível de saída que tem o menor erro quadrático como o quantizado
# valor da entrada
x_quantized = output_levels[index_min]
print(x_quantized)
