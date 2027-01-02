import numpy as np

x = np.array([2, 2])# Definir um vetor x

y = np.array([5, 1])# Definir um vetor y

magx = np.sqrt(np.sum(x * x))  # Magnitude de x
magy = np.sqrt(np.sum(y * y))  # Magnitude de y
innerprod = sum(x * y)  # <x,y>=||x|| ||y|| np.cos(theta)
theta = np.arccos(innerprod / (magx * magy))  # Ângulo entre x e y
# obs: poderia usar acosd para ter o ângulo em graus
print("Angle is ", 180 * theta / np.pi, " degrees")
# Verifica se é necessário inverter a direção:
invertDirection = 1
if theta > np.pi / 2:
    invertDirection = -1


# Encontrar a projeção de x sobre y (chamada p_xy) e p_yx
mag_p_xy = magx * abs(np.cos(theta))  # Magnitude de p_xy
# Direções: obtidas como y normalizado por magy, x por magx
y_unitary = y / magy
# Normalizar y por magy para obter vetor unitário.
p_xy = mag_p_xy * y_unitary * invertDirection  # p_xy
mag_p_yx = magy * abs(np.cos(theta))
# Magnitude de p_yx
x_unitary = x / magx
# Normalizar x por magx para obter vetor unitário.
p_yx = mag_p_yx * x_unitary * invertDirection  # p_yx
# Testar a ortogonalidade dos vetores de erro:
error_xy = x - p_xy
# Sabemos que: p_xy + error_xy = x
sum(error_xy * y)  # Este produto interno deve ser zero
error_yx = y - p_yx
# Sabemos que: p_yx + error_yx = y
sum(error_yx * x)  # Este produto interno deve ser zero
