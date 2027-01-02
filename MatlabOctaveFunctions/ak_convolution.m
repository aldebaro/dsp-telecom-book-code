function y=ak_convolution(x,h)
% function y=ak_convolution(x,h)
%convolução entre as sequências x e h
N1=length(x); %obter o número de amostras em x
N2=length(h);
N=N1+N2-1; %este é o número de amostras na saída y
y=zeros(1,N); %pré-alocar espaço para y[n]
for i=1:N1 %calcular y[n]= sum_k x[k] h[n-k]
    y(i:i+N2-1)=y(i:i+N2-1)+x(i)*h; %escalando h por x(i)
end