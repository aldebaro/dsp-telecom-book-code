%% Antes deste, use ak_resampleFiles.m para pré-processar seus arquivos!
N=4; %número de sinais AM (ou estações de rádio AM)
%Os arquivos de entrada são nomeados amFile1.wav, amFile2.wav, ..., amFileN.wav
myPath='.'; %diretório onde os arquivos podem ser encontrados, ex.: 'c:/mydir'
%O primeiro arquivo determina a frequência de amostragem adotada Fs e
%a duração do sinal de saída
fileName=[myPath '/amFile1.wav']; %nome do primeiro arquivo
[x,Fs]=readwav(fileName); %Fs é a frequência de amostragem (Hz)
%soundsc(x,Fs); disp('Press a key'); pause
M=length(x); %número de amostras assumidas para o sinal de saída
U=16; %fator de upsampling (deve ser um inteiro) para aumentar Fs
for i=2:N
    fileName=[myPath '/amFile' num2str(i) '.wav'];
    [x,Fs_temp]=readwav(fileName);
    if Fs_temp ~= Fs
        error([fileName ' sampling freq. differs from amFile1.wav'])
    end
    if length(x) < M
        M=length(x); %atualizar M para ser a menor duração
    end
    %soundsc(x,Fs); disp('Press a key'); pause %enable to listen file
end
Fs_tx=U*Fs; %freq. de amostragem do sinal transmitido (saída multiplexada)
%Isso determina a largura de banda como Fs_tx/2, de modo que o
%sinal digital captura a faixa ]-Fs_tx/2, Fs_tx/2[
Fc_if=600e3; %frequência intermediária (IF) adotada pelo receptor (Hz)
%Assume-se que o sinal na frequência de RF é multiplicado por
%uma senoide com frequência intermediária (IF) e o sinal de saída
%está na frequência fmax=RF-IF. Levando em conta as negativas
%frequências, a faixa [-fmax, fmax] deve caber em ]-Fs_tx/2, Fs_tx/2[
%ou, equivalentemente, pelo teorema da amostragem, Fs_tx deve ser Fs_tx > 2 fmax
BWam = 5000; %cada AM tem BW=5 kHz e seu espaçamento de freq. é 10 kHz
freqRF=[610 620 630 650]*1000; %RF de cada estação
fmax=freqRF(end)-Fc_if+BWam;
if fmax > Fs_tx/2
    disp(['Maximum frequency = ' num2str(fmax)])
    disp(['Suggested upsampling factor D=' num2str(ceil(2*fmax/Fs))])
    error('Sampling theorem not obeyed. Increase upsampling factor!')
end
y=zeros(M*U,1); %pré-alocar espaço para o sinal de saída
n=transpose(0:M*U-1);
modulationIndex=0.5; %número dentro do intervalo ]0, 1[
for i=1:N
    fileName=[myPath '/amFile' num2str(i) '.wav'];
    disp(['Processing ' fileName])
    [x,Fs_temp]=readwav(fileName);
    x=x(1:M); %força todos os sinais a terem a mesma duração (comprimento)
    xup=resample(x,U,1);
    Fc=freqRF(i)-Fc_if;
    phase=2*pi*rand; %alguma fase arbitrária entre 0 e 2*pi rad
    xMax=max(abs(xup));
    A=xMax/modulationIndex; %amplitude da portadora
    carrier=cos(2*pi*Fc/Fs_tx*n+phase);
    y=y+((A+xup).*carrier); %adicionar ao sinal de saída multiplexado    
    %plot(xrf,'r'); hold on; plot(xup);
end
maxAbs=max(abs(y))+eps; %força a estar dentro de [-1,1[.
writewav(y/maxAbs,Fs_tx,'amMultiplexedSignals.wav','16r');
