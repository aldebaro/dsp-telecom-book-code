%% Figura do livro [widebandSpectrogram]: Exemplo de espectrograma de banda larga de um sinal de voz.
close all
[s,Fs]=readwav('WeWereAway.wav'); %ler arquivo wav
Nfft = 1024; %número de pontos da FFT

isBW = strcmp(getenv('AK_BW_FIGURES'), '1');

%% Fig. 1
M=64; %comprimento da janela
specgram(s,Nfft,Fs,hann(M),round(3/4*M));
if isBW, colormap(flipud(gray(256))); end
colorbar
title('Wideband spectrogram')
writeEPS('widebandSpectrogram','font12Only')

%% Fig. 2
%% Figura do livro [narrowbandSpectrogram]: Exemplo de espectrograma de banda estreita de um sinal de voz.
M=256;specgram(s,Nfft,Fs,hann(M),round(3/4*M));
if isBW, colormap(flipud(gray(256))); end
colorbar
title('Narrowband spectrogram')
writeEPS('narrowbandSpectrogram','font12Only')

%% Fig. 3
%% Figura do livro [formantsAndSpectrogram]: Espectrograma e trajetórias dos quatro primeiros formantes
%  frequências estimadas via LPC para uma frase falada ``We were away''.
s = s - mean(s(:)); %extrair qualquer eventual nível DC
N = length(s); %número de amostras no sinal
frame_duration = 160; %duração do quadro
step = 80; %número de amostras que a janela é deslocada
order = 10 %Ordem LPC
numFormants = 4 %número desejado de formantes
%calcular o número de quadros no sinal
numFrames = floor((N-frame_duration) / step ) + 1
window = hamming(frame_duration); %janela para análise LPC
formants = zeros(numFrames,numFormants); %pré-alocar
for i=1:numFrames %percorrer todos os quadros
    startSample=1+(i-1)*step; %primeira amostra do quadro
    endSample=startSample + frame_duration - 1; %fim do quadro
    x = s(startSample:endSample); %extrair amostras do quadro
    x = x.* window; %janelamento
    a = aryule(x,order); %Análise LPC
    poles = roots(a); %Raízes do filtro 1/A(z)
    freqsInRads = atan2(imag(poles),real(poles)); %ângulos
    freqsHz = round(sort(freqsInRads*Fs/(2*pi)))'; %em Hz
    frequencies=freqsHz(freqsHz>5); %mantém apenas > 5 Hz
    formants(i,:) = frequencies(1:numFormants); %formantes
end
window = blackman(64); %janela para o espectrograma
specgram(s,Nfft,Fs,window,round(3/4*length(window)));
if isBW, colormap(flipud(gray(256))); end
ylabel('Frequency (Hz)'); xlabel('Time (sec)'); hold on;
t = linspace(0, N / Fs, numFrames); %abscissa
for i=1:numFormants %plotar os formantes
    if isBW
        % Subamostrar os rótulos de texto em P&B para que os halos brancos em pílula fiquem nítidos e nunca se sobreponham
        idxLabel = 1:4:numFrames;
        plot(t, formants(:,i), '-', 'Color', [1 1 1], 'LineWidth', 1.8, 'Tag', 'AK_STYLED');
        plot(t, formants(:,i), '-', 'Color', [0 0 0], 'LineWidth', 0.8, 'Tag', 'AK_STYLED');
        text(t(idxLabel), formants(idxLabel,i), num2str(i), 'Color', 'k', ...
            'FontSize', 8, 'FontWeight', 'bold', 'BackgroundColor', 'w', ...
            'Margin', 0.1, 'HorizontalAlignment', 'center');
    else
        text(t,formants(:,i),num2str(i),'color','blue')
    end
end
writeEPS('formantsAndSpectrogram','font12Only')