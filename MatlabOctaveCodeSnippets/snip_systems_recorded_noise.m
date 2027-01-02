[x,Fs]=readwav('filteredNoise.wav'); %saída gravada
N=1024; %número de pontos da FFT
M=floor(length(x)/N); %número de segmentos de N amostras cada
x=x(1:N*M); x=x(:); %garantir que x seja um vetor coluna com N*M amostras
xsegments=reshape(x,N,M); %segmentar x em M blocos
X=abs(fft(xsegments)); %obter a magnitude para cada segmento
X=mean(transpose(X)); %transpor: a média precisa ser sobre as FFTs
f=Fs/N*(0:N/2)/1000; %criar abscissa em kHz. Fs/N é a largura do bin
plot(f,20*log10(X(1:N/2+1))),xlabel('f (kHz)'),ylabel('|H(f)| (dBW)')

