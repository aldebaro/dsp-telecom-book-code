global showPlots syncBits syncSymbols

showPlots=1; %use 1 para mostrar gráficos

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%1) Pré-processamento
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%bits de sincronismo
syncBits = [1, 0, 1, 1, 1, 0, 0, 1, 0, 1, 1, 0, 0, 0, ...
    1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 1, 1, ...
    1, 0, 0, 1, 0, 1, 1, 0, 1, 0, 1, 0, 0, 0, 1, 0, 1, ...
    0, 1, 1, 1, 0, 1, 1, 0, 0, 0, 0, 1, 1, 0, 1, 1];
%mapear bits de sincronismo para símbolos GMSK
syncSymbols = T_SEQ_gen(syncBits);

rand('twister',0);
randn('state',0);

% Selecione o arquivo para analisar
FileName='GSMSP_20070204_robert_dbsrx_953.6MHz_128.cfile';
SampleRate = 500000; %em Hz

%Algumas constantes:
FilterBandWidth = 100000; %Hz
SymbolRate = 270833; %bauds
Interpolation = 13; %usado para reamostragem
showPlots = 1; %mostrar gráficos se igual a 1

% Carrega o arquivo com Fs = 500 kHz
r_original = read_complex_binary(FileName);

%Usa um filtro passa-baixas para limpar o sinal
filt = fir1(40, 2*FilterBandWidth/SampleRate);
r = conv(r_original,filt);

%Converte para cima (upconvert) para 4 vezes a taxa de símbolos GSM: 4 x 270.8333 kHz
oversampling = 4;
Interpolation = 13; %usado para reamostragem
Decimation = 6; %nota: 13/6*500/4 = 270.8333 kHz
%fazer r ter aproximadamente Fs= 4 x 270.8333 kHz
r = resample(r,Interpolation,Decimation);
SampleRate2 = Interpolation / Decimation * SampleRate;

%Há um deslocamento de frequência entre o Tx e o Rx:
frequency_offset_Hz = 8.6956e+003; % em Hz
%Converte de Hz para rad
freq_offset_rad = 2*pi*frequency_offset_Hz/SampleRate2;

% Corrigir a frequência de todo o vetor
n=transpose(0:length(r)-1);
r = r .* exp(-j*n*freq_offset_rad);

%amostra onde se estimou que um FCCH começa
if 0 %caso queira aprender com o script ak_step2a
    fcch_start = 56848-5000;
    ak_step2a
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%2) Encontrar três FHCC via correlação cruzada máxima
%   entre syncSymbols e r
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% O sinal r tem taxa de amostragem=SampleRate2 enquanto
% o sinal syncSymbols tem taxa de amostragem = SymbolRate.
% Lembre-se de que SampleRate2 = oversampling * SymbolRate
% e preste atenção ao calcular a correlação cruzada.
% Considera que os três FHCC estão nos intervalos de r:
startSamples = [56838 106838 156838];
endSamples = startSamples + 650;
%por exemplo, o 1º FHCC está entre 56838 e 57488 de r