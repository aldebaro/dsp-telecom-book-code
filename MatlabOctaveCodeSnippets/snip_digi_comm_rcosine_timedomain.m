L=3; %fator de sobreamostragem (amostras por símbolo)
r=0.5; %fator de roll-off
Dsym=2; %atraso de grupo considerando o número de símbolos de entrada em Rsym
p=ak_rcosine(1,L,'fir/normal',r,Dsym); %FIR normal (não raiz quadrada)
ak_plotNyquistPulse(p,L) %plotar réplicas do espectro no domínio da frequência
Ds=(length(p)-1)/2;%atraso de grupo considerando amostras de saída em Fs

