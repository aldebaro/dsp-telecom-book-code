from sympy import symbols, simplify, pretty

# definir s, z, frequência natural, razão de amortecimento e intervalo de amostragem
s, z, wn, zeta, Ts = symbols("s z wn zeta Ts")

# H(s)
Hs = wn**2 / (s**2 + 2 * zeta * wn * s + wn**2)

# bilinear: s <- 2/Ts*(z-1)/(z+1)
Hz = Hs.subs(s, (2 / Ts) * ((z - 1) / (z + 1)))

# simplificar a expressão
Hz = simplify(Hz)

# mostrar usando uma visualização alternativa
print(pretty(Hz))
