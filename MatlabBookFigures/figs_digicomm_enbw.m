Fs = 1000; %sampling frequency in Hz
fc = 50; %filter cutoff frequency in Hz
[B,A]=butter(4,fc/(Fs/2)); %4-th order Butterworth filter
N=100; %number of samples in impulse response hn
hn = impz(B,A,100); %impulse response
Hf = fftshift(fft(hn)); %sampled DTFT
equivalentBW = enbw(hn,Fs); %estimate equivalent noise bandwidth
%code to plot the figure continues from here...
freq = -(Fs/2):Fs/N:Fs/2-(Fs/N);
HfdB = 20*log10(abs(Hf));
maxHfMagnitude = max(HfdB);
thresholdPlot = 160; %dB
minHfMagnitude = max(maxHfMagnitude-thresholdPlot,min(HfdB));
%% Plot
%% Book figure [digi_comm_enbw]: Double-sided DTFT magnitude in dB of a fourth-order Butterworth
%  filter with cutoff frequency of 50 Hz and the equivalent ideal filter. The plot title reports the
%  double-sided ENBW returned by Matlab's enbw ($102.4$ Hz, twice the one-sided ENBW of $51.2$ Hz in
%  Eq. enbw); note that the dashed reference lines in Listing figs_digicomm_enbw are drawn at $\pm
%  102.4$ Hz using that double-sided value, whereas the ideal lowpass rectangle of equal noise power
%  spans $[-ENBW, +ENBW] = [-51.2, +51.2]$ Hz.
clf
s1 = ak_plotStyle(1);
s3 = ak_plotStyle(3);
plot(freq,HfdB, s1.args{:}); xlabel('f (Hz)'); ylabel('dB');
hold on;
plot([-equivalentBW -equivalentBW],[minHfMagnitude maxHfMagnitude],'--', ...
    [equivalentBW equivalentBW],[minHfMagnitude maxHfMagnitude],'--', ...
    'Color', s3.color, 'LineWidth', 2.0, 'Tag', 'AK_STYLED');
plot([-equivalentBW equivalentBW],[maxHfMagnitude maxHfMagnitude],'--', ...
    'Color', s3.color, 'LineWidth', 2.0, 'Tag', 'AK_STYLED');
grid on;
axis([-Fs/2 Fs/2 minHfMagnitude maxHfMagnitude+1])
title(['ENBW = ' num2str(equivalentBW) ' Hz'])
legend('Actual filter','Equivalent')
writeEPS('digi_comm_enbw');