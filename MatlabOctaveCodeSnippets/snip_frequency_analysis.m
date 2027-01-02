N=256; n=0:N-1; %N é o número de amostras disponíveis e o comprimento da FFT
x2=100*cos((2*pi*37.5/N)*n+pi/4) + cos((2*pi*32/N)*n+pi/3); %cossenos
dw=(2*pi)/N; %Espaçamento da DFT em radianos
w=-pi:dw:pi-dw; %abscissa para gráficos compatível com fftshift
x=x2.*hamming(N)'; %realiza o janelamento
factor=max(abs(fft(x))); %normalização para ter o mais forte em 0 dB
plot(w,fftshift(20*log10(abs(fft(x)/factor))));

