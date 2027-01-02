function chunks = ak_sliceBitStream(bitStream, b)
% function chunks = ak_sliceBitStream(bitStream, b)
%entradas:
%  bitStream -> bits de entrada (0 ou 1), p. ex. [1 0 0 1 0]
%  b -> número de bits a serem usados em cada bloco de saída
%saída:
%  chunks -> bits fatiados, números de 0 a (2^b)-1
%Ver também: ak_sliceBytes e ak_unsliceBytes
bitStream=bitStream(:); %garantir que bitStream seja um vetor coluna
Nbits=length(bitStream); %obter o número de bits
numOfChunks= floor(Nbits/b); %floor descarta os bits restantes, se existirem
chunks = zeros(1,numOfChunks); %pré-aloca espaço em memória
for i=0:numOfChunks-1  %converter de 101.. para blocos
    temp = transpose(bitStream(i*b+1:i*b+b)); %extrair b bits como vetor linha    
    %precisa encontrar uma forma mais inteligente de realizar a conversão:
    temp = num2str(temp); %converter para string para usar bin2dec
    temp(find(isspace (temp)))=[]; %eliminar espaços (não exigido por
    %MATLAB, mas o bin2dec do Octave trata espaços como o bit 0)
    chunks(i+1) = bin2dec( temp ); %converter de binário para decimal
end
