%% Book figure [sumOfCosinesPeriodogramMSS]: Periodogram and MS spectrum for a sum of sinusoids.
%  Both are in dB scale.
clear all, close all
snip_frequency_not_bin_cent_cos
subplot(211), makedatatip(h,round([k1;k2]+1))
xlabel('Tone index k')
ylabel('Sms[k]'), %then plot in dB scale:
axis([0 N-1 -50 50]), %title('MS Spectrum')
subplot(212), makedatatip(h2,round([k1;k2]+1))
xlabel('\Omega (rad)'), ylabel('S[k]')
%title('Periodogram');
axis([0 pi -40 40])
writeEPS('sumOfCosinesPeriodogramMSS')

%% Book figure [cosinePeriodograms]: Discrete-time PSD of $x[n]=10\cos((2\pi/8) n)$ in linear scale
%  estimated with periodograms.
clear all, close all
snip_frequency_periodogram %generate the signals
writeEPS('cosinePeriodograms','font12Only')

clear all, close all
snip_frequency_normalized_periodogram %execute script
%N=1024; A=10; x=A*cos(2*pi/64*(0:N-1));%generate cosine
%Fs=8000; %sampling frequency
%rectWindow=rectwin(N); %rectangular window
%df = Fs/N; %FFT bin width
%[P,f]=periodogram(x,rectWindow,N,Fs); %periodogram 
%Power=sum(P)*df %calculate again, to compare with Power
%% Book figure [cosinePeriodogramFs8000]: Periodogram of $x[n]=10\cos((2\pi/64) n)$ in dBW/Hz
%  estimated by periodogram.m with a $1024$-point FFT and assuming $\fs=8$ kHz.
clf, %redo figure
h=plot(f/1000,10*log10(P)); grid, makedatatip(h,17) %linear scale
xlabel('Frequency (kHz)'), ylabel('S(f) (dBW/Hz)'), %graph in Hz
writeEPS('cosinePeriodogramFs8000','font12Only')

%% Book figure [twocosinesPeriodogram]: Periodogram of two bin-centered sinusoids at 250 and 500 Hz,
%  calculated via MATLAB and its definition.
clear all, close all
snip_frequency_cosines_psd
writeEPS('twocosinesPeriodogram','font12Only')

%% Book figure [hamming_periodogram]: Periodograms of two bin-centered sinusoids at 250 and 500 Hz,
%  calculated with the rectangular and Hamming windows.
clear all, close all
N=128; n=(0:N-1)'; %number of samples and column vector
Fs=2000; %bandwidth in Hertz, equivalent to sampling frequency
dW=(2*pi)/N; %FFT bin width in radians, to define cosines
k1=N/4; k2=N/8; W1=k1*dW; W2=k2*dW;%define frequencies in radians
x=10*cos(W1*n) + 1*cos(W2*n); %create sum of bin-centered cosines
Sdef = (abs(fft(x)).^2)/(N*Fs); %periodogram via its definition
Sdef = [Sdef(1); 2*Sdef(2:N/2); Sdef(N/2+1)]; %convert to unilateral
[S,w] = periodogram(x,hamming(N),N,Fs); %using periodogram function
Power_freq=(Fs/N)*sum(S) %estimate power (watts) in frequency domain
Power_time=mean(x.^2) %estimate power (watts) in time domain
h=plot(w,10*log10(Sdef)); hold on
h2=plot(w,10*log10(S)); %Periodogram (dB scale)
ak_styleCurves([h h2]); grid on;
xlabel('f (Hz)'), ylabel('S(f) (dBW/Hz)')
%use w=W Fs to convert to f in Hz and show datatips (f=W*Fs/(2*pi))
f1=W1*Fs/(2*pi); f2=W2*Fs/(2*pi); %frequencies in Hz
datatip(h,f1,Sdef(k1)); datatip(h,f2,Sdef(k2));
df=Fs/N; %bin width in Hz
plot([f2 f1], [10*log10(0.5/df) 10*log10(50/df)], 'kd', 'MarkerFaceColor', 'k', 'MarkerSize', 9, 'Tag', 'AK_STYLED')
legend('Rectangular','Hamming','True values')
writeEPS('hamming_periodogram','font12Only')

