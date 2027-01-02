function y=ak_areColumnsOrthonormal(A)
% function y=ak_areColumnsOrthonormal(A)
%Retorna y=1 se as colunas da matriz A forem ortonormais entre si
%e 0 caso contrário. Não é necessário que a matriz A seja quadrada.

tolerance = 1e-13; %limiar para permitir erros numéricos
Ah = A'; %supor que a inversa é a hermitiana
allInnerProducts = Ah*A; %este resultado deve ser a matriz identidade
error = allInnerProducts - eye(size(allInnerProducts)); %obter o erro
maxAbsoluteError = max(abs(error(:)));
if maxAbsoluteError > tolerance 
    y=0;
else
    y=1;
end