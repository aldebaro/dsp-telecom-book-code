%% Este script realiza a demodulação AM no sinal multiplexado (mux) do arquivo de entrada
[rx,Fs]=readwav('amMultiplexedSignals.wav'); %sinais AM multiplexados
showPlots = 1; %use 1 para mostrar gráficos ou 0 caso contrário
Foff=3.0e3; %frequência de corte do filtro (BW=5 kHz para estas estações AM)
D=20; %Fs é 256 kHz, mas um único canal AM pode usar Fs2=6400 Hz
Fs2=Fs/D; %Fs2 para o sinal de canal decimado
Norder=100; B=fir1(Norder,Foff/(Fs/2)); %projetar filtro FIR para Fs2
B2=fir1(Norder,Foff/(Fs2/2)); %projetar filtro FIR
Fc=600e3; %Frequência IF em Hz (deve corresponder à de Tx)
freqRF=[610 620 630 650]*1000; %RF de cada estação (deve corresponder a Tx)
%% Detecção de envoltória e filtragem passa-baixas
for i=1:length(freqRF)
    disp(['Channel at ' num2str(freqRF(i)/1000) 'kHz']);
    freqDSP=freqRF(i)-Fc; %Frequência central do canal AM em banda base
    carrier = cos(2*pi*(freqDSP/Fs)*[0:length(rx)-1]);
    rbb = rx.*carrier(:); %rbb é um sinal de valor complexo em banda base
    rbb = filter(B,1,rbb); %filtrar o sinal recebido usando B em Fs
    rbb=resample(rbb,1,D); %decimar para 16 kHz
    mx=abs(rbb); %processar apenas a magnitude de rbb
    mx=filter(B2,1,rbb); %filtrar o sinal recebido novamente usando B2 @ Fs2
    mx(1:Norder)=[]; %remover o transitório dos filtros
    mx=mx-mean(mx); %subtrai a média
    if 1 %habilitar para gravar arquivo wav
        filename = strcat('AM_DemultiplexedFromFreq' ...
            , num2str(freqRF(i)/1000), '.wav');
        maxAbs=max(abs(mx))+eps; %restringir a [-1,1[
        writewav(mx/maxAbs,Fs2,filename,'16r');
        %wavplay(mx/maxAbs,Fs2,'sync');%reprodução no Matlab com bloqueio
    end
    %habilitar para reproduzir o sinal demodulado:
    soundsc(mx,Fs2); disp('Press any key...'); pause 
    if showPlots == 1
        Nfft=8192; %Comprimento da FFT (para gráficos)
        [spectrum,f]=ak_psd(rx,Fs); %Estimação da PSD
        clf, subplot(211)
        h=plot(f/1e3,spectrum); %espectro original
        maxSpectrum = max(spectrum)-2;
        grid, hold on, axis tight, ylabel('PSD (dBm/Hz)')
        title('Multiplexed signal');
        h2=plot((freqDSP+[-Foff -Foff Foff Foff])/1000, [-60 ...
            maxSpectrum maxSpectrum -60],'r--');
        subplot(212)
        [spectrum,f]=ak_psd(rbb,Fs2); %Estimação da PSD
        h=plot(f/1e3,spectrum); %espectro original
        hold on
        h2=plot(([-Foff -Foff Foff Foff])/1000, [-60 maxSpectrum ...
            maxSpectrum -60],'r--');
        grid, axis tight, xlabel('f (kHz)'), ylabel('PSD (dBm/Hz)')
        title('Single channel');
        disp('Press any key...');
        pause
    end
end
