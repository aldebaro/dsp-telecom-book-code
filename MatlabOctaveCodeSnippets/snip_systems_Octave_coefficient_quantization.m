bi=7; % número de bits para a parte inteira
bf=8; % número de bits para a parte decimal
Bq=fixed(bi,bf,B); %quantizar coeficientes de B(z) usando Q7.8
Aq=fixed(bi,bf,A); %quantizar coeficientes de A(z) usando Q7.8

