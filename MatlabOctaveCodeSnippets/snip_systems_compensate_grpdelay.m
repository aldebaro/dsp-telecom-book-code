x=[1:20,20:-1:1]; %sinal de entrada a ser filtrado, em Volts
[B,A]=butter(8,0.3); %Filtro IIR
h=impz(B,A,50); %truncar h[n] usando 50 amostras
y=conv(x,h);  %convolução y=x*h
x=x(:); y=y(:); %força tanto x quanto y a serem vetores-coluna
meanGroupDelay=5 %"melhor" atraso estimado do filtro
y(1:meanGroupDelay)=[]; %compensar o atraso do filtro
y(length(x)+1:end)=[]; %eliminar a cauda da convolução
mse=mean( (x-y).^2 ) %calcular o erro quadrático médio
SNR=10*log10(mean(x.^2)/mse) %estimar relação sinal/ruído
stem(0:length(x)-1,x); hold on %entrada
stem(0:length(y)-1,y,'r') %saída alinhada com a entrada
stem(0:length(y)-1,x-y,'k') %por exemplo, calcular erro após alinhamento

