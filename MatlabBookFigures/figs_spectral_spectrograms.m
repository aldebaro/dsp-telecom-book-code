%% Book figure [widebandSpectrogram]: Example of wideband spectrogram of a speech signal.
close all
[s,Fs]=readwav('WeWereAway.wav'); %read wav file
Nfft = 1024; %number of FFT points

isBW = strcmp(getenv('AK_BW_FIGURES'), '1');

%% Fig 1
M=64; %window length
specgram(s,Nfft,Fs,hann(M),round(3/4*M));
if isBW, colormap(flipud(gray(256))); end
colorbar
title('Wideband spectrogram')
writeEPS('widebandSpectrogram','font12Only')

%% Fig 2
%% Book figure [narrowbandSpectrogram]: Example of narrowband spectrogram of a speech signal.
M=256;specgram(s,Nfft,Fs,hann(M),round(3/4*M));
if isBW, colormap(flipud(gray(256))); end
colorbar
title('Narrowband spectrogram')
writeEPS('narrowbandSpectrogram','font12Only')

%% Fig 3
%% Book figure [formantsAndSpectrogram]: Spectrogram and tracks of the first four formant
%  frequencies estimated via LPC for a speech sentence ``We were away''.
s = s - mean(s(:)); %extract any eventual DC level
N = length(s); %number of samples in signal
frame_duration = 160; %frame duration
step = 80; %number of samples the window is shifted
order = 10 %LPC order
numFormants = 4 %desired number of formants
%calculate the number of frames in signal
numFrames = floor((N-frame_duration) / step ) + 1
window = hamming(frame_duration); %window for LPC analysis
formants = zeros(numFrames,numFormants); %pre-allocate
for i=1:numFrames %go over all frames
    startSample=1+(i-1)*step; %first sample of frame
    endSample=startSample + frame_duration - 1; %frame end
    x = s(startSample:endSample); %extract frame samples
    x = x.* window; %windowing
    a = aryule(x,order); %LPC analysis
    poles = roots(a); %Roots of filter 1/A(z)
    freqsInRads = atan2(imag(poles),real(poles)); %angles
    freqsHz = round(sort(freqsInRads*Fs/(2*pi)))'; %in Hz
    frequencies=freqsHz(freqsHz>5); %keeps only > 5 Hz
    formants(i,:) = frequencies(1:numFormants); %formants
end
window = blackman(64); %window for the spectrogram
specgram(s,Nfft,Fs,window,round(3/4*length(window)));
if isBW, colormap(flipud(gray(256))); end
ylabel('Frequency (Hz)'); xlabel('Time (sec)'); hold on;
t = linspace(0, N / Fs, numFrames); %abscissa
for i=1:numFormants %plot the formants
    if isBW
        % Subsample text labels in B&W so white pill halos stay crisp and never overlap
        idxLabel = 1:4:numFrames;
        plot(t, formants(:,i), '-', 'Color', [1 1 1], 'LineWidth', 1.8, 'Tag', 'AK_STYLED');
        plot(t, formants(:,i), '-', 'Color', [0 0 0], 'LineWidth', 0.8, 'Tag', 'AK_STYLED');
        text(t(idxLabel), formants(idxLabel,i), num2str(i), 'Color', 'k', ...
            'FontSize', 8, 'FontWeight', 'bold', 'BackgroundColor', 'w', ...
            'Margin', 0.1, 'HorizontalAlignment', 'center');
    else
        text(t,formants(:,i),num2str(i),'color','blue')
    end
end
writeEPS('formantsAndSpectrogram','font12Only')