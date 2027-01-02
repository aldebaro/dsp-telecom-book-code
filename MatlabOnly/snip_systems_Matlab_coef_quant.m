bi=7; % número de bits para a parte inteira
bf=8; % número de bits para a parte decimal
b=bi+bf+1; %número total de bits, incluindo o bit de sinal
signed=1; %use números com sinal (isto é, não "unsigned")
Bq=fi(B,signed,b,bf); %quantizar coeficientes de B(z) usando Q7.8
Aq=fi(A,signed,b,bf); %quantizar coeficientes de A(z) usando Q7.8
zplane(double(Bq),double(Aq)) %converter para double antes de manipular