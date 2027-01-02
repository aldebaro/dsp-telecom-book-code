N=3; %ordem do filtro
fc=0.4*pi; %frequência de corte (rad)
h=fir1(N,fc/pi); %projetar filtro passa-baixas
n=0:1000-1; %abscissa
x=4*cos(pi/8*n) + 6*cos(0.7*pi*n+pi/5); %sinal de entrada
y=conv(x,h); %filtrar
xRecovered=deconv(y,h); %tentar fazer a deconvolução

