import numpy as np

tol = 1.1102e-015  # Tolerância calculada (padrão)

# A primeira base em y é [0  -0.7071  -0.7071  0], numBasis=1
k = 2
m = 1
projectionOverBasis = np.array([0, 2.0, 2.0, 0])  # 2º vetor de entrada
errorVector = 1.0e-015 * np.array([0, 0.4441, 0.4441, 0])
magErrorVector = 6.2804e-016  # NÃO adicionar o vetor de erro ao conjunto de base
# O 2º vetor já está representado, ir para a próxima iteração
k = 3
m = 1
projectionOverBasis = np.array([0, 0.5, 0.5, 0])  # 3º vetor de entrada
# errorVector abaixo é ortogonal a [0 -0.7071 -0.7071 0]
errorVector = np.array([0, 0.5, -0.5, 1])
magErrorVector = 1.2247  # Adicionar o vetor de erro normalizado ao conjunto de base
# A segunda base é [0 0.4082 -0.4082 0.8165], numBasis=2
k = 4
m = 1
projectionOverBasis = np.array([0, 1.0, 1.0, 0])  # 4º vetor de entrada
errorVector = np.array([1.0, 0.0, 0.0, 1])  # Usando a 1ª base
k = 4
m = 2
projectionOverBasis = np.array([0.0, 0.3333, -0.3333, 0.6667])
errorVector = np.array([1.0, -0.3333, 0.3333, 0.3333])  # Usando 2 vetores de base
magErrorVector = 1.1547  # Adicionar o vetor de erro normalizado ao conjunto de base
# A 3ª base é [0.8660 -0.2887 0.2887 0.2887], numBasis=3
k = 5
m = 1
projectionOverBasis = np.array([0, 2.0, 2.0, 0])  # 5º vetor de entrada
errorVector = np.array([-2.0, 0.0, 0.0, 1.0])  # Usando apenas a 1ª base
k = 5
m = 2
projectionOverBasis = np.array([0, 0.3333, -0.3333, 0.6667])
errorVector = np.array([-2.0, -0.3333, 0.3333, 0.3333])  #  Usando 2 vetores de base
k = 5
m = 3
projectionOverBasis = np.array([-1.25, 0.4167, -0.4167, -0.4167])
errorVector = np.array([-0.75, -0.75, 0.75, 0.75])  # Usando 3 vetores de base
magErrorVector = 1.5000  # Adicionar o vetor de erro normalizado ao conjunto de base
# A 4ª base é [-0.5 -0.5 0.5 0.5], numBasis=4
# Abortar porque (numBasis >= N)
