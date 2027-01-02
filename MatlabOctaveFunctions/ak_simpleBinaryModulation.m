function outputWaveform = ak_simpleBinaryModulation( ...
    modulation, bits)
% function outputWaveform = ak_simpleBinaryModulation(
%   modulação, bits)
%Entradas: modulation -> use 'ASK', 'FSK' ou 'PSK'
%        bits, gere p. ex. com b = floor(2*rand(1,10))
%Exemplo:
% s = ak_simpleBinaryModulation('ASK',floor(2*rand(1,20)))
Fs = 16000; %Frequência de conversão D/A em Hz
Rsym = 500; %taxa de sinalização (de símbolo) em bauds
L = round(Fs/Rsym); %fator de sobreamostragem
N = length(bits); %número de bits aleatórios a serem transmitidos
n=0:L-1; %índice para gerar S amostras das formas de onda
%Projetar o par de formas de onda para representar os bits 0 e 1:
switch modulation
    case 'ASK'
        A0 = 0; A1 = sqrt(8); w = pi/16;
        s0 = A0 * cos(w * n); s1 = A1 * cos(w * n);
    case 'FSK'
        w0 = pi/16; w1 = 3*pi/16; A = 2;
        s0 = A * cos(w0 * n); s1 = A * cos(w1 * n);        
    case 'PSK'
        w = pi/16; A = 2; 
        s0 = A * cos(w * n);
        s1 = -A * cos(w * n); %mesmo que s1=A*cos(w*n + pi)
end
%Gerar toda a forma de onda selecionando o segmento da forma de onda
outputWaveform = zeros(1,N*L); %pré-aloca espaço em memória
for i=1:N
    bitTx = bits(i); %obter um bit
    startSample = 1+(i-1)*L; %local para o sinal de saída
    if bitTx == 1 %escolha o segmento para o bit 1 ou 0
        outputWaveform(startSample:startSample+L-1) = s1;
    else
        outputWaveform(startSample:startSample+L-1) = s0;        
    end
end