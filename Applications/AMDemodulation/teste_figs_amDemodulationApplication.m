close all, clear all
[rx,Fs]=readwav('am_real.wav'); %sinal de valor real com estações AM
%em tempo discreto, está centrado em 2*pi/3 rad com BW=pi/2 rad
%% Gerar primeira figura
Foff=4.5e3; %frequência de corte do filtro (BW=5 kHz para estas estações AM)
Fc=(710-1024/3)*1e3; %freq. (Hz) na qual o sinal de RF foi centrado
[spectrum,f]=ak_psd(rx,Fs);
maxSpectrum = max(spectrum)+2;
%h=plot((Fc+f)/1000,spectrum);
h=plot(f/1000,spectrum);
grid, hold on,
freqRF=[640 670 680 690 710 740 790 810]; %em kHz;
for i=1:length(freqRF)
    %h2=plot(freqRF(i)-Fc/1e3+[-Foff -Foff Foff Foff]/1000, ...
    %    [-120 maxSpectrum maxSpectrum -120],'r--');
    indexOfInterest = find(f>=(1000*freqRF(i))-Fc,1,'first');
    %verticalLine=20:-10:spectrum(indexOfInterest);
    verticalLine=20:-10:-125;
    plot(f(indexOfInterest)/1000*ones(size(verticalLine)), ...
        verticalLine,'xr');
end
%title(['AM stations at [640 670 680 690 710 740 790 810] kHz']);
axis tight; myaxis=axis; myaxis(4)=myaxis(4)+10; axis(myaxis);
xlabel('f (kHz)'), ylabel('PSD (dBm/Hz)')
hold off

%writeEPS('spectrumAMRealStations','font12Only')

%% Gerar segunda figura
% valor final:
Fsfinal=8000; %esta será a frequência de amostragem final
%% Lê arquivo
Fc=(710-1024/3)*1e3; %freq. (Hz) na qual o sinal de RF foi centrado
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
%freqRF=[640 670 680 690 710 740 790 810]*1000; %RF frequencies in Hz
freqRF=[710]*1000; %Frequências de RF em Hz
%% Processar todas as estações AM: detecção de envoltória e filtragem passa-baixas
%for i=1:length(freqRF)
close all
figure1 = figure;
i=1;
disp(['Processing AM at ', num2str(freqRF(i)/1000), ' kHz ...']);
freqDSP=freqRF(i)-Fc; %levar em conta a frequência da portadora
carrier = exp(-j*2*pi*(freqDSP/Fs)*[0:length(rx)-1]); %portadora
r = rx.*carrier(:); %conversão descendente de frequência
subplot(211); [psdIndB,f]=ak_psd(r,Fs); plot(f/1e3,psdIndB);
ylabel('PSD (dBm/Hz)')
axis tight, grid, title('1) After frequency downconversion');
r = filtfilt(B1,A1,r); %filtro para eliminar a imagem
subplot(212); [psdIndB,f]=ak_psd(r,Fs); plot(f/1e3,psdIndB);
axis tight, grid, title('2) After first filter');
ylabel('PSD (dBm/Hz)')
[r,h4]=resample(r,1,2,10); %decimar para Fs/2
xlabel('f (kHz)');
annotation(figure1,'textarrow',[0.696428571428571 0.708928571428571],...
    [0.322809523809524 0.226190476190476],'TextEdgeColor','none',...
    'String',{'Peak at 261.3 kHz'});
%writeEPS('amRealDemodSteps12','font12Only')
%pause

clf
subplot(211); [psdIndB,f]=ak_psd(r,Fs/2); plot(f/1e3,psdIndB);
title('3) After resampling to use Fs/2=512 kHz');
axis tight, %grade
ylabel('PSD (dBm/Hz)')
r = filtfilt(B2,A2,r); %filtrar novamente para melhor desempenho
subplot(212); [psdIndB,f]=ak_psd(r,Fs/2); plot(f/1e3,psdIndB);
axis tight, title('4) After second filter'); %grade
[r,h5]=resample(r,Fsfinal,Fs/2,100); %agora decimar para Fsfinal
xlabel('f (kHz)'); ylabel('PSD (dBm/Hz)')
annotation(figure1,'textarrow',[0.223214285714285 0.144642857142857],...
    [0.768047619047623 0.647619047619048],'TextEdgeColor','none',...
    'String',{'Peak','at -250.7 kHz'});
%writeEPS('amRealDemodSteps34','font12Only')
%pause

clf
subplot(311); [psdIndB,f]=ak_psd(r,Fsfinal); plot(f/1e3,psdIndB);
axis tight, grid, title('5) After resampling to use Fsfinal=8 kHz');
ylabel('PSD (dBm/Hz)')
m=abs(r); %processar a magnitude (envoltória)
m=m-mean(m); %extrair DC
subplot(312); [psdIndB,f]=ak_psd(m,Fsfinal); plot(f/1e3,psdIndB);
axis tight, grid, title('6) After extracting envelope and its DC');
ylabel('PSD (dBm/Hz)')
hold on
h2=plot(([-Fcutoff3 -Fcutoff3 Fcutoff3 Fcutoff3])/1000, ...
    [-100 maxSpectrum maxSpectrum -100],'r--');
m=filtfilt(B3,A3,m); %filtrar a envoltória recebida em Fsfinal
subplot(313); [psdIndB,f]=ak_psd(m,Fsfinal); plot(f/1e3,psdIndB);
ylabel('PSD (dBm/Hz)')
hold on
h2=plot(([-Fcutoff3 -Fcutoff3 Fcutoff3 Fcutoff3])/1000, ...
    [-100 maxSpectrum maxSpectrum -100],'r--');
xlabel('f (kHz)');
axis tight, grid, title('7) After third filter');
%writeEPS('amRealDemodSteps567','font12Only')
%pause
