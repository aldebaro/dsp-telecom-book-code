function chunks = ak_sliceBytes(inputBytes, b)
% function chunks = ak_sliceBytes(inputBytes, b)
%entradas:
%  inputBytes -> bytes de entrada, números de 0 a 255
%  b -> número de bits a serem extraídos de cada byte. O
%       o valor de b deve ser 1, 2, 4 ou 8.
%saída:
%  chunks -> bytes fatiados, números de 0 a (2^b)-1 que podem 
%            representar os 2^b símbolos de um modulador digital
%Exemplo:
% ak_sliceBytes([255 16], 4) %fazer slice ("cortar") em blocos de b=4 bits
% ans = 15    15     1     0 %output
%Ver também: ak_unsliceBytes e ak_sliceBitStream

if rem(8,b)~=0
    disp('this is a very simple slicer');
    disp('try writing a more general code. This one is limited:');
    disp('the input data must be bytes (numbers from 0 to 255) and');
    error('b must be b=1, 2, 4 or 8 bits per symbol');    
end

%verificar a faixa dinâmica de entrada:
if min(inputBytes) < 0
    error('input bytes cannot be less than 0');
end
if max(inputBytes) > 255
    error('input bytes cannot be greater than 255');
end

numOfChunksPerByte = 8/b; %armazena quantos blocos (chunks) há em um byte
if numOfChunksPerByte == 1 %nada a ser feito
    chunks = inputBytes;
    return;
end
N=length(inputBytes);
chunks = zeros(1,N*numOfChunksPerByte); %pré-aloca espaço em memória
chunkCount = 1; %contar blocos
for i=1:N %para todos os bytes
    thisByte = inputBytes(i);
    rangeOfBits = 8:-1:8-b+1; %redefinir a faixa
    for j=0:numOfChunksPerByte-1
        tempArray = bitget(uint8(thisByte),rangeOfBits);        
        tempArray = num2str(tempArray);
        %o seguinte não é exigido pelo Matlab, mas pelo bin2dec do Octave
        %trata espaços como o bit 0
        tempArray(find(isspace(tempArray)))=[]; %eliminar espaços 
        chunks(chunkCount) = bin2dec(tempArray);
        rangeOfBits = rangeOfBits - b; %atualizar o intervalo
        chunkCount = chunkCount + 1;
    end
end