%Passo 1c - estimar o deslocamento de frequência e corrigi-lo.
%Usa resample para 4 vezes a taxa de símbolos.

oversampling=1; %o sinal está na taxa de símbolos
if 0 %use apenas o primeiro FB
    freq_offset = calc_freq_offset(t,fcch_start,oversampling,showPlots);
else %Estimar o deslocamento de frequência como uma média sobre todos os FBs encontrados
    freq_offset = 0;
    for i=1:length(fcchStartCandidates)
        freq_offset = freq_offset + calc_freq_offset(t,...
            fcchStartCandidates(i),oversampling,showPlots);
    end
    freq_offset = freq_offset/length(fcchStartCandidates);
end

%Converter de rad para Hz (lembre-se de que o sinal está na taxa de baud)
frequency_offset_before_Hz=freq_offset*SymbolRate/(2 * pi);
disp(['Original frequency offset = ' num2str(frequency_offset_before_Hz) ' Hz']);

%Reamostra o sinal original para 4x a taxa de baud GSM
oversampling = 4;
if 1
    %use uma razão mais precisa
    [Interpolation,Decimation]=rat(oversampling*SymbolRate/SampleRate);
else %opção mais rápida
    Interpolation = 13; %usado para reamostragem para 270.8333 kHz
    Decimation = round(SampleRate*Interpolation/(oversampling*SymbolRate));
end
r = resample(r,Interpolation,Decimation);
%agora r tem Fs= 4 x 270.8333 kHz = 1.0833 MHz
fcch_start = fcch_start * oversampling; %atualizar amostra inicial de FCCH

% Corrigir a frequência de todo o vetor
n=transpose(0:length(r)-1);
r = r .* exp(-1j*n*freq_offset / oversampling);

% Verifica o deslocamento mais uma vez, só por diversão
freq_offset=calc_freq_offset(r,fcch_start,oversampling,0);
frequency_offset_after_Hz=freq_offset*SymbolRate/(2 * pi);
disp(['Residual frequency offset after correction = ' num2str(frequency_offset_after_Hz) ' Hz']);