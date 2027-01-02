N=100; x=randn(1,N); %WGN com média zero e variância unitária
y=filter(4,[1 0.5 0.98],x); %realização de um processo AR(2)
Py=mean(y.^2) %potência do sinal
[A,Perror]=aryule(y,2) %estimar filtro via LPC
h=impz(1,A,500); %resposta ao impulso de 1/A(z)
Eh=sum(h.^2) %energia da resposta ao impulso
Py - (Perror*Eh) %comparar Py com Perror*Eh