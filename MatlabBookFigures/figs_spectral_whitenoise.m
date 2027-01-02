clf
power=8; %Watts
N=10000; %número de amostras
x=sqrt(power)*randn(1,N);
Fs=40;

maxLag=100;
[R,l]=xcorr(x,x,maxLag,'biased');
stem(l,R); xlabel('lag l'); ylabel('autocorrelation R[l]');
writeEPS('autocorrelationWhiteNoise');

%[Pxx,f] = pwelch(x,window,noverlap,f,fs)
subplot(211); pwelch(x,[],[],[],Fs);
ylabel('PSD (dB/Hz)')  
title('')
subplot(212); pwelch(x); title('')
ylabel('PSD (dB/rad)')
writeEPS('psdsWhiteNoise');

%% Figura do livro [arSpectrumMatched]: PSDs estimadas a partir de uma realização $y[n]$ de um autorregressivo
%  processo. O modelo adotado para a estimação baseada em AR corresponde ao usado para gerar $y[n]$.
close all, clear all
%% gerar um H(z) - caso 1 - modelo AR (IIR)
snip_frequency_PSD_estimation
hLines = flipud(findobj(gca, 'Type', 'line'));
ak_styleCurves(hLines); grid on;
legend1 = legend('Welch''s','theoretical','AR estimate')
set(legend1,'Position',[0.1515 0.7456 0.2321 0.1444]);
xlabel('f (Hz)'); ylabel('PSDs (dB/Hz)')
%writeEPS('arSpectrumMatched','font12Only');
writeEPS('arSpectrumMatched');

%% gerar um H(z) - caso 2 - modelo MA (FIR)
%% Figura do livro [arSpectrumUnmatched]: PSDs estimadas a partir de uma realização $y[n]$ de uma média móvel
%  processo que não corresponde ao modelo adotado para a estimação baseada em AR.
clf, clear all
f=[0 0.25 0.3 0.55 0.6 0.85 0.9 1]; %frequências
Amp=[1 1 0 0 1 1 0 0]; %amplitudes
M=10; %ordem do filtro
Bsystem=firls(M,f,Amp); %projetar FIR com algoritmo LS
Asystem = 1; %o filtro FIR tem denominador igual a 1
h=Bsystem; %resposta ao impulso de um FIR coincide com B(z)
%Eh=sum(Bsystem.^2); %Normalize filter: new impulse response...
%Bsystem=Bsystem/sqrt(Eh); %should have energy Eh=1
%Eh=sum(Bsystem.^2); %new impulse response energy (equals 1)

%% gerar x[n] e y[n]
Fs=8000; %frequência de amostragem
Py_desired = 3; %potência em Watts para o sinal aleatório y[n]
S=10000; %número de amostras para y[n]
Eh=sum(h.^2); %energia da resposta ao impulso do sistema
Px=Py_desired/Eh; %potência de entrada para atingir Py_desired
x=sqrt(Px)*randn(1,S); %gaussiano branco com potência Px Watts
y=filter(Bsystem,Asystem,x); %por fim, gerar y[n]
Py=mean(y.^2); %obter a potência, para verificar se está próxima de Py_desired
disp(['Power (Watts): simulated=' num2str(Py) ...
    ', desired=' num2str(Py_desired)])
%% Análise LPC para estimar a PSD de y[n]
P=20;%não sabemos a ordem correta de A(z). Use um valor alto
[A,Perror]=aryule(y,P); %use Yule-Walker para estimar H(z)
N0over2 = Perror/Fs; %valor para a PSD bilateral Sx(w)
N0=2*N0over2; %supor uma PSD unilateral Sy(w)=N0/|A(z)|^2
Nfft=1024; %número de pontos da FFT para todos os espectros
[Hw,f]=freqz(1,A,Nfft,Fs); %resposta em frequência H(w)
Sy=N0.*(abs(Hw).^2); %PSD estimada via modelagem AR
[Py,f2]=pwelch(y,hamming(Nfft),[],Nfft,Fs); %De Welch
[Hsystem,f3]=freqz(Bsystem,Asystem,Nfft,Fs); %DTFT
Sy_theoretical=(Px/(Fs/2)).*(abs(Hsystem).^2);%teórico
h = plot(f2,10*log10(Py),f3,10*log10(Sy_theoretical),...
    f,10*log10(Sy));
