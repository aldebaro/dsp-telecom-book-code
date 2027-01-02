function [y,n]=ak_convolution2(x1,x2,n1,n2)
% function [y,n]=ak_convolution2(x1,x2,n1,n2)
%calcular a convolução entre as sequências x1 e x2
%que começam nos índices n1 e n2, respectivamente
%Exemplo: [y,n]=ak_convolution2(1:3,5:8,-3,2); stem(n,y)
N1=length(x1); %obter o número de amostras em x1
N2=length(x2); %obter o número de amostras em x2
N=N1+N2-1; %este é o número de amostras na saída y
y=zeros(1,N); %pré-alocar espaço para y[n]
for i=0:N1-1 %calcular y[n] = sum_k x1[k] x2[n-k]
    for j=0:N2-1
        y(i+j+1) = y(i+j+1) + x1(i+1)*x2(j+1); %atualizar
    end
end
n=n1+n2:n1+n2+N-1; %gerar os índices de "tempo"