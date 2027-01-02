function y=ak_zeroOrderHolder(x, L)
% function y=ak_zeroOrderHolder(x, L)
%Repete L vezes cada valor do array x, imitando um de ordem zero 
%retentor (ZOH). Veja implementações alternativas em:
%http://www.mathworks.com/matlabcentral/answers/46898-repeat- ...
%    element-of-a-vector-n-times-without-loop
%Exemplo:
%  L=2; y=ak_zeroOrderHolder(1:3, L)
%saídas
%  y=[1     1     2     2     3     3]
x=transpose(x(:)); %tornar x um vetor linha
y=ones(L,1)*x; %matriz com repetições. Poderia usar a função repmat
y=transpose(y(:)); %tornar y um vetor linha