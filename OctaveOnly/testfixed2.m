randn('seed',0); %reiniciar a semente de randn
N=100; %número de amostras
x=20*randn(1,N); %gerar amostras aleatórias
M=4; %ordem do filtro
[B,A]=butter(M,0.3); %projetar filtro IIR
%Definir elementos em ponto fixo
is=3; % número de bits para a parte inteira
ds=5; % número de bits para a parte decimal
xf=fixed(is,ds,x); %quantizar a entrada
Bf=fixed(is,ds,B); %quantizar o numerador do filtro
Af=fixed(is,ds,A); %quantizar o denominador do filtro
y_cn_in=filter(B,A,x); %saída com precisão infinita
y_cq_in=filter(Bf,Af,x); %saída com coeficientes quantizados, mas não a entrada
y_cq_iq=filter(Bf,Af,xf); %saída com coeficientes e entrada quantizados
y_cn_iq=filter(B,A,xf); %saída apenas com entrada quantizada

clf
plot(x);
hold on
plot(xf.x,'r');
legend('Original input','Quantized input');
print -depsc '../../FiguresNonScript/octave_fixed1.eps'

clf
plot(y_cn_in)
hold on
plot(y_cq_in,'r')
%   writeEPS('octave_fixed1')
%plot(y_cn_iq,'r')
legend('Original coefficients','Quantized coefficients');
print -depsc '../../FiguresNonScript/octave_fixed2.eps'