%% Book figure [hamming_nonbincenter]: Periodograms of two non-bin-centered sinusoids at f1=507.8125
%  and f2=257.8125 Hz calculated with the rectangular and Hamming windows.
clear all, close all
N=128; n=(0:N-1)'; %number of samples and column vector
Fs=2000; %bandwidth in Hertz, equivalent to sampling frequency
dW=(2*pi)/N; %FFT bin width in radians, to define cosines
k1=N/4+0.5; k2=N/8+0.5; W1=k1*dW; W2=k2*dW;%define frequencies in radians
x=10*cos(W1*n) + 1*cos(W2*n); %create sum of bin-centered cosines
Sdef = (abs(fft(x)).^2)/(N*Fs); %periodogram via its definition
Sdef = [Sdef(1); 2*Sdef(2:N/2); Sdef(N/2+1)]; %convert to unilateral
[S,w] = periodogram(x,hamming(N),N,Fs); %using periodogram function
Power_freq=(Fs/N)*sum(S) %estimate power (watts) in frequency domain
Power_time=mean(x.^2) %estimate power (watts) in time domain
h=plot(w,10*log10(Sdef)); hold on
h2=plot(w,10*log10(S)); %Periodogram (dB scale)
ak_styleCurves([h h2]); grid on;
xlabel('f (Hz)'), ylabel('S(f) (dBW/Hz)')
%use w=W Fs to convert to f in Hz and show datatips (f=W*Fs/(2*pi))
%use w=W Fs to convert to f in Hz and show datatips (f=W*Fs/(2*pi))
f1=W1*Fs/(2*pi); f2=W2*Fs/(2*pi); %frequencies in Hz
datatip(h,f1,Sdef(floor(k1))); datatip(h,f2,Sdef(floor(k2)));
df=Fs/N; %bin width in Hz
plot([f2 f1], [10*log10(0.5/df) 10*log10(50/df)], 'kd', 'MarkerFaceColor', 'k', 'MarkerSize', 9, 'Tag', 'AK_STYLED')
legend('Rectangular','Hamming','True values')
writeEPS('hamming_nonbincenter','font12Only')

%% Book figure [cosineOnAWGN]: Periodograms of a cosine contaminated by AWGN at an SNR of $-3$ dB
%  with an FFT of $N=1024$ points (top plot) and 16384 (bottom). In this case the SNR cannot be
%  inferred directly from the noise level.
clear all, close all
randn('state',0); % reset seed for randn generator
N=1024; A=4; %# of samples and cosine amplitude of A Volts
Fs=8000; Ts=1/Fs; %sampling frequency (Hz) and period (s)
f0=915; %cosine frequency in Hz
noisePower=16; %noise power in Watts
noise=sqrt(noisePower)*randn(1,N);
t=0:Ts:(N-1)*Ts; %N time instants separated by Ts
x=A*cos(2*pi*f0*t) + noise;%generate cosine with AWGN
rectWindow=rectwin(N); %rectangular window
df = Fs/N; %FFT bin width
[P,f]=periodogram(x,rectWindow,N,Fs); %periodogram 
Power=sum(P)*df %calculate again, to compare with Power
subplot(211);
h=plot(f,10*log10(P)); makedatatip(h,[118; 400]) %linear scale
grid, 
axis([0 4000 -50 15])
%xlabel('f (Hz)'), 
ylabel('S(f) (dBW/Hz)'), %in Hz
title('1024-points FFT')
%% 
N=2*8192; A=4; %# of samples and cosine amplitude of A Volts
Fs=8000; Ts=1/Fs; %sampling frequency (Hz) and period (s)
f0=915; %cosine frequency in Hz
noisePower=16; %noise power in Watts
noise=sqrt(noisePower)*randn(1,N);
t=0:Ts:(N-1)*Ts; %N time instants separated by Ts
x=A*cos(2*pi*f0*t) + noise;%generate cosine with AWGN
rectWindow=rectwin(N); %rectangular window
df = Fs/N; %FFT bin width
[P,f]=periodogram(x,rectWindow,N,Fs); %periodogram 
Power=sum(P)*df %calculate again, to compare with Power
subplot(212);
h=plot(f,10*log10(P)); makedatatip(h,[2*(8*118-8+2)-1;2*3200+2]) %linear scale
grid, xlabel('f (Hz)'), ylabel('S(f) (dBW/Hz)'), %in Hz
axis([0 4000 -50 15])
title('16384-points FFT')
writeEPS('cosineOnAWGN','font12Only')

