N=20; %Tamanho da DFT
N1=5; %núm. de amostras não nulas no pulso (aperiódico)
x=[ones(1,N1) zeros(1,N-N1)]; %sinal x[n]
N2=512; %núm. de amostras da expressão teórica da DTFT
k=0:N2-1; %índices dos componentes de freq.
wk = k*2*pi/N2; %frequências angulares
Xk_fft = fft(x); %use DFT de N pontos para amostrar a DTFT
Xk_theory=(sin(wk*N1/2)./sin(wk/2)).*exp(-j*wk*(N1-1)/2);
Xk_theory(1) = N1; %tratar 0/0 (NaN) em k=0
subplot(211); stem(2*pi*(0:N-1)/N,abs(Xk_fft));
hold on, plot(wk,abs(Xk_theory),'r');
subplot(212); stem(2*pi*(0:N-1)/N,angle(Xk_fft));
hold on, plot(wk,angle(Xk_theory),'r');

