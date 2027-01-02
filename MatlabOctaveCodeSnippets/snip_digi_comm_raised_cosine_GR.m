p_gnuradio=load('RRCfilter.txt','-ascii'); %carregar arquivo criado pelo GR
L=3; %amostras por símbolo (ou fator de sobreamostragem)
DCgain=20.0 %ganho em DC no domínio da frequência
rolloff=0.35; %fator de rolloff (denotado como "alpha")
ntaps=13; %número de taps do filtro (deve ser um número ímpar)
gDelay=(ntaps-1)/(2*L); %atraso de grupo (assumindo FIR de fase linear)
p=ak_rcosine(1,L,'fir/sqrt',rolloff,gDelay); %projetar FIR raiz quadrada
p=DCgain*(p/sum(p)); %ganho em DC (sum(p) é o ganho DC original)
plot(p_gnuradio,'o-'), hold on, plot(p,'rx-');%comparar (devem coincidir)