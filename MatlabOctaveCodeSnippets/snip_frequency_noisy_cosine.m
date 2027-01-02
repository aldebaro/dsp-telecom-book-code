N=1024; A=4; %número de amostras e amplitude do cosseno de A Volts
Fs=8000; Ts=1/Fs; %frequência de amostragem (Hz) e período (s)
f0=915; %frequência do cosseno em Hz
noisePower=16; %potência do ruído em Watts
noise=sqrt(noisePower)*randn(1,N);
t=0:Ts:(N-1)*Ts; %N instantes de tempo separados por Ts
x=A*cos(2*pi*f0*t) + noise;%gerar cosseno com AWGN
[P,f]=periodogram(x,[],N,Fs); %periodograma (usando a janela padrão)
plot(f,10*log10(P)); %plotar em escala dB