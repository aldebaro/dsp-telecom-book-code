function [x_even, x_odd] = ak_getEvenOddParts(x,n)
% function [x_even, x_odd] = ak_getEvenOddParts(x,n)
%Obter as partes par e ímpar de um sinal.
%Toma amostras de um sinal x[n] organizadas em um vetor x
%de N elementos e os valores inteiros consecutivos de n para
%esses N elementos, para calcular suas componentes par e ímpar.
%Exemplos de um degrau, parábola e triângulo, respectivamente:
%x=[0 0 0 1 1 1 1 1]; n=-3:4; ak_getEvenOddParts(x,n);
%n=1:100; x=n.^2; ak_getEvenOddParts(x,n);
%M=40;x=[(0:M) (M-1:-1:0)]; n=20+(0:2*M); ak_getEvenOddParts(x,n);

x=x(:); %torná-lo um vetor coluna
n=n(:); %torná-lo um vetor coluna
N = length(n); %número de elementos
if length(x) ~= N
    disp(['Error: length(x)=' num2str(length(x)) ...
        ' and length(n)=' num2str(N)])
    error('Vectors need to have same number of elements!')
end

%criar x[-n]
minus_n = flipud(-n);
x_minus_n = flipud(x);

%encontrar os valores mínimos
minimum_n = min([n; minus_n]);
maximum_n = max([n; minus_n]);

n_new = minimum_n:maximum_n; %criar um novo intervalo

%criar novos vetores com elementos suficientes para armazenar todas as amostras
x_new = zeros(length(n_new), 1);
x_minus_n_new = zeros(length(n_new), 1);

%copiar vetores com faixa original n para vetores com
%o novo intervalo n_new
x_relative_index = find(n_new == min(n));
x_new(x_relative_index:x_relative_index+N-1) = x;

x_relative_index = find(n_new == min(minus_n));
x_minus_n_new(x_relative_index:x_relative_index+N-1) = x_minus_n;

%encontrar as componentes par e ímpar
x_even = 0.5*(x_new + x_minus_n_new);
x_odd = 0.5*(x_new - x_minus_n_new);

if nargout < 1 %plotar a saída
    subplot(311)
    %stem(n,x) %use the original range of n
    stem(n_new,x_new) %novo intervalo de n
    ylabel('x[n]')
    subplot(312), stem(n_new,x_even)
    ylabel('x_{even}[n]')
    subplot(313), stem(n_new,x_odd)
    ylabel('x_{odd}[n]')
    xlabel('n')
end