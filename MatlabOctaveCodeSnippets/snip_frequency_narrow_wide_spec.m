[s,Fs,wmode,fidx]=readwav('WeWereAway.wav','r'); %ler arquivo wav
numbits = fidx(7); % núm. de bits por amostra (deve ser 16)
Nfft = 1024; %número de pontos da FFT
figure(1), M=64; %comprimento da janela em amostras para banda larga
specgram(s,Nfft,Fs,hann(M),round(3/4*M)); colorbar
figure(2), M=256; %comprimento da janela em amostras para banda estreita
specgram(s,Nfft,Fs,hann(M),round(3/4*M)); colorbar

