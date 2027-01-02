N=32; %número de pontos da DFT
n=0:N-1; %abscissa para gerar o sinal abaixo
x=2+3*cos(2*pi*6/32*n)+8*sin(2*pi*12/32*n)...
    - 4*cos(2*pi*7/32*n)+ 6*sin(2*pi*7/32*n);
X=fft(x)/N; %calcular o espectro DTFS via DFT
X(abs(X)<1e-12)=0; %mascarar erros numéricos