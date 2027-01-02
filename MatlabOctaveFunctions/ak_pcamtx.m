function [Ah,A,lambdas] = ak_pcamtx(data)
% function [Ah,A,lambdas] = ak_pcamtx(data)
%Análise de componentes principais (PCA).
%Entrada:
%  data - matriz de entrada M x D (M vetores de dimensão D cada)
%Saídas: 
%  Ah - matriz direta, hermitiana (transposta neste caso) de A
%  A  - matriz inversa com os componentes principais (ou autovetores) em
%       cada coluna
%  lambdas - matriz Mx1 de variâncias (autovalores)
%Exemplo de uso:
%x=[1 1; 0 2; 1 0; 1 4]
%[Ah,A]=ak_pcamtx(x) %basis functions are columns of A
%testVector=[1; 1]; %test: vector in same direction as first basis
%testCoefficients=Ah*testVector %result is [0.9683; -1.0307]
covariance = cov(data); % calcular a matriz de covariância
[pc,lambdas]=eig(covariance);%obter autovetores/autovalores
lambdas = diag(lambdas); % extrair a diagonal da matriz
[temp,indices]= sort(-1*lambdas);%ordena em ordem decrescente
lambdas = lambdas(indices); %reorganizar
A = pc(:,indices); %obter os componentes principais ordenados: colunas de A
Ah=A'; %fornecer também a matriz de transformação direta (Hermitiana de A)
