function bestCodewordIndex = ak_vectorQuantizer(vector, codebook)
% function bestCodewordIndex = ak_vectorQuantizer(vector, codebook)
%Codificar o vetor de entrada usando a matriz de livro-código N x K utilizando a
%distância (erro quadrático). Retorna o índice da melhor palavra-código.
[numOfCodewords,K]=size(codebook);
minimumDistance = Inf; %inicializar com número grande
bestCodewordIndex = -1; %inicializar com número inválido
vector = transpose(vector(:)); %garantir que seja um vetor linha
for j=1:numOfCodewords %buscar todas as palavras-código no codebook
    error=vector-codebook(j,:); % erro
    squaredError=sum(error.*error); %distância euclidiana ao quadrado
    if squaredError < minimumDistance %atualizar
        bestCodewordIndex = j;
        minimumDistance = squaredError; %atualizar o melhor
    end
end
