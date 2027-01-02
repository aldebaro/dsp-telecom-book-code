%% Figura do livro [sumOfCosinesPeriodogramMSS]: Periodograma e espectro MS para uma soma de senoides.
%  Ambos estão em escala dB.
clear all, close all
snip_frequency_not_bin_cent_cos
subplot(211), makedatatip(h,round([k1;k2]+1))
xlabel('Tone index k')
ylabel('Sms[k]'), %então plote em escala dB:
axis([0 N-1 -50 50]), %title('MS Spectrum')
subplot(212), makedatatip(h2,round([k1;k2]+1))
xlabel('\Omega (rad)'), ylabel('S[k]')
%title('Periodogram');
axis([0 pi -40 40])
writeEPS('sumOfCosinesPeriodogramMSS')

%% Figura do livro [cosinePeriodograms]: PSD em tempo discreto de $x[n]=10\cos((2\pi/8) n)$ em escala linear
%  estimado com periodogramas.
clear all, close all
snip_frequency_periodogram %gerar os sinais
writeEPS('cosinePeriodograms','font12Only')

clear all, close all
snip_frequency_normalized_periodogram %executar o script
%N=1024; A=10; x=A*cos(2*pi/64*(0:N-1));%generate cosine
%Fs=8000; %sampling frequency
%rectWindow=rectwin(N); %rectangular window
%df = Fs/N; %FFT bin width
%[P,f]=periodogram(x,rectWindow,N,Fs); %periodogram 
%Power=sum(P)*df %calculate again, to compare with Power
%% Figura do livro [cosinePeriodogramFs8000]: Periodograma de $x[n]=10\cos((2\pi/64) n)$ em dBW/Hz
%  estimado por periodogram.m com uma FFT de $1024$ pontos e assumindo $\fs=8$ kHz.
clf, %refazer a figura
h=plot(f/1000,10*log10(P)); grid, makedatatip(h,17) %escala linear
xlabel('Frequency (kHz)'), ylabel('S(f) (dBW/Hz)'), %gráfico em Hz
writeEPS('cosinePeriodogramFs8000','font12Only')

%% Figura do livro [twocosinesPeriodogram]: Periodograma de duas senoides centradas em bin em 250 e 500 Hz,
%  calculado via MATLAB e sua definição.
clear all, close all
snip_frequency_cosines_psd
writeEPS('twocosinesPeriodogram','font12Only')

%% Figura do livro [hamming_periodogram]: Periodogramas de duas senoides centradas em bin em 250 e 500 Hz,
%  calculado com as janelas retangular e de Hamming.
clear all, close all
N=128; n=(0:N-1)'; %número de amostras e vetor coluna
Fs=2000; %largura de banda em Hertz, equivalente à frequência de amostragem
dW=(2*pi)/N; %Largura do bin da FFT em radianos, para definir cossenos
k1=N/4; k2=N/8; W1=k1*dW; W2=k2*dW;%definir frequências em radianos
x=10*cos(W1*n) + 1*cos(W2*n); %criar soma de cossenos centrados nos bins
Sdef = (abs(fft(x)).^2)/(N*Fs); %periodograma por sua definição
Sdef = [Sdef(1); 2*Sdef(2:N/2); Sdef(N/2+1)]; %converter para unilateral
[S,w] = periodogram(x,hamming(N),N,Fs); %usando a função periodogram
Power_freq=(Fs/N)*sum(S) %estimar potência (watts) no domínio da frequência
Power_time=mean(x.^2) %estimar potência (watts) no domínio do tempo
h=plot(w,10*log10(Sdef)); hold on
h2=plot(w,10*log10(S)); %Periodograma (escala em dB)
ak_styleCurves([h h2]); grid on;
xlabel('f (Hz)'), ylabel('S(f) (dBW/Hz)')
%use w=W Fs para converter para f em Hz e mostrar datatips (f=W*Fs/(2*pi))
f1=W1*Fs/(2*pi); f2=W2*Fs/(2*pi); %frequências em Hz
datatip(h,f1,Sdef(k1)); datatip(h,f2,Sdef(k2));
df=Fs/N; %largura do bin em Hz
plot([f2 f1], [10*log10(0.5/df) 10*log10(50/df)], 'kd', 'MarkerFaceColor', 'k', 'MarkerSize', 9, 'Tag', 'AK_STYLED')
legend('Rectangular','Hamming','True values')
writeEPS('hamming_periodogram','font12Only')

