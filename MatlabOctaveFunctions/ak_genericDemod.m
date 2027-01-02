function [symbolIndex, x_hat]=ak_genericDemod(x,constel)
% function [symbolIndex, x_hat]=ak_genericDemod(x,constel)
%Encontra o símbolo vizinho mais próximo para qualquer constelação.
%Entradas:  x os símbolos (PAM, QAM ou vetores 3D, etc.) a serem
%         "demodulado", um por coluna (PAM e QAM podem ser vetores
%         com números reais e complexos, respectivamente).
%         constel - constelação com um símbolo por coluna
%Saídas: symbolIndex contém os índices de 0 a M-1, onde
%         x_hat tem o(s) símbolo(s) mais próximo(s) e a mesma dimensão que x
%Uso:
%x=[2,2+4j,-1,-1,-j], c=[1,j,-1,-j], [s,x_hat]=ak_genericDemod(x,c)
%x=rand(3,5); c=[1 0;0 1;1 1]; [s,x_hat]=ak_genericDemod(x,c)
if isvector(x)
    S=length(x); %número de símbolos (PAM ou QAM) em x
    if ~isvector(constel)
        error('Constellation must be a vector if input is a vector');
    end
    x=transpose(x(:)); %garantir que x seja um vetor linha
    constel=transpose(constel(:)); %garantir que constel seja um vetor linha
    M=length(constel); %número M de símbolos na constelação
    D=1; %supor que a dimensão é 1
else
    [D,S]=size(x); %S símbolos de dimensão D são organizados em colunas
    [D2,M]=size(constel); %obter o número M de símbolos na constelação
    if D ~= D2
        error('Dimension (number of rows) must be same for inputs');
    end
end
symbolIndex=zeros(1,S); %pré-alocar espaço para S índices
x_hat=zeros(D,S); %pré-alocar espaço para S símbolos de dimensão D
for i=1:S %laço sobre todos os S vetores de entrada em x
    bestSymbolIndex = 1; %assumir temporariamente o primeiro símbolo como o mais próximo
    minDistance=norm(x(:,i)-constel(:,bestSymbolIndex),2);%inicializar 
    for j=2:M %buscar todos os outros símbolos na constelação
        distance = norm(x(:,i)-constel(:,j),2); %Distância euclidiana
        if distance < minDistance %atualizar o melhor símbolo se verdadeiro
            minDistance = distance; %atualizar distância mínima
            bestSymbolIndex = j; %armazena o índice do melhor símbolo
        end
    end
    symbolIndex(i)=bestSymbolIndex-1; %armazena o índice do melhor símbolo
    x_hat(:,i)=constel(:,bestSymbolIndex); %e símbolo correspondente
end