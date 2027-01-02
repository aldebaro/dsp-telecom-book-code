h=[1.5 -2 5 -2 1.5]; %coeficientes do FIR simétrico
N=8; %número de pontos da FFT
Fs=44100; %frequência de amostragem (Hz)
H=fft(h,N); %calcular a FFT de N pontos
f=Fs/N*(0:N/2); %criar abscissa em Hz, onde Fs/N é a largura do bin
p = unwrap(angle(H(1:N/2+1))); %calcular a fase em rad
plot(f,p), xlabel('f (Hz)'), ylabel('Phase (rad)'), pause
k1=2; k2=4; %escolha dois pontos da reta
%Calcular a derivada como a inclinação. Converter de Hz para rad/s primeiro:
groupDelay = -(p(k2)-p(k1))/(2*pi*(f(k2)-f(k1))) %em segundos
groupDelayInSamples=round(2*groupDelay*Fs)/2; %quantizar com step=0.5
grpdelay(h,1,f(1:N/2+1),Fs); %encontrar o atraso para frequências positivas

