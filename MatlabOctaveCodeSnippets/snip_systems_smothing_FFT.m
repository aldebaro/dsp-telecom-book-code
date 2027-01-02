nstart=12650;%escolhido após dar zoom no sinal em impulseResponses.wav
nend=22050;%este foi o segmento escolhido. Ajuste-os para os seus dados!
if 1 %se você tiver impulseResponses.wav disponível
    [h,Fs,b]=readwav('impulseResponses.wav');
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
plot(f,20*log10(X(1:N/2+1))),xlabel('f (kHz)'),ylabel('|H(f)| (dBW)')

