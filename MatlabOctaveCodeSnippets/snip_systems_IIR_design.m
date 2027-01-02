Wp=0.3; %frequência normalizada da banda passante (rad / pi)
Ws=0.7; %frequência normalizada da banda de rejeição (rad / pi)
Rp=1; %ondulação (ripple) máxima na banda passante em dB
Rs=40; %atenuação mínima na banda de rejeição em dB
[n,Wn] = buttord(Wp,Ws,Rp,Rs); %encontrar a ordem de Butterworth
[B,A]=butter(n,Wn); %projetar o filtro Butterworth
zp=exp(1j*pi*Wp); zs=exp(1j*pi*Ws); %Valores de Z em Wp e Ws
%% Verifica se o filtro obedece aos requisitos
linearMagWp = abs(polyval(B,zp)/polyval(A,zp)) %mag. em Wp
linearMagWs = abs(polyval(B,zs)/polyval(A,zs)) %mag. em Ws
Dp_result = 1-linearMagWp %desvio linear em Wp (linear)
Rp_result = -20*log10(1-Dp_result) %desvio (ondulação) em Wp (dB)
Ds_result = linearMagWs %desvio linear em Ws (linear)
Rs_result = -20*log10(Ds_result) %desvio (ondulação) em Ws (dB)

