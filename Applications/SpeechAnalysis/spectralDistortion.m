%Obtém a distorção espectral (SD) quadro a quadro entre
%duas formas de onda de fala
target_filePointer=fopen('speech_ara11_eight_target.raw','rb');
synthetic_filePointer=fopen('speech_ara11_eight_synthetic.raw','rb');
Fs=11025; %frequência de amostragem (Hz)
target=fread(target_filePointer,Inf,'int16'); %fala alvo/original
synthetic=fread(synthetic_filePointer,Inf,'int16'); %fala sintética
fclose(target_filePointer);
fclose(synthetic_filePointer);
if 0
    plot(x), hold on, plot(y, 'r')
    soundsc(x,Fs); pause
    soundsc(y,Fs);
end
Nfft=2048; %número de pontos da FFT (deve ser o mesmo para ambos SD)
L=200; %comprimento da janela, isto é, número de amostras por janela (quadro)
S=71; %deslocamento da janela (em amostras)
M=ceil((length(target)-L)/S); %número de quadros descartando o último
sd_all=NaN*ones(M,1); %inicializar com NaN
sdAR_all=NaN*ones(M,1);
sdARp_all=NaN*ones(M,1);
silenceThresholddB=30; %obtido usando gráficos de endpointsDetector.m
isNotSilence=endpointsDetector(target,L,S,silenceThresholddB);
%isNotSilence=ones(size(isNotSilence)); %to disable the detector
disp(['Valid frames = ' num2str(sum(isNotSilence))]);
for i=1:M %não usar o último quadro, pois ele pode usar preenchimento com zeros (zero-padding)
    if isNotSilence(i)==0
        continue; %pular porque este é um quadro de silêncio
    end
    firstSample = 1+(i-1)*S;
    lastSample = firstSample + L - 1;
    x=target(firstSample:lastSample); %quadro do sinal alvo
    y=synthetic(firstSample:lastSample); %quadro do outro sinal
    sd_all(i)=ak_spectralDistortion(x,y,Nfft);
    sdAR_all(i)=ak_ARSpectralDistortion(x,y,10,Nfft);
    sdARp_all(i)=ak_ARSpectralDistortion(x,y,10,Nfft,60,1);
    disp(['#' num2str(i) ': SD=' num2str(sd_all(i)) ', AR SD=' ...
        num2str(sdAR_all(i)) ' and AR SD (power)= ' ...
        num2str(sdARp_all(i))]);
end
sd_all=sd_all(isNotSilence); %eliminar quadros de silêncio
sdAR_all=sdAR_all(isNotSilence);
sdARp_all=sdARp_all(isNotSilence);
SDmean = mean(sd_all); %obter os valores médios
SDARmean = mean(sdAR_all);
SDARpmean = mean(sdARp_all);
disp(['Averages: SD=' num2str(SDmean) ', AR SD=' num2str(SDARmean)...
    ' and AR SD with power=' num2str(SDARpmean)]);
%Quantização transparente: média <= 1 dB, sem SD>4 dB e <=2% em [2,4]
numValid = length(sdAR_all);
sdLargerThan4dB = 100*sum(sdAR_all>4)/numValid  %SD > 4 em %
sdBetween2And4 = 100*(sum((sdAR_all>=2)&(sdAR_all<=4)))/numValid %em [2,4]
clf, plot(sd_all), hold on, plot(sdAR_all, 'r') %plotar médias
plot(sdARp_all,'k'), legend('SD', 'AR SD', 'AR SD with power');
xlabel('frame number'); ylabel('dB')