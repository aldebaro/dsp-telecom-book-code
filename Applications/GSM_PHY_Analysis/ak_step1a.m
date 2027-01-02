%Passo 1 - Ler o sinal e aplicar filtragem passa-baixas
global showPlots %mostrar gráficos se igual a 1
%Algumas constantes extras
SymbolRate = 270833.3333; %bauds
if 0
    %Obs: a largura de banda do sinal em Hz coincide com SymbolRate em GMSK
    %Portanto, considere que o espectro de interesse vai de -SymbolRate/2 até
    %SymbolRate/2, tal que:
    FilterBandWidth = SymbolRate/2; %frequência de corte do filtro
else
    FilterBandWidth = 100e3;
end
filterOrder=40; %ordem do filtro passa-baixas. Precisa ser um número par

%ler dados
[r_original, information] = ak_getGSMDataFromFile(fileNumber,folder);
SampleRate = information.sampleRate;
%ak_psd(r_original,2);
%disp(['Sample rate = ' num2str(SampleRate/1e3) ' kHz'])

if 0 %se quiser sintonizar outro canal GSM
    %pi = 500k as w0 = 400k
    w0=-0.6*pi;
    %w0=2*pi/5;
    %w0=800e3/(SampleRate/2)*pi;
    n=0:length(r_original)-1;
    r_original=r_original.*exp(-1j*w0*n');
end

%Usa um filtro passa-baixas para limpar o sinal
filt = fir1(filterOrder, FilterBandWidth/(SampleRate/2)); %normalizar pela frequência de Nyquist
r = conv(r_original,filt); %r tem length(r_original)+filterOrder amostras
r=r((filterOrder/2)+1:end); %compensar (eliminar) o atraso de grupo do filtro
r=r(1:length(r_original)); %agora: length(r)=length(r_original)

if showPlots == 1
    Nfft = 512; %núm. de pontos da FFT
    Hfilt=fftshift(fft(filt,Nfft));
    Hfilt = 20*log10(abs(Hfilt));
    %Hfilt = Hfilt + 10; %max(Hpsd.Data) + 1; %to visualize
    subplot(211)
    Pr=pwelch(r_original, Nfft+1, 0, Nfft, SampleRate);
    Pr=fftshift(Pr);
    DeltaF = SampleRate/Nfft;
    f=(-SampleRate/2:DeltaF:SampleRate/2-DeltaF)/1000;
    plot(f, Hfilt, 'k');
    hold on
    plot(f,10*log10(Pr));
    hold off
    axis([-250 250 -80 20])
    ylabel('dB / Hz');
    title('PSD of original complex envelope and filter response');
    
    subplot(212)
    Pr=pwelch(r, Nfft+1, 0, Nfft, SampleRate);
    Pr=fftshift(Pr);
    plot(f,10*log10(Pr));
    %ak_psd(r,SampleRate);
    %axis([-250 250 -80 20])
    title('PSD of filtered complex envelope');
    ylabel('dB / Hz');
    xlabel('Frequency (kHz)');
end
