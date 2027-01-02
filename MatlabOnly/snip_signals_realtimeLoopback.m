Fs = 11025;   %definir taxa de amostragem (Hz)
fc = 1500; %frequência do cosseno (Hz)
recordingDuration = 1; %duração da gravação, em segundos
r=audiorecorder(Fs,16,1);
while 1 %loop infinito, pare com CTRL+C
    recordblocking(r,recordingDuration);
    inputSignal  = getaudiodata(r);
    p=audioplayer(r);
    subplot(211), plot(inputSignal); %gráfico no domínio do tempo 
    subplot(212), pwelch(double(inputSignal)); %no domínio da frequência
    drawnow %Força a atualização imediata dos gráficos dentro do laço
end