%% Spectrum of sum of cosines
%% Book figure [simplefreqcomponents]: Spectrum magnitude in volts (top) and phase in radians
%  (bottom) of the signal composed of two cosines, as indicated in Eq. simple_signal. The magnitude
%  of the component at 3500 Hz is relatively small and does not show up.
clf
Fs=8000; %sampling frequency (Hz)
Ts=1/Fs; %sampling interval (seconds)
N=14*Fs; %total number of desired samples (corresponding to 14 sec)
n=0:N-1; %generate discrete-time abscissa
t=n*Ts; %discretized continuous-time axis (sec.)
f0=1000; %cosine frequency (Hz)
x0=500*cos(2*pi*f0*t+0.3); %signal segment for first half
f1=3500; %cosine frequency (Hz)
x1=2*cos(2*pi*f1*t+pi); %signal segment for first half
x=x0+x1; %sum of 2 frequency components
ak_spectrum(x, Fs);
writeEPS('simplefreqcomponents','font12Only')

%% Spectrum now using dBm
%% Book figure [simplefreqcomponentsdBm]: Power spectrum in dBm (top) and phase in radians (bottom)
%  of the signal composed of two cosines, as indicated in Eq. simple_signal.
clf
[X, f] = ak_spectrum(x, Fs);
mag = abs(X);
phase = angle(X);
subplot(211)
%plot(f, 10*log10((mag.^2)/(2*1e-3))); %RMS power in dBm (1 Ohm)
plot(f, 10*log10((mag.^2)/2) + 30); %average sinusoidal power in dBm (1 Ohm)
ylabel('Power (dBm)');
subplot(212)
plot(f,phase); %plot graph
ylabel('Phase (rad)');
%myaxis=axis; axis([f(1),f(end),myaxis(3), myaxis(4)])
xlabel('Frequency (Hz)');
writeEPS('simplefreqcomponentsdBm','font12Only')

%% PSD and spectrogram
%% Book figure [newCosinesSpectrogram]: PSD (top) and spectrogram (bottom) of the signal composed of
%  two cosines, as indicated in Eq. simple_signal.
subplot(211), ak_psd(x, Fs, 'onesided'); %PSD for real-valued signals
xlabel('Frequency (Hz)'); ylabel('PSD (dBm / Hz)')
axis([0 Fs/2 -20 100])
subplot(212), ak_specgram(x, Fs), colorbar %spectrogram
writeEPS('newCosinesSpectrogram','font12Only')

%% Different components each half of the signal
%% Book figure [cosinesSpectrum]: Power spectrum (dBm) and phase spectrum (rad) of a signal formed
%  by concatenating two cosine waveforms with different frequencies, amplitudes, and phases.
clf
snip_frequency_cosine_spectogram
writeEPS('cosinesSpectrum','font12Only')

%% PSD and spectrogram
%% Book figure [cosinesSpectrogram]: PSD (top) and spectrogram (bottom) of a signal formed by
%  concatenating two cosine waveforms with different frequencies, amplitudes, and phases.
subplot(211), ak_psd(z, Fs, 'onesided'); %PSD for real-valued signals
xlabel('Frequency (Hz)'); ylabel('PSD (dBm / Hz)')
axis([0 Fs/2 -20 100])
subplot(212), ak_specgram(z, Fs), colorbar %spectrogram
writeEPS('cosinesSpectrogram','font12Only')