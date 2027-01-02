import numpy as np
from numpy.random import rand
import matplotlib.pyplot as plt

S = 10000 # Um número arbitrário de amostras

x = rand(S) # Criar um vetor muito, muito longo

N = 50 # Número de amostras por quadro (ou bloco)

M = np.floor(S / N).astype(int) # Número de blocos, floor pode descartar amostras do último bloco

powerPerBlock = np.zeros(M) # Pré-alocar espaço

for m in range(M):  # Seguindo a convenção do livro
    beginIndex = m * N  # Índice do início do m-ésimo bloco
   
    endIndex = beginIndex + N  # índice final do m-ésimo bloco
   
    xm = x[beginIndex:endIndex]  # As amostras do m-ésimo bloco
    powerPerBlock[m] = np.mean(abs(xm) ** 2) # Estimar a potência do bloco xm
    
plt.subplot(211)
plt.plot(x)
plt.subplot(212)
plt.plot(powerPerBlock)
plt.show()
