w=linspace(-pi,pi,100); %frequência em rad
H=freqz(b,1,w); %calcular a resposta em frequência (b já foi definido)
H2=H.*exp(j*(N/2)*w); %compensar fase linear
plot(w,angle(H2)/pi*180); %converter para graus