ak_styleCurves(h); grid on;
legend1 = legend('Welch''s','theoretical','AR estimate')
set(legend1,'Position',[0.1461 0.1384 0.2571 0.1587]);
xlabel('f (Hz)'); ylabel('PSDs (dB/Hz)')
%writeEPS('arSpectrumUnmatched','font12Only');
writeEPS('arSpectrumUnmatched');

%% O preenchimento com zeros (zero-padding) não atenua o vazamento
clf
N=256; %número de amostras disponíveis de x1 e x2
n=0:N-1; %abscissa
kweak=32; %Bin da FFT onde o cosseno fraco está localizado
kstrong1=38; %Bin da FFT para o cosseno forte em x1
weakSigal = 1*cos((2*pi*kweak/N)*n+pi/3); %parcela comum
x1=100*cos((2*pi*kstrong1/N)*n+pi/4) + weakSigal; %x1[n]
kstrong2=37.5; %localização para cosseno forte em x2
x2=100*cos((2*pi*kstrong2/N)*n+pi/4) + weakSigal; %x2[n]
%x=x2.*hamming(N)'; %perform windowing
x=x2.*kaiser(N,7.85)'; %realiza o janelamento
factor=max(abs(fft(x))); %fator de normalização
subplot(211)
w=-pi:2*pi/N:pi-2*pi/N;
plot(w,fftshift(20*log10(abs(fft(x)/factor))));
axis([-pi pi -100 0])
w=-pi:2*pi/(8*N):pi-2*pi/(8*N);
ylabel('|Y(e^{j \Omega})| (dB)');
subplot(212)
plot(w,fftshift(20*log10(abs(fft(x,8*N)/factor))));
axis([-pi pi -100 0])
xlabel('\Omega (radians)');
ylabel('|Z(e^{j \Omega})| (dB)');
writeEPS('zeroPaddingAndLeakage','font12Only');



clf
subplot(211)
w=-pi:2*pi/N:pi-2*pi/N;
plot(w,fftshift(20*log10(abs(fft(x)/factor))));
axis([-pi pi -100 0])
w=-pi:2*pi/(8*N):pi-2*pi/(8*N);
ylabel('|Y(e^{j \Omega})| (dB)')
title('Window of 256 samples');


%% O preenchimento com zeros (zero-padding) não melhora, mas aumentar o número de amostras melhora
%% resolução
N=256; %número de amostras disponíveis de x1 e x2
%Simula o efeito de manter a mesma taxa de amostragem, mas
%aumentando o número de amostras disponíveis para análise
w_weak=32*2*pi/N; %frequência em rad
w_strong2=37.5*2*pi/N; %frequência em rad
%a partir de agora, use um N maior
factor=8;
N=N*factor;
n=0:N-1; %abscissa
newFFTresolution = 2*pi/N;
kweak=w_weak/newFFTresolution; %Bin da FFT onde o cosseno fraco está localizado agora
kstrong2=w_strong2/newFFTresolution; %novo bin da FFT para o cosseno forte em x2
weakSigal = 1*cos(w_weak*n+pi/3); %parcela comum
x2=100*cos(w_strong2*n+pi/4) + weakSigal; %x2[n]
%x=x2.*hamming(N)'; %perform windowing
x=x2.*kaiser(N,7.85)'; %realiza o janelamento
factor=max(abs(fft(x))); %fator de normalização
subplot(212)
w=-pi:2*pi/N:pi-2*pi/N;
plot(w,fftshift(20*log10(abs(fft(x)/factor))));
axis([-pi pi -100 0])
w=-pi:2*pi/(8*N):pi-2*pi/(8*N);
ylabel('|Y(e^{j \Omega})| (dB)');
title('Window of 2048 samples');
xlabel('\Omega (radians)');
writeEPS('moreSamplesForLessLeakage','font12Only');