%% Figura do livro [hamming_nonbincenter]: Periodogramas de duas senoides não centradas em bin em f1=507.8125
%  e f2=257.8125 Hz calculados com as janelas retangular e de Hamming.
clear all, close all
N=128; n=(0:N-1)'; %número de amostras e vetor coluna
Fs=2000; %largura de banda em Hertz, equivalente à frequência de amostragem
dW=(2*pi)/N; %Largura do bin da FFT em radianos, para definir cossenos
k1=N/4+0.5; k2=N/8+0.5; W1=k1*dW; W2=k2*dW;%definir frequências em radianos
x=10*cos(W1*n) + 1*cos(W2*n); %criar soma de cossenos centrados nos bins
Sdef = (abs(fft(x)).^2)/(N*Fs); %periodograma por sua definição
Sdef = [Sdef(1); 2*Sdef(2:N/2); Sdef(N/2+1)]; %converter para unilateral
[S,w] = periodogram(x,hamming(N),N,Fs); %usando a função periodogram
Power_freq=(Fs/N)*sum(S) %estimar potência (watts) no domínio da frequência
Power_time=mean(x.^2) %estimar potência (watts) no domínio do tempo
h=plot(w,10*log10(Sdef)); hold on
h2=plot(w,10*log10(S)); %Periodograma (escala em dB)
ak_styleCurves([h h2]); grid on;
xlabel('f (Hz)'), ylabel('S(f) (dBW/Hz)')
%use w=W Fs para converter para f em Hz e mostrar datatips (f=W*Fs/(2*pi))
%use w=W Fs para converter para f em Hz e mostrar datatips (f=W*Fs/(2*pi))
f1=W1*Fs/(2*pi); f2=W2*Fs/(2*pi); %frequências em Hz
datatip(h,f1,Sdef(floor(k1))); datatip(h,f2,Sdef(floor(k2)));
df=Fs/N; %largura do bin em Hz
plot([f2 f1], [10*log10(0.5/df) 10*log10(50/df)], 'kd', 'MarkerFaceColor', 'k', 'MarkerSize', 9, 'Tag', 'AK_STYLED')
legend('Rectangular','Hamming','True values')
writeEPS('hamming_nonbincenter','font12Only')

%% Figura do livro [cosineOnAWGN]: Periodogramas de um cosseno contaminado por AWGN a uma SNR de $-3$ dB
%  com uma FFT de $N=1024$ pontos (gráfico superior) e 16384 (inferior). Neste caso, a SNR não pode ser
%  inferido diretamente do nível de ruído.
clear all, close all
randn('state',0); % reiniciar a semente para o gerador randn
N=1024; A=4; %número de amostras e amplitude do cosseno de A Volts
Fs=8000; Ts=1/Fs; %frequência de amostragem (Hz) e período (s)
f0=915; %frequência do cosseno em Hz
noisePower=16; %potência do ruído em Watts
noise=sqrt(noisePower)*randn(1,N);
t=0:Ts:(N-1)*Ts; %N instantes de tempo separados por Ts
x=A*cos(2*pi*f0*t) + noise;%gerar cosseno com AWGN
rectWindow=rectwin(N); %janela retangular
df = Fs/N; %Largura do bin da FFT
[P,f]=periodogram(x,rectWindow,N,Fs); %periodograma 
Power=sum(P)*df %calcular novamente, para comparar com Power
subplot(211);
h=plot(f,10*log10(P)); makedatatip(h,[118; 400]) %escala linear
grid, 
axis([0 4000 -50 15])
%xlabel('f (Hz)'), 
ylabel('S(f) (dBW/Hz)'), %em Hz
title('1024-points FFT')
%% 
N=2*8192; A=4; %número de amostras e amplitude do cosseno de A Volts
Fs=8000; Ts=1/Fs; %frequência de amostragem (Hz) e período (s)
f0=915; %frequência do cosseno em Hz
noisePower=16; %potência do ruído em Watts
noise=sqrt(noisePower)*randn(1,N);
t=0:Ts:(N-1)*Ts; %N instantes de tempo separados por Ts
x=A*cos(2*pi*f0*t) + noise;%gerar cosseno com AWGN
rectWindow=rectwin(N); %janela retangular
df = Fs/N; %Largura do bin da FFT
[P,f]=periodogram(x,rectWindow,N,Fs); %periodograma 
Power=sum(P)*df %calcular novamente, para comparar com Power
subplot(212);
h=plot(f,10*log10(P)); makedatatip(h,[2*(8*118-8+2)-1;2*3200+2]) %escala linear
grid, xlabel('f (Hz)'), ylabel('S(f) (dBW/Hz)'), %em Hz
axis([0 4000 -50 15])
title('16384-points FFT')
writeEPS('cosineOnAWGN','font12Only')

