import numpy as np
from scipy.signal import max_len_seq

h = np.transpose([-4+1j, -3, -2-1j])  # canal, vetor-coluna
Nh = len(h)  # comprimento da resposta ao impulso do canal
Nx = 15  # número de amostras da sequência de treinamento

# sequência de treinamento (uma sequência de comprimento máximo)
x = max_len_seq(
                4,
                taps=[3]
                )[0]*2-1

alpha = 1/np.sum(x**2)  # 1/alpha é o valor da autocorrelação R(0)
y = np.convolve(h, x)  # o sinal de entrada passa pelo canal

# Estimação de canal e sincronização
z = np.convolve(y, np.flipud(x))  # use convolução para imitar correlação, ou
# alternativamente, pode-se usar z=xcorr(y,conj(x)); e para tornar exatamente
# equivalente a extrair parte do resultado de conv: z=z(end-2*Nx-Nh+3:end);
max_output = np.max(np.abs(z))  # encontrar o pico da saída (R)
max_index = np.argmax(np.abs(z))  # encontrar o índice da saída (R)
h_est = alpha*z[max_index: max_index+Nh]  # canal estimado (pós-cursor)
MSE = np.mean(np.abs(h-h_est)**2)  # erro de estimação
NMSE = 10*np.log10(MSE/np.mean(np.abs(h)**2))  # MSE normalizado em dB

# Compara com os valores teóricos
R = np.correlate(x, x, "full")  # autocorrelação
z2 = np.convolve(R, h)  # conceitualmente, é isto que estamos fazendo para obter z
z_error = np.max(np.abs(z - z2))  # note que z é igual a z2

print(f'Original channel: {h}')
print(f'Estimated channel: {h_est}')
print(f'NMSE (dB): {NMSE} dB')
print(f'Z error: {z_error}')
