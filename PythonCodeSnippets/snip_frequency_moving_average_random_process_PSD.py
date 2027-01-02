from scipy.signal import firls

f = [0, 0.25, 0.3, 0.55, 0.6, 0.85, 0.9, 1]  # frequências
Amp = [1, 1, 0, 0, 1, 1, 0, 0]  # amplitudes
M = 11  # ordem do filtro
Bsystem = firls(M, f, Amp)  # projetar FIR com algoritmo LS
Asystem = 1  # o filtro FIR tem denominador igual a 1
h = Bsystem  # resposta ao impulso de um FIR coincide com B(z)
# ...aqui vai o código do exemplo anterior, até P=5
P = 20  # não sabemos a ordem correta de A(z). Use um valor alto
# ...o código do exemplo anterior continua a partir daqui
