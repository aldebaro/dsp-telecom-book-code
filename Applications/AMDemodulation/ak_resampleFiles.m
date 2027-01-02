%Reamostra os arquivos de 44100 para 8000 Hz
N=4; %número de sinais AM (ou estações de rádio AM)
%Os arquivos de entrada devem ser nomeados amFile1_Fs44100Hz.wav, ...
%amFile2_Fs44100Hz.wav.wav, ..., amFileN_Fs44100Hz.wav.wav
%Os arquivos de saída serão nomeados amFile1.wav,... , amFileN.wav
myPath='.'; %diretório onde os arquivos podem ser encontrados, ex.: 'c:/mydir'
for i=1:N
    inputFileName=[myPath '/amFile' num2str(i) '_Fs44100Hz.wav'];
    [x,Fs_temp]=readwav(inputFileName); 
    if Fs_temp ~= 44100 %Fs_temp deve ser 44100
        error([inputFileName ' sampling frequency is not 44100 Hz!'])
    end
    %soundsc(x,Fs_temp); disp('Press a key'); pause
    Fs=8000; %nova frequência de amostragem
    y=resample(x,Fs,Fs_temp); %reamostrar de Fs_temp para Fs
    soundsc(y,Fs); disp('Press a key'); pause
    outputFileName=[myPath '/amFile' num2str(i) '.wav'];    
    maxAbs=max(abs(y))+eps; %restringir a [-1,1[.
    %use 16 bits por amostra e amostras brutas
    writewav(y/maxAbs,Fs,numberOfBitsPerSample,outputFileName,'16r'); %salvar
end