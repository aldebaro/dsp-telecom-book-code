%% Este script realiza as operações de demultiplexação e demodulação
% no arquivo am_real.wav, que contém estação de rádio AM digitalizada
% sinais da Bay Area, EUA. Aqui, a filtragem é feita em estágios.
close all, clear *
% Primeiro a frequência de amostragem é reduzida pela metade e, em seguida, para
% valor final:
Fsfinal=8000; %esta será a frequência de amostragem final
showPlots = 1; %para mostrar os gráficos
%% Lê arquivo
[rx,Fs]=readwav('am_real.wav'); %sinal de valor real com estações AM
%em tempo discreto, está centrado em 2*pi/3 rad com BW=pi/2 rad
Flo=(710-1024/3)*1e3; %freq. (Hz) do "oscilador local"
D=floor(Fs/Fsfinal); %fator de decimação
%% Projetar três filtros, que operarão em Fs, Fs/2 e Fsfinal
%1) Filtrar para operar em Fs e eliminar a imagem de freq. negativa
Fcutoff1 = (Fs/2)/3; %o corte é menor que a largura de banda (BW) de todas as estações de rádio
Norder1=10; %ordem do primeiro filtro
[B1,A1]=butter(Norder1,Fcutoff1/(Fs/2)); %projetar IIR em Fs
%2) Filtro para operar em Fs/2
Fcutoff2 = 30e3; %o corte foi escolhido como 30 kHz
Norder2=10; %ordem do primeiro filtro
[B2,A2]=butter(Norder2,Fcutoff2/((Fs/2)/2)); %projetar IIR em Fs/2
%3) Filtro para operar em Fsfinal
Fcutoff3=1.5e3; %frequência de corte do filtro (BW<5 kHz para estações AM)
Norder3=12; %terceira ordem do filtro
[B3,A3]=butter(Norder3,Fcutoff3/(Fsfinal/2)); %Filtro IIR em Fsfinal

%Frequências: (Obs.: 670 é estrangeira e 690 tem uma música (boa!))
freqRF=[640 670 680 690 710 740 790 810]*1000; %Frequências de RF em Hz
%% Processar todas as estações AM: detecção de envoltória e filtragem passa-baixas
for i=1:length(freqRF)
    disp(['Processing AM at ', num2str(freqRF(i)/1000), ' kHz ...']);
    freqDSP=freqRF(i)-Flo; %levar em conta a frequência da portadora
    carrier = exp(-j*2*pi*(freqDSP/Fs)*[0:length(rx)-1]); %portadora
    r = rx.*carrier(:); %1) conversão descendente em frequência (downconversion)
    r = filtfilt(B1,A1,r); %2) filtrar para eliminar a imagem
    [r,h4]=resample(r,1,2,10); %3) para Fs/2, ordem do filtro=40
    r = filtfilt(B2,A2,r); %4) filtrar novamente para melhor desempenho
    [r,h5]=resample(r,Fsfinal,Fs/2,20); %5) para Fsfinal, ordem=2560
    m=abs(r); m=m-mean(m); %6) obter a magnitude (envoltória), subtrair DC
    m=filtfilt(B3,A3,m); %7) filtrar melhor a envoltória em Fsfinal
    %% Grava arquivo wav para reproduzir depois (usando, por exemplo, o Audacity)
    filename = strcat('AMreal_DemultiplexedFromFreq', ...
        num2str(freqRF(i)/1000), '.wav');
    maxAbs=ceil(max(abs(m))); %restringir a [-1,1[
    writewav(m/maxAbs,Fsfinal,filename,'16r');    
    if showPlots == 1
        clf, subplot(311) %o primeiro gráfico é o sinal multiplexado em Fs
        [psdIndB,f]=ak_psd(rx,Fs);
        plot(f/1e3,psdIndB);
        maxSpectrum = max(psdIndB)-5;
        grid, hold on, axis tight
       title(['PSDs of AM at ', num2str(freqRF(i)/1000), ' kHz: ' ...
       num2str(Flo/1e3) ' (carrier) + ' num2str(freqDSP/1e3) ' kHz']);
        h2=plot((freqDSP+[-Fcutoff3 -Fcutoff3 Fcutoff3 ...
        Fcutoff3])/1000, [-100 maxSpectrum maxSpectrum -100],'r--');
        subplot(312) %o segundo é o sinal filtrado e em DC
        [psdIndB,f]=ak_psd(r,Fsfinal);
        h=plot(f/1e3,psdIndB);
        hold on
        h2=plot(([-Fcutoff3 -Fcutoff3 Fcutoff3 Fcutoff3])/1000, ...
         [-100 maxSpectrum maxSpectrum -100],'r--');
        grid, axis tight
        subplot(313) %o terceiro gráfico é a envoltória do sinal em DC
        [psdIndB,f]=ak_psd(m,Fsfinal);
        h=plot(f/1e3,psdIndB); %espectro
        hold on
        h2=plot(([-Fcutoff3 -Fcutoff3 Fcutoff3 Fcutoff3])/1000, ...
            [-100 maxSpectrum maxSpectrum -100],'r--');
        grid, axis tight
    end
    disp('Paused. Press any key to continue...')    
    soundsc(m,Fsfinal); pause %reproduzir sinal demodulado
end
