%Especificar: N-período, N1/N-ciclo de trabalho (duty cycle), N0-atraso, k-frequência
N=50; N1=15; N0=4; k=0:N-1;
xn=[ones(1,N1) zeros(1,N-N1)]; %x[n]
Xk=fft(xn)/N; %calcular a DTFS de x[n]
phase = -2*pi/N*N0*k; %definir fase linear 
Yk=Xk.*exp(j*phase); %impor a fase linear
yn=ifft(Yk)*N; %recuperar o sinal no domínio do tempo

