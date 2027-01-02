function [maxFFTValue,maxFreq]=ak_plotBilateralFFTMagnitude(x,Fs)
% function ak_plotBilateralFFTMagnitude(x,Fs)
%Plotar a magnitude da FFT do vetor x usando um espectro bilateral.
%Normalizar a FFT pelo comprimento da FFT, de modo que a saída corresponda a
%a DTFS. Fs é a frequência de amostragem, usada para plotar a abscissa.
%O valor padrão para Fs é 1 Hz. Ele retorna o valor da FFT 
%correspondente à maior magnitude e sua frequência em Hz.
if ~isvector(x) || isempty(x)
    error('First argument must be a non-empty vector, not matrix!');
end
if nargin < 2
    Fs=1; %valor padrão
end 
X=fft(x); %calcular a FFT
Nfft = length(X); %obter o comprimento da FFT
deltaF = Fs/Nfft;  %o círculo unitário foi dividido em Nfft fatias
%Para N=4, os ângulos da FFT são: 0, pi/2, pi e 3*pi/2
%Para N=3, os ângulos da FFT são: 0, 2*pi/3 e 4*pi/3
%Em geral, os ângulos da FFT são: 0, 2*pi*k/N, ..., 2*pi*(N-1)/N
if rem(Nfft,2)==0
    %Nfft é par e as frequências negativas começam em -Fs/2
    f = -Fs/2:deltaF:Fs/2-deltaF;
else
    %Nfft é ímpar: as frequências negativas começam em -Fs/2+(deltaF/2)
    f = -Fs/2+(deltaF/2):deltaF:Fs/2-(deltaF/2);
end
X=fftshift(X); %mover as frequências negativas para a parte esquerda
Xmag=20*log10(abs(X)/Nfft); %magnitude em dB
h=plot(f,Xmag); %plotar gráfico
maxIndex=find(Xmag==max(Xmag),1,'last'); %encontrar a magnitude máxima
maxFFTValue=X(maxIndex)/Nfft; %valor normalizado (DTFS) (complexo)
maxFreq=f(maxIndex); %valor de retorno, frequência em Hertz
%makedatatip(h,maxIndex) %se estiver executando no Matlab, isso cria uma data tip
myaxis=axis; axis([f(1),f(end),myaxis(3), myaxis(4)])
xlabel('frequency (Hz)'); ylabel('20 log10(abs(X)/Nfft)  (dBW)');