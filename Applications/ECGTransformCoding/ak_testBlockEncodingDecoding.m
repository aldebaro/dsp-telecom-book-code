%script simples para testar ambos os estágios de codificação e decodificação
%não usar ECG, apenas um sinal curto
M=4; %dimensão da transformada
if 0 %escolha entre duas opções interessantes
    x=randn(2*M,1); %criar um sinal aleatório com dois blocos de M amostras cada
else
    x=transpose(1:2*M);
end

%construir uma transformada linear. Nota: as colunas de A são a base
%funções. Escolherei funções que são suaves e outras "nervosas"
if 1 %escolha entre duas opções interessantes
    Ainverse=dctmtx(M); %dctmtx gera matrizes para a transformada direta
    A=inv(Ainverse); %Matriz DCT
else %use uma matriz não singular arbitrária
    A =[1 0  1  0;  %note que, como A não é unitária neste exemplo
        1 1  0  1;  %a primeira base [1 1 1 1] não representa o
        1 2 -1  0   %Nível DC (médio) do sinal.
        1 3  0  1];
    Ainverse = inv(A);
    M=4;
end
%plot(A) %plot basis functions

%exemplo simples de codificação/decodificação
K=1; %K é o número de coeficientes que devem ser mantidos (os
%outros são descartados)
X=ak_1dBlockCoding(x,Ainverse,K); %codificação
x2=ak_1dBlockDecoding(X,A,K); %decodificação

%análise
error = x-x2; %calcular o erro
abscissa=1:length(x);
clf; %limpar figura anterior, se existir
plot(abscissa,x,abscissa,x2,abscissa,error) %mostrar gráficos
legend('original','reconstructed','error');
mse = mean(error.^2); %calcular o erro quadrático médio (MSE)
rt = 100*K/M; %calcular a razão entre os comprimentos de saída e entrada
disp(['MSE = ' num2str(mse)]);
disp(['RT = ' num2str(rt)]);
