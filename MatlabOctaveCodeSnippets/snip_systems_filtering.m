[B,A]=butter(8,0.3); %Filtro IIR
h=impz(B,A,50); %obter h[n], truncado em 50 amostras
grpdelay(B,A); %plota o atraso de grupo do filtro
x=[1:20,20:-1:1]; %sinal de entrada a ser filtrado, em Volts
X=fft(x)/length(x); %FFT de x, a ser lida em Volts
y=conv(x,h); %convolução y=x*h

