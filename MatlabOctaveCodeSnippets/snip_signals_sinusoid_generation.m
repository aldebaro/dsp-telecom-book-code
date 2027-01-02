Fs=8000; %frequência de amostragem (Hz)
Ts=1/Fs; %intervalo de amostragem (segundos)
N=20000; %número de amostras desejadas
f0=600; %frequência do cosseno (Hz)
%%%%Primeira alternativa para gerar um cosseno de 600 Hz
t=0:Ts:(N-1)*Ts; %eixo de tempo contínuo discretizado (s)
x1=5*cos(2*pi*f0*t); %amplitude=5 V and frequency = f0 Hz
%%%%Segunda alternativa: trabalhar diretamente em tempo discreto
w0=2*pi*f0*Ts; %w0 está em rad, converter de rad/s para rad
n=0:N-1; %eixo de tempo discreto (não usar mais Ts)
x2=5*cos(w0*n); %amplitude=5 V and frequency = w0 rad
plot(x1-x2); %plotar erro entre duas sequências alternativas
soundsc(x1,Fs) %por diversão: reproduz um deles para ouvir

