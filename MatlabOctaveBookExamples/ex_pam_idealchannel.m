fileHandler=fopen('myfile.bin','r'); %abrir em modo binário
if fileHandler==-1 %verificar se obteve sucesso
    error('Error opening the Tx file! Does it exist?');
end
inputBytes=fread(fileHandler, inf, 'uchar'); %ler bytes
fclose(fileHandler); %fechar o arquivo de entrada
b=4; %número de bits por símbolo
M=2^b; %número de símbolos
constel = -(M-1):2:(M-1); %criar constelação PAM
%Usa sobreamostragem L=1, de modo que a taxa de símbolos = Fs
Fs=100; %frequência de amostragem em Hz
chunksTx = ak_sliceBytes(inputBytes, b); %"cortar" bytes
symbols = constel(chunksTx+1); %obter os símbolos Tx
s = symbols; %oversampling=1, send the symbols themselves
r = s; %canal ideal: sinal recebido = transmitido
[chunksRx, r_hat]=ak_pamdemod(r,M); %Demodulação PAM
BER = ak_estimateBERFromBytes(chunksTx,chunksRx) %obter a BER
recoveredBytes = ak_unsliceBytes(chunksRx, b); %obter bytes
fileHandler=fopen('received.bin','w');%abrir em modo binário
if fileHandler==-1 %verificar se obteve sucesso
    error('Error opening the Rx file! Does it exist?');
end
fwrite(fileHandler, recoveredBytes, 'uchar'); %gravar arquivo
fclose(fileHandler); %fechar o arquivo com os bytes recebidos
