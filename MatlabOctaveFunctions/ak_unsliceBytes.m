function outputBytes = ak_unsliceBytes(chunks, b)
% function outputBytes = ak_unsliceBytes(chunks, b)
%Reorganiza (concatena) blocos (chunks) em bytes. Os "chunks" são
%números inteiros de 0 a 2^(b-1) que podem ser representados por b bits,
%e podem corresponder aos símbolos de uma constelação com 2^b
%símbolos. (por bloco) 
%Nesta implementação, b deve ser 1, 2, 4 ou 8 bits.
%
%Exemplo assumindo blocos de uma constelação com b=2 bits/símbolo
%chunks=[0, 0, 2, 1, 3, 3, 3, 3]; %correspond to 16 bits: 2 bytes
%bytes=ak_unsliceBytes(chunks, 2) %result are bytes=[9   255]
%chunksAgain=ak_sliceBytes(bytes, 2) %get the chunks back
%Note que o primeiro byte (9) corresponde à combinação de blocos (chunks)
%[0, 0, 2, 1] e o segundo (255) de [3, 3, 3, 3].
%
%Ver também: ak_sliceBytes e ak_sliceBitStream
if rem(8,b)~=0
    disp('this is a very simple unslicer');
    disp('try writing a more general code. This one is limited:');
    error('b must be 1, 2, 4 or 8 bits per symbol');    
end
numOfChunksPerByte = 8/b; %armazena quantos blocos (chunks) há em um byte
if numOfChunksPerByte == 1 %nada a fazer além de uma conversão de tipo (cast)
    outputBytes = double(chunks);
    return;
end
chunks = double(chunks); %evitar problemas se chunks for uint8,int8,etc.
N = floor(length(chunks) / numOfChunksPerByte);
if N~=(length(chunks) / numOfChunksPerByte) %descarta se necessário
    disp(['Warning: input length is not a multiple of 8 bits!']);
    numOfDiscarded=length(chunks)-N*numOfChunksPerByte;
    disp(['The last ' num2str(numOfDiscarded) ...
        ' chunks were discarded.']);
end        
outputBytes = zeros(1,N); %pré-aloca espaço em memória
chunkCount = 1; %contar blocos
for i=1:N
    temp = chunks(chunkCount);
    chunkCount = chunkCount + 1;
    for j=2:numOfChunksPerByte
        temp = bitshift(temp,b);
        temp = temp + chunks(chunkCount);
        chunkCount = chunkCount + 1;
    end
    outputBytes(i) = temp;
end