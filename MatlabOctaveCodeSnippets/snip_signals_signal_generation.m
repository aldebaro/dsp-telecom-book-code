Fs=8000; %frequência de amostragem (Hz)
Ts=1/Fs; %intervalo de amostragem (segundos)
f0=400; %frequência do cosseno (Hz)
N=100; %número de amostras desejadas
n=0:N-1; %gera a abscissa em tempo discreto
t=n*Ts; %eixo de tempo contínuo discretizado (s)
x=6*cos(2*pi*f0*t); %amplitude = 6 V e frequência = f0 Hz
stem(n,x); %plota o sinal em tempo discreto

