N=10; N1=5; k=0:N-1; %definir durações e k
Xk=(1/N)*(sin(k*N1*pi/N)./sin(k*pi/N)) .* ...
    exp(-j*k*pi/N*(N1-1)); %obter a DTFS diretamente
Xk(1)=N1/N; %eliminar o NaN (not a number) em Xk(1)
%segunda alternativa, via DFT. Gerar x[n]:
xn=[ones(1,N1) zeros(1,N-N1)] %período único de x[n]
Xk2=fft(xn)/N %DTFS via DFT, Xk2 é igual a Xk

