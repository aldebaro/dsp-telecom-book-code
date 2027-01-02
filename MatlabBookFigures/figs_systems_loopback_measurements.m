close all

nstart=12650;%escolhido após dar zoom no sinal em impulseResponses.wav
nend=22050;%este foi o segmento escolhido. Ajuste-os para os seus dados!
if 1 %se você tiver impulseResponses.wav disponível
    [h,Fs]=readwav('..\Applications\LoopbackMeasurements\impulseResponses.wav');
    h=double(h(nstart:nend)); %segmentar e converter h para double
else %use sinal com poucas amostras extraído de impulseResponses.wav
    duration = floor(nend-nstart+1); %mesma duração que h acima
    h =[-1051, 4155, -32678, -11250, 5536, -4756, 2941, -3162];
    h = [h zeros(1,duration-length(h))]; %preenche com zeros
    h = h + 10*randn(1,length(h)); %adicionar algum ruído
    Fs=44100; %frequência de amostragem escolhida
end
N=1024; %número de pontos da FFT
M=floor(length(h)/N); %número de segmentos de N amostras cada
h=h(1:N*M); h=h(:); %garantir que h seja um vetor coluna com N*M amostras
xsegments=reshape(h,N,M); %segmentar h em M blocos
X=abs(fft(xsegments)); %obter a magnitude para cada segmento
X=mean(transpose(X)); %transpor: a média precisa ser sobre as FFTs
f=Fs/N*(0:N/2)/1000; %criar abscissa em kHz. Fs/N é a largura do bin
handler=plot(f,20*log10(X(1:N/2+1))),xlabel('f (kHz)'),ylabel('|H(f)| (dBW)')
makedatatip(handler,[20, 445])
grid, axis tight
writeEPS('loopbackFreqResponse','font12Only')

clf
clear all
[h,Fs]=readwav('..\Applications\LoopbackMeasurements\impulseResponses.wav');
nstart=11026; %quando o segundo \delta[n] ocorre em impulses.wav
nend=22050; %o segmento termina antes do terceiro \delta[n] em impulses.wav
h=double(h(nstart:nend)); %segmentar e converter h para double
N=length(h)-1; %é conveniente tornar N um número par para usar N/2
H=fft(h,N); %calcular a FFT
p = unwrap(angle(H(1:N/2+1))); %desenrolar a fase (unwrap) para frequências positivas.
f=Fs/N*(0:N/2)/1000; %criar abscissa em kHz. Fs/N é a largura do bin
handler=plot(f,p); xlabel('f (kHz)'),ylabel('\angle{H(f)} (rad)')
k1=1500; k2=4000; makedatatip(handler,[k1,k2]); %escolha quaisquer 2 pontos
%Calcular a derivada como a inclinação. Converter de kHz para rad/s primeiro:
groupDelayInSeconds = -atan2(p(k2)-p(k1),2*pi*1000*(f(k2)-f(k1)))
grid, axis tight
writeEPS('loopbackFreqResponsePhase')

clf
%[x,Fs,b]=readwav('..\..\Applications\LoopbackMeasurements\filteredNoise.wav','native');
[x,Fs,b]=readwav('..\Applications\LoopbackMeasurements\filteredNoise.wav');
N=1024; %número de pontos da FFT
M=floor(length(x)/N); %número de segmentos de N amostras cada
x=x(1:N*M); x=x(:); %garantir que x seja um vetor coluna com N*M amostras
xsegments=reshape(x,N,M); %segmentar x em M blocos
X=abs(fft(xsegments)); %obter a magnitude para cada segmento
X=mean(transpose(X)); %transpor: a média precisa ser sobre as FFTs
f=Fs/N*(0:N/2)/1000; %criar abscissa em kHz. Fs/N é a largura do bin
handler=plot(f,20*log10(X(1:N/2+1))),xlabel('f (kHz)'),ylabel('|H(f)| (dBW)')
makedatatip(handler,[20, 445])
grid, axis tight
writeEPS('loopbackFreqResponseViaNoise','font12Only')
