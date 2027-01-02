import numpy as np
from scipy.io import wavfile

# ler o arquivo wav
with open('myvoice.wav', 'rb') as fp:
    x = np.fromfile(fp, dtype=np.int16)

fp.close() # fechar o arquivo
x = x[39:]  # remover o cabeçalho

# ler o arquivo wav novamente para comparação
Fs, x2 = wavfile.read('myvoice.wav')
x2 = x2.astype(float)  # converter inteiro para double para facilitar a manipulação

# verificar se são idênticos
print(np.max(np.abs(x - x2)))  # o resultado é 0, indicando que são idênticos