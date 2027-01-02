N=12; %período em amostras
n=transpose(0:N-1); %vetor coluna representando a abscissa
Vp=10; x=Vp*cos(pi/6*n + pi/3); %cosseno com amplitude de 10 V
X=(1/N)*fft(x);%calcular a DFT e normalizar para obter a DTFS
A=ak_fftmtx(N,2); %Matriz DFT com a normalização da DTFS
X2=A*x; %calcular a DTFS por meio da matriz DFT normalizada

