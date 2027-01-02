N=1024; A=10; x=A*cos(2*pi/64*(0:N-1));%gerar cosseno
Fs=8000; %frequência de amostragem em Hz
rectWindow=rectwin(N); %janela retangular
rectWindow=rectWindow(:); x=x(:); %garantir que ambos sejam vetores coluna
[P,f]=periodogram(x,rectWindow,N,Fs); %periodograma 
df = Fs/N; %Largura do bin da FFT a ser usada no cálculo de potência
Power=sum(P)*df %calcular a potência média
plot(f/1000,10*log10(P)); grid, %converter para dBW/Hz
