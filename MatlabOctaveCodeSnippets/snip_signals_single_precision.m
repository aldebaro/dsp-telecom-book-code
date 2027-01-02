N=2^20; %Comprimento da FFT (pode-se tentar valores diferentes)
xs=single(randn(1,N)); %gerar sinal aleatório usando precisão simples
xd=randn(1,N); %gerar sinal aleatório usando precisão dupla
tic %inicia o contador de tempo
Xs=fft(xs); %calcular a FFT com precisão simples
disp('Single precision: '), toc %para o contador de tempo
tic %inicia o contador de tempo
Xd=fft(xd); %calcular a FFT com precisão dupla
disp('Double precision: '), toc %para o contador de tempo
