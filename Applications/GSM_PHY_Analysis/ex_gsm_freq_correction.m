const=[1 1j -1 -1j]*exp(1j*pi/2); %Constelação QPSK
wc=2*pi/3; %frequência da portadora
N=40; %número de símbolos
n=0:N-1; %índice de tempo discreto
%escolhendo símbolos no sentido anti-horário para gerar FB
s=const( rem(n,4) + 1 );
txcarrier=exp(-1j*wc*n); %portadora no transmissor
x=s.*txcarrier; %sinal modulado, sobreamostragem = 1
%simular uma demodulação com erro de frequência
dw = 0.1 %erro (desvio de frequência) em rad
rxcarrier=exp(1j*(wc+dw)*n); %portadora no receptor
sq=x.*rxcarrier; %sinal demodulado
%truque para encontrar as diferenças de ângulo entre amostras:
angleDiff=angle(sq(1:N-1).*conj(sq(2:N)));
%estimar desvio de frequência:
dw_estimated = -pi/2 - mean(angleDiff) %em rad
%compensar deslocamento de freq.:
sq_corrected=sq .* exp(-1j*dw_estimated*n); 
