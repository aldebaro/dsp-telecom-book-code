Fs=8000; %frequência de amostragem (Hz)
Ts=1/Fs; %intervalo de amostragem (segundos)
N=Fs * 14; %número de amostras assumindo uma duração de sinal de 14 segs
n=0:N-1; %gera a abscissa em tempo discreto
t=n*Ts; %eixo de tempo contínuo discretizado (s)
t0=t(1:N/2); %primeiro segmento de tempo
t1=t(N/2+1:end); %segundo segmento de tempo
f0=1000; %frequência do cosseno (Hz)
x0=500*cos(2*pi*f0*t0+0.3); %segmento do sinal para a primeira metade
f1=3500; %frequência do cosseno (Hz)
x1=2*cos(2*pi*f1*t1+pi); %segmento do sinal para a segunda metade
z=[x0 x1]; %concatenação de 2 cossenos
[Z,f] = ak_spectrum(z, Fs); %espectro para sinais de valores reais
subplot(211)
plot(f,10*log10((abs(Z).^2)/2) + 30); %potência senoidal média em dBm (1 Ohm)
ylabel('Power (dBm)'), axis([0, Fs/2, -20, 100])
subplot(212) 
plot(f,angle(Z));
xlabel('Frequency (Hz)'); ylabel('Phase (rad)')
