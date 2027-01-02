%Este código trata do sinal complexo do USRP. Ele usa tanto real
%e partes imaginárias para obter a magnitude para detecção de envoltória.
rx=read_complex_binary('am_usrp710.dat'); %ler arquivo em formato binário
rx(1:20)=[]; %remover o transitório
Fs=256e3; %frequência de amostragem (Hz)
Foff=4.5e3; %frequência de corte do filtro (BW=5 kHz para estas estações AM)
D=16; %fator de decimação para obter 16 kHz
Fs2=Fs/D; %Fs2 = 16 kHz
Norder=100; B=fir1(Norder,Foff/(Fs/2)); %projetar filtro FIR
B2=fir1(Norder,Foff/(Fs2/2)); %projetar filtro FIR
Fc=710*1e3; %frequência da portadora
[spectrum,f]=ak_psd(rx,Fs);
maxSpectrum = max(spectrum)-2;
clf; h=plot(f,spectrum);
xlabel('f (Hz)')
ylabel('PSD (dBm/Hz)')
grid, hold on, axis tight
freqRF=[640 670 680 690 710 740 790 810]*1000; %690 tem alguma música!
%freqRF=[590:10:830]*1000; %all AM stations within signal spectrum
%% Detecção de envoltória e filtragem passa-baixas
for i=1:length(freqRF)
    disp(['Channel at ' num2str(freqRF(i)/1000) 'kHz']);
    freqDSP=freqRF(i)-Fc; %Frequência central do canal AM em banda base
    carrier=exp(-j*2*pi*(freqDSP/Fs)*[0:length(rx)-1]); %exponencial complexa
    h2=plot(freqDSP+[-Foff -Foff Foff Foff], ...
        [0 maxSpectrum maxSpectrum 0],'r--');
    rbb = rx.*carrier(:); %rbb é um sinal de valor complexo em banda base
    rbb = filter(B,1,rbb); %filtrar o sinal recebido usando Fs
    rbb=resample(rbb,1,D); %decimar para 16 kHz
    mx=abs(rbb); %processar apenas a magnitude de rbb    
    mx=filter(B2,1,mx); %filtragem adicional, usando Fs2 (decimado)
    mx(1:Norder)=[]; %remover o transitório dos filtros
    mx=mx-mean(mx); %subtrai a média
    if 0 %habilitar para gravar arquivos wav
        filename = strcat('AM_Freq', num2str(freqRF(i)/1000),'.wav');
        maxAbs=max(abs(mx))+eps; %restringir a [-1,1[.
        writewav(mx/maxAbs,Fs2,filename,'16r');
    end
    soundsc(mx,Fs2); %reproduzir sinal demodulado
    %wavplay(m2/maxAbs,Fs2,'sync'); %reprodução com bloqueio
    display('Press any key after sound stops...'); pause
end
title(['Playback of AM station at [',num2str(freqRF/1000), '] kHz']);