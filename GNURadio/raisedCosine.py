import numpy
from gnuradio import gr
sps=3 #amostras por símbolo (ou fator de sobreamostragem)
DCgain=20.0 #ganho em DC no domínio da frequência
Rsym=500.0 #taxa de símbolos (bauds)
Fs=Rsym*sps #frequência de amostragem (Hz)
rolloff=0.35 #fator de rolloff (denotado como "alpha")
ntaps=13 #número de taps do filtro (deve ser um número ímpar)
rrcFilter=gr.firdes.root_raised_cosine(DCgain,Fs,Rsym,rolloff,ntaps)
numpy.savetxt('RRCfilter.txt',rrcFilter) #salvar como arquivo ASCII
