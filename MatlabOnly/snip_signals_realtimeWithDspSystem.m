exampleNumber=1; %escolha 1 (analisador de espectro) ou 2 (filtro digital)
Fs = 8000;   %definir taxa de amostragem (Hz)
%criar um objeto gravador de áudio:
microphone = dsp.AudioRecorder('NumChannels',1,'SampleRate',Fs);
if exampleNumber==1
    specAnalyzer = dsp.SpectrumAnalyzer; %objeto analisador de espectro
else
    [B,A]=butter(4,0.05); %Filtro Butterworth passa-baixas de 4ª ordem
    filterMemory=[]; %inicializar a memória do filtro
    speaker = dsp.AudioPlayer('SampleRate',Fs); %criar reprodutor de áudio
end
disp('Infinite loop, stop with CTRL+C...');
while 1 %loop infinito, pare com CTRL+C
    audio = step(microphone); %gravar áudio
    if exampleNumber==1 %analisador de espectro
        step(specAnalyzer,audio); %observar o áudio no domínio da frequência
    else %realiza a filtragem digital
        [output,filterMemory]=filter(B,A,audio,filterMemory);
        step(speaker, output); %enviar áudio filtrado para o reprodutor
    end
end