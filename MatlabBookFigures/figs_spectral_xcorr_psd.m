%% Figura do livro [awgn_continuous_discrete]: PSD $S_x(f)$ do ruído branco em tempo contínuo com
%  $\no/2=3$ W/Hz (superior) e sua contraparte em tempo discreto $S_x(e^{j \dw})$ obtida com $\fs=200$
%  Hz (inferior).
clf
N=4;
N0over2 = 3; %densidade espectral de potência do ruído branco W/Hz
subplot(211)
plot([-400,400],N0over2*ones(1,2))
ak_add3dots
xlabel('f (Hz)'); ylabel('S_x(f)  (W/Hz)');
subplot(212)
Fs = 200; %frequência de amostragem (Hz)
power_x = N0over2 * Fs; %potência do ruído em Watts
w=linspace(0,2*pi,N);
plot(w,power_x*ones(1,N))
myaxis = axis; myaxis(1)=0; myaxis(2)=2*pi; axis(myaxis);
xlabel('\Omega (rad)'); ylabel('S_x(e^{j \Omega})');
writeEPS('awgn_continuous_discrete')

%% Figura do livro [periodogram]: Periodogramas de ruído branco com potência igual a 600 W estimados com
%  $N=300$ (superior) e $N=3000$ (inferior) amostras.
clf
subplot(211)
randn('state',0); % reiniciar a semente para o gerador randn
snip_frequency_noise_PSD
%hold on; h=plot(w,Sx_th,'r:','lineWidth',3); %plotar a PSD teórica
%myaxis = axis; myaxis(1)=0; myaxis(2)=2*pi; axis(myaxis);
legend('Periodogram','Theoretical')
%makedatatip(h,10);
datatip(h,0.994,600)
%xlabel('\Omega (rad)');
ylabel('S(e^{j \Omega})');
title('Estimated with N = 300 samples')
%aumentar N
%axis tight
myaxis = axis; myaxis(1)=0; myaxis(2)=2*pi; axis(myaxis);
subplot(212)
randn('state',0)
N = 3000; % número de amostras e tamanho da FFT
power_x = 600; %potência de ruído desejada em Watts
Fs = 1; %frequência de amostragem = BW = 1
x=sqrt(power_x) * randn(1,N); %Ruído branco gaussiano
actualPower = mean(x.^2) %a potência realmente obtida 
[Sk,F]=periodogram(x,[],[],Fs,'twosided'); %periodograma 
s1 = ak_plotStyle(1);
s3 = ak_plotStyle(3);
subplot(212), plot(2*pi*F,Sk,'Color',s1.color,'LineWidth',1.0,'Tag','AK_STYLED'); %plotar periodograma
Sx_th=power_x*ones(1,length(F)); %PSD teórica
hold on; h = plot(2*pi*F,Sx_th,'--','Color',s3.color,'LineWidth',2.4,'Tag','AK_STYLED');
%myaxis = axis; myaxis(1)=0; myaxis(2)=2*pi; axis(myaxis);
%legend('Periodogram','theoretical')
mean(Sk) %neste caso, coincide com actualPower
disp(['Periodogram standard deviation=' num2str(std(Sk))])
xlabel('\Omega (rad)'); ylabel('S(e^{j \Omega})');
title('Estimated with N = 3000 samples')
%makedatatip(h,30);
datatip(h,0.994,600)
%axis tight
myaxis = axis; myaxis(1)=0; myaxis(2)=2*pi; axis(myaxis);
writeEPS('periodogram','font12Only')

