[s,Fs,numbits]=readwav('WeWereAway.wav'); %ler arquivo wav
s = s - mean(s(:)); %extrair qualquer eventual nível DC
Nfft=1024; %número de pontos da FFT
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
ylabel('Frequency (Hz)'); xlabel('Time (sec)'); hold on;
t = linspace(0, N / Fs, numFrames); %abscissa
for i=1:numFormants %plotar os formantes
    text(t,formants(:,i),num2str(i),'color','blue')
end

