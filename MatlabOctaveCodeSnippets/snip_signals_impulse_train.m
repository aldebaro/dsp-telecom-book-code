Fs = 44100; %frequência de amostragem
Ts = 1/Fs; %período de amostragem
Timpulses = 0.25; %intervalo entre impulsos em segundos
L=floor(Timpulses/Ts); %número de amostras entre impulsos
N = 4; %número de impulsos
impulseTrain=zeros(N*L,1); %alocar espaço com zeros
b=16; %número de bits por amostra
amplitude = 2^(b-1)-1; %amplitude do impulso, máximo inteiro com sinal
impulseTrain(1:L:end)=amplitude; %gerar impulsos
writewav(impulseTrain,Fs,'impulses.wav','16r') %salvar WAVE RIFF