%% Figura do livro [welch_awgn_3000]: PSD de ruído branco $x[n]$ com potência igual a 600 W estimada por
%  Método de Welch com $M=32$ (acima) e $M=256$ (abaixo) amostras por segmento.
clf
%a)
snip_frequency_pwelch  %estimativas para PSD M=32 amostras
s1 = ak_plotStyle(1);
s3 = ak_plotStyle(3);
subplot(211)
plot(2*pi*F,Sk, s1.args{:}) %o periodograma escalado é a PSD em tempo discreto
hold on, plot(2*pi*F,power_x*ones(1,length(F)),'--','Color',s3.color,'LineWidth',2.2,'Tag','AK_STYLED') %Valor teórico da PSD
grid on;
myaxis = axis; myaxis(1)=0; myaxis(2)=2*pi; myaxis(3)=0;
axis(myaxis);
ylabel('S(e^{j \Omega})');
title('Welch with periodograms of M = 32 samples')
legend('PSD via periodogram averaging','Theoretical PSD value','Location','SouthWest')
%b)
Nfft = 256; %comprimento do segmento M e também dimensão da FFT
Sx_th=power_x*ones(1,N); %Expressão teórica da PSD
[Sk,F]=pwelch(x,hamming(Nfft),Nfft/2,Nfft,Fs,'twosided');
disp(['Periodogram standard deviation=' num2str(std(Sk))])
subplot(212)
plot(2*pi*F,Sk, s1.args{:}); hold on %PSD em tempo discreto é o periodograma escalonado por 2*pi
plot(2*pi*F,power_x*ones(1,length(F)),'--','Color',s3.color,'LineWidth',2.2,'Tag','AK_STYLED')
grid on;
myaxis = axis; myaxis(1)=0; myaxis(2)=2*pi; myaxis(3)=0;
axis(myaxis);
xlabel('\Omega (rad)'); ylabel('S(e^{j \Omega})');
title('Welch with periodograms of M = 256 samples')
writeEPS('welch_awgn_3000')

%% Figura do livro [periodogram_of_pulse]: PSD de ruído branco filtrado $x[n]$ estimada por Welch
%  método.
clf
snip_frequency_filtered_noise_PSD
myaxis = axis; myaxis(1)=0; myaxis(2)=2*pi; myaxis(3)=0;
axis(myaxis);
xlabel('\Omega (rad)'); ylabel('S_y(e^{j \Omega})');
legend('PSD via Welch','Theoretical')
writeEPS('periodogram_of_pulse')

%% Figura do livro [psd_of_pulse_via_xcorr]: PSD de ruído branco filtrado $x[n]$ estimada via
%  autocorrelação.
clf
snip_frequency_PSD_using_xcorr
N = 3000; %número total de amostras do sinal
L = 4; %número de amostras não nulas de h[n]
power_x = 600; %potência do ruído em Watts
x=sqrt(power_x) * randn(1,N); %Ruído branco gaussiano
h=ones(1,L); %pulso formatador com forma de onda quadrada
y=conv(h,x); %filtrar o sinal x com o filtro
H=fft(h,4*N); %DTFT (amostrada) da resposta ao impulso
Sy_th=power_x*abs(H).^2; %Expressão teórica da PSD
M=256; %número máximo de defasagens (lags)
[Ry,lags]=xcorr(y,M,'biased'); %estimando a autocorrelação
Sy_corr=abs(fft(Ry)); %obter a magnitude da DTFT (amostrada)
if 0 %não há necessidade de estimação da DFT
    Nfft = 256; %comprimento do segmento M e também dimensão da FFT
    Fs = 1; %frequência de amostragem = 1 pois é uma PSD em tempo discreto
    Sy_dft=pwelch(y,hamming(Nfft),Nfft/2,Nfft,Fs,'twosided');
end
%plotar:
%w=linspace(0,2*pi,length(Sy_dft)); %create abscissa
w=linspace(0,2*pi,length(Sy_corr));
s1 = ak_plotStyle(1);
s2 = ak_plotStyle(2);
plot(w,Sy_corr, s1.args{:}); hold on
myaxis = axis; myaxis(1)=0; myaxis(2)=2*pi; myaxis(3)=0;
axis(myaxis);
xlabel('\Omega (rad)'); ylabel('S_x(e^{j \Omega}) (W/rad)');
w2=linspace(0,2*pi,length(H));
plot(w2,Sy_th,'--','Color',s2.color,'LineWidth',2.0,'Tag','AK_STYLED')
grid on;
legend('PSD via xcorr','theoretical')
writeEPS('psd_of_pulse_via_xcorr')
