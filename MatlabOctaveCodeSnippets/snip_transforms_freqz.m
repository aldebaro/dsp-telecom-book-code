N1=5; %num. non-zero samples in the (aperiodic) pulse
x=[ones(1,N1) zeros(1,2)]; %signal x[n]
halfN=512; N=2*halfN; %half of the DFT dimension and N
Xk_fft=fft(x,N); %use N-point DFT to get halfN non-negative freqs.
Xk_fft=Xk_fft(1:halfN); %discard negative freqs.
wk=(0:halfN-1)*(2*pi/N); %non-negative freq. grid
subplot(211); plot(wk,20*log10(abs(Xk_fft))); %in dB
subplot(212); plot(wk,angle(Xk_fft)*180/pi); %in degrees

