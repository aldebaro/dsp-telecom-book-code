x=[1 2 3 4 5 6] %definir um vetor de teste arbitrário
X=fft(x); N=length(x); %calcular a FFT e seu comprimento
Xu=[X(1) 2*X(2:(N/2)) X((N/2)+1)]; %Xu = 2 u(f) X(f)
x2 = real(ifft(Xu,N)) %use preenchimento com zeros (zero-padding) de ifft. encontre x2=x

