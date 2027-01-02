%Passo 1b - encontrar o início dos bursts de correção de frequência

%Reamostra para a taxa de baud (símbolos) para uma mais rápida
%Busca de burst de correção de frequência
if 1
    %use uma razão mais precisa
    [Interpolation,Decimation]=rat(SymbolRate/SampleRate);
else %opção mais rápida
    Interpolation = 13; %usado para reamostragem para 270.8333 kHz
    Decimation = round(SampleRate*Interpolation/SymbolRate);
end
t = resample(r,Interpolation,Decimation); %t está na taxa de símbolos

%Encontrar rajadas (bursts) de correção de frequência no arquivo
thresholdForDetectionInRad=1; %1 radiano
[fcch_start, fcchStartCandidates] = find_fcch(t,1,length(t), ...
    showPlots, thresholdForDetectionInRad);

disp('Found the following FHCC (first samples):')
fcchStartCandidates
disp('First difference of vector above:')
diff(fcchStartCandidates)
disp('Obs: theoretically, 4 FCCHs within a block are separated by 12500 symbols,')
disp('from 10 frames, each with 156.25*8=1250 symbols. And the last FCCH in a 51-multiframe')
disp('is separated from the next first FHCC by 11*1250=13750 symbols due to the idle frame.');
