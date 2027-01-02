N=12; %período em amostras
n=transpose(0:N-1); %vetor coluna representando a abscissa
A=10; x=A*cos(pi/6*n + pi/3); %cosseno com amplitude de 10 V
X=(1/N)*fft(x);%calcular a DFT e normalizar para obter a DTFS

k=-N/2:N/2-1; %intervalo com k negativo (assuma que N é par)
X(abs(X)<1e-12)=0;%descartar valores pequenos (erros numéricos)
X=fftshift(X); %reorganizar para representar frequências negativas.
subplot(211);stem(k,abs(X));subplot(212);stem(k,angle(X));

