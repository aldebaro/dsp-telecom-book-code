Ts = 0.001; %intervalo de amostragem (em segundos)
xi = 0.2; %fator de escala (metade da largura do lóbulo principal) em segundos
gamma = 0.5; %deslocamento no tempo
t = -1.6:Ts:1.6; %definir abscissa de tempo discreto com resolução fina
x = 3*sinc((t-gamma)/xi); %definir o sinal x(t)
plot(t,x); 