%% Espectro da soma de cossenos
%% Figura do livro [simplefreqcomponents]: Magnitude do espectro em volts (parte superior) e fase em radianos
%  (inferior) do sinal composto por dois cossenos, conforme indicado na Eq. simple_signal. A magnitude
%  da componente em 3500 Hz é relativamente pequena e não aparece.
clf
Fs=8000; %frequência de amostragem (Hz)
Ts=1/Fs; %intervalo de amostragem (segundos)
N=14*Fs; %número total de amostras desejadas (correspondente a 14 s)
n=0:N-1; %gera a abscissa em tempo discreto
t=n*Ts; %eixo de tempo contínuo discretizado (s)
f0=1000; %frequência do cosseno (Hz)
x0=500*cos(2*pi*f0*t+0.3); %segmento do sinal para a primeira metade
f1=3500; %frequência do cosseno (Hz)
x1=2*cos(2*pi*f1*t+pi); %segmento do sinal para a primeira metade
x=x0+x1; %soma de 2 componentes de frequência
ak_spectrum(x, Fs);
writeEPS('simplefreqcomponents','font12Only')

%% Espectro agora usando dBm
%% Figura do livro [simplefreqcomponentsdBm]: Espectro de potência em dBm (parte superior) e fase em radianos (parte inferior)
%  do sinal composto por dois cossenos, como indicado na Eq. simple_signal.
clf
[X, f] = ak_spectrum(x, Fs);
mag = abs(X);
phase = angle(X);
subplot(211)
%plot(f, 10*log10((mag.^2)/(2*1e-3))); %RMS power in dBm (1 Ohm)
plot(f, 10*log10((mag.^2)/2) + 30); %potência senoidal média em dBm (1 Ohm)
ylabel('Power (dBm)');
subplot(212)
plot(f,phase); %plotar gráfico
ylabel('Phase (rad)');
%myaxis=axis; axis([f(1),f(end),myaxis(3), myaxis(4)])
xlabel('Frequency (Hz)');
writeEPS('simplefreqcomponentsdBm','font12Only')

%% PSD e espectrograma
%% Figura do livro [newCosinesSpectrogram]: PSD (superior) e espectrograma (inferior) do sinal composto por
%  dois cossenos, conforme indicado na Eq. simple_signal.
subplot(211), ak_psd(x, Fs, 'onesided'); %PSD para sinais de valores reais
xlabel('Frequency (Hz)'); ylabel('PSD (dBm / Hz)')
axis([0 Fs/2 -20 100])
subplot(212), ak_specgram(x, Fs), colorbar %espectrograma
writeEPS('newCosinesSpectrogram','font12Only')

%% Componentes diferentes em cada metade do sinal
%% Figura do livro [cosinesSpectrum]: Espectro de potência (dBm) e espectro de fase (rad) de um sinal formado
%  concatenando duas formas de onda cossenoides com diferentes frequências, amplitudes e fases.
clf
snip_frequency_cosine_spectogram
writeEPS('cosinesSpectrum','font12Only')

%% PSD e espectrograma
%% Figura do livro [cosinesSpectrogram]: PSD (superior) e espectrograma (inferior) de um sinal formado por
%  concatenando duas formas de onda cossenoidais com diferentes frequências, amplitudes e fases.
subplot(211), ak_psd(z, Fs, 'onesided'); %PSD para sinais de valores reais
xlabel('Frequency (Hz)'); ylabel('PSD (dBm / Hz)')
axis([0 Fs/2 -20 100])
subplot(212), ak_specgram(z, Fs), colorbar %espectrograma
writeEPS('cosinesSpectrogram','font12Only')