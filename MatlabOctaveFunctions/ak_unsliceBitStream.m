function bitStream = ak_unsliceBitStream(chunks, b)
% function bitStream = ak_unsliceBitStream(chunks, b)
%entradas:
%  chunks -> bits fatiados, números de 0 a (2^b)-1
%  b -> número de bits a serem usados em cada bloco de saída
%saída:
%  bitStream -> bits de entrada (0 ou 1) como um vetor coluna
bits=dec2bin(chunks,b); %converter para bits
%preparar para concatenar ao longo das colunas via comando bits(:)
bits=transpose(bits); 
bitStream=bits(:); %gerar um vetor coluna
if length(bitStream) ~= b*length(chunks)
    error('Input chunks have numbers outside range [0,2^b-1]')
end
%neste ponto, bitStream é "char" (uma string) e deve ser convertido
%para um número ou para o tipo "logical"
bitStream = str2num(bitStream); %converter para double
bitStream = logical(bitStream); %converter para logical