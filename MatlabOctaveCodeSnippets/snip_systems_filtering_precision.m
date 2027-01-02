N=100; %número de amostras
x=20*randn(1,N); %gerar amostras aleatórias
M=4; %ordem do filtro
[B,A]=butter(M,0.3); %projetar filtro IIR
%Definir elementos em ponto fixo:
bi=3; % número de bits para a parte inteira
bf=5; % número de bits para a parte fracionária
xf=fixed(bi,bf,x); %quantizar a entrada
Bf=fixed(bi,bf,B); %quantizar o numerador do filtro
Af=fixed(bi,bf,A); %quantizar o denominador do filtro
y1=filter(B,A,x); %saída com precisão dupla ("infinita")
y2=filter(Bf,Af,x); %quantizado: apenas coeficientes do filtro
y3=filter(Bf,Af,xf);%quantizado: entrada e coeficientes
y4=filter(B,A,xf); %quantizado: apenas entrada
y5=fixed(bi,bf,y1); %quantizado: entrada, saída e coeficientes