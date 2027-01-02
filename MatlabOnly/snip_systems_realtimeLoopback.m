Fs = 44100;   %taxa de amostragem, deve ser a mesma do código Java
numSamples = Fs/2; %número de amostras para DAC e ADC da placa de som
while 1 %laço eterno, interrompa com CTRL+C
    outputSignal=randn(numSamples,1); %gerar ruído branco gaussiano
    wavplay(outputSignal, Fs, 'async');  %reprodução não bloqueante
    inputSignal  = wavrecord(numSamples, Fs, 'int16'); %gravar
    subplot(211), plot(inputSignal); axis tight %gráfico no domínio do tempo 
    subplot(212), pwelch(double(inputSignal)); %no domínio da frequência
    drawnow %Força a atualização imediata dos gráficos dentro do laço
end