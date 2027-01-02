%Script learn_conversion_discrete_continuous.m
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%Tempo discreto
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%a frequência é um ângulo theta
%para ter um sinal periódico (veja um livro-texto de DSP): theta/(2*pi) = m/N
%exemplo de sinal periódico com período N=8
m=1; N=8; theta = m*2*pi/N;
L=10*N; %comprimento do nosso exemplo: usar 10 períodos
n=0:L-1;
x=cos(theta * n);
stem(n,x); title('x[n] - Abscissa shows the sample index')
pause

%Mostrar o espectro
X=fft(x);
Xmag = abs(X);
stem(fftshift(Xmag)); title('X(e^{j \Omega}) - Abscissa shows the sample index')
pause

%Melhore o gráfico mostrando a abscissa como um ângulo aproximadamente de -pi a pi
%Para descobrir como cheguei à lógica abaixo, pense em Nfft = 4 e 3
%Para N=4, os ângulos da FFT são: 0, pi/2, pi e 3*pi/2
%Para N=3, os ângulos da FFT são: 0, 2*pi/3 e 4*pi/3
%Em geral, os ângulos da FFT são: 0, 2*pi*k/N, ..., 2*pi*(N-1)/N
%para todo N. A lógica abaixo é necessária para encontrar a frequência mais negativa
%e fazer corresponder o vetor w com o resultado da rotina fftshift
Nfft = length(X);
deltaTheta = 2*pi/Nfft;  %o círculo foi dividido em Nfft fatias
if rem(Nfft,2)==0
    %Nfft é par e as frequências negativas começam em -pi
    w = -pi:deltaTheta:pi-deltaTheta;
else
    %Nfft é ímpar e as frequências negativas começam em -pi+(deltaTheta/2)
    w = -pi+(deltaTheta/2):deltaTheta:pi-(deltaTheta/2);
end
stem(w,fftshift(Xmag)); title('X(e^{j \Omega})'); xlabel('radians')
pause

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%Tempo contínuo
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%agora a questão é criar a noção de tempo em segundos. Assumimos que o
%a frequência de amostragem é Fs e o período de amostragem é Ts=1/Fs.
Ts = 1e-3; %1 milissegundo
t = Ts * n;
stem(t,x);
pause

%a solução acima simplesmente escalonou o array n por Ts, criando o array t
%isto também é feito no domínio da frequência
%o array wc está em radianos/s enquanto o array w está em radianos
Fs = 1/ Ts;
wc = Fs * w;
stem(wc,fftshift(Xmag)); title('X(wc)'); xlabel('radians/s')
pause

%se você olhar para o gráfico acima, qual é a frequência em Hz do cosseno
%localizado em theta radianos? A resposta segue abaixo
f = wc / (2*pi);
stem(f,fftshift(Xmag));
title('X(wc) - Fs=1kHz and plot is from -500 to 500 Hz'); xlabel('Hz')
pause
%Um ângulo tetha corresponde a 2*pi assim como cada frequência fc corresponde a Fs
fc = Fs*theta/(2*pi);
disp(['Cosine frequency = ' num2str(fc)]);
%Note que Fs/fc = N (quando m=1)

%Alternativamente, em vez de escrever:
%x=cos(theta * n);
%pode-se escrever o sinal em termos da frequência fc em Hz:
x2 = cos(2*pi*fc/Fs*n);
%ou ainda, usando t explicitamente por meio de t = Ts * n e notando que Ts*Fs=1
%x3 = cos(2*pi*fc*t/(Ts*Fs));
x3 = cos(2*pi*fc*t);
%Conclusão: se quiser usar n, então fc/Fs (adimensional); se t for usado,
%então fc (em Hz)