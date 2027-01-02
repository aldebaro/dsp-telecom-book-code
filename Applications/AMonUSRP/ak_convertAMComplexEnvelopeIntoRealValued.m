%% Converte um arquivo com envoltória complexa obtida com um USRP em
%% um sinal de valor real convertido para cima (upconverted) para pi/2 radianos.
close all, clear *
wc=2*pi/3; %frequência a ser usada na conversão ascendente
rc=read_complex_binary('am_usrp710.dat'); %ler arquivo em formato binário
rc(1:20)=[]; %remover o transitório
Fs=256000; %frequência de amostragem original
%% Aumenta a taxa de amostragem em 4
U=4; %fator de upsampling
rc_up=resample(rc,U,1,30); %use FIR de ordem 30
[B,A]=butter(10,0.17); %projetar filtro para eliminar imagens
%freqz(B,A); %verificar filtro
rc_up = filtfilt(B,A,rc_up); %filtragem de fase linear usando IIR
%% Conversão ascendente de frequência (exigiu aumento da taxa de amostragem)
N=length(rc_up);
carrier=transpose(exp(1j*wc*(0:N-1))); %centralizar o sinal em wc rad
rc2=rc_up.*carrier; %conversão ascendente (upconversion)
%% Torna-o de valor real
rr = real(rc2);
rr = sqrt(2)*rr; %corrigir amplitude (potência)
%% Salvar em um arquivo wav
Fs2=U*Fs; %Note que Fs2=floor(Fs*length(rr)/length(rc));
maxAbs=ceil(max(abs(rr))); %restringir a [-1,1[.
writewav(rr/maxAbs,Fs2,'am_real.wav','16r'); %gravar com 16 bits/amostra

if 1 %mostrar gráficos
    Nfft=8192;
    Pc=pwelch(rc,hamming(Nfft),Nfft/2,Nfft,Fs,'twosided'); %PSD 
    Pr=pwelch(rr,hamming(Nfft),Nfft/2,Nfft,Fs2,'twosided'); %PSD
    df=Fs/Nfft; f=-Fs/2:df:Fs/2-df; %criar eixo de frequência (abscissa)
    df2=Fs2/Nfft; f2=-Fs2/2:df2:Fs2/2-df2; %criar eixo de abscissas
    clf, subplot(311)
    h=plot(f/1e3+710,fftshift(10*log10(Pc))); %espectro original
    grid, axis tight
    makedatatip(h,find(f==0,1))
    title('Original complex signal: two-sided PSD')
    subplot(313)
    h=plot(f2/1e3,fftshift(10*log10(Pr))); %espectro original
    grid, axis tight
    makedatatip(h,find(abs(f2-128)<df2,1))
    title('Processed real signal: two-sided PSD')
    subplot(312)
    Pr2=pwelch(rr,hamming(Nfft),Nfft/2,Nfft,Fs2); %Estimação da PSD
    df2=Fs2/Nfft; f2=0:df2:Fs2/2; %criar eixo de frequência (abscissa)
    h=plot(f2/1e3,10*log10(Pr2)); %espectro original
    grid, axis tight
    title('Processed real signal: one-sided PSD')
    figure(2)
    plot(linspace(0,1,length(Pc)),fftshift(10*log10(Pc)));
    hold on
    h=plot(linspace(0,1,length(Pr2)),10*log10(Pr2),'r'); 
    title('comparison of subplots 1 and 2 of figure 1');
end