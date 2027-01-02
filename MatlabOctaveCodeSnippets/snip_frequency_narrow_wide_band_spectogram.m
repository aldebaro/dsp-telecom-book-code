[s,Fs,numbits]=readwav('WeWereAway.wav'); %ler arquivo wav
Nfft = 1024; %número de pontos da FFT
M=64; %comprimento da janela
specgram(s,Nfft,Fs,hann(M),round(3/4*M)); colorbar, pause
M=256;specgram(s,Nfft,Fs,hann(M),round(3/4*M));colorbar

