function [Fcascade, Gcascade]=ak_friisCascadeNoiseFactor(F, G)
% function [Fcascade, Gcascade]=friisCascadeNoiseFactor(F, G)
%Implementa a fórmula de Friis para fator de ruído, onde F é o array
%com fatores de ruído e G os ganhos, em escala linear.
Fcascade = F(1); Gcascade = G(1); %inicialização
for i=2:length(F) %levar em conta todos os estágios
    Fcascade = Fcascade + (F(i)-1)/Gcascade; %Da equação de Friis
    Gcascade = Gcascade*G(i); %atualizar para a próxima iteração
end