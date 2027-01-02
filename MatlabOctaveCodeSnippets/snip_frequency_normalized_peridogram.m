N=1024; A=10; x=A*cos(2*pi/64*(0:N-1));%gerar cosseno
Fs=8000; %frequência de amostragem
rectWindow=boxcar(N); %janela retangular
rectWindow=rectWindow(:); x=x(:); %garantir que ambos sejam vetores coluna
df = Fs/N; %Largura do bin da FFT
[P,w]=periodogram(x,rectWindow,N,Fs); %periodograma 
Power=sum(P)*df %calcular novamente, para comparar com Power
plot(w,P); %escala linear
xlabel('f (Hz)'), ylabel('S(f)'), %gráfico em Hz

