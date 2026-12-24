function snip_frequency_testHannDTFT
N=9; %number of window samples
[dtftHann,w]=freqz(hann(N)); %get values of the DTFT as reference
dtftHann2=0.5*rectWinDTFT(w,N)- 0.25*rectWinDTFT(w+(2*pi/(N-1)),N)...
    -0.25*rectWinDTFT(w-(2*pi/(N-1)),N); %DTFT using expression
plot(w,real(dtftHann-dtftHann2),w,imag(dtftHann-dtftHann2)) %error
end
function D=rectWinDTFT(w,N) %get DTFT of rectangular window
s = sin(0.5*w);
D = sin(0.5*N*w)./s.*exp(-1j*0.5*w*(N-1));
idx = abs(s) < 1e-12; %avoid 0/0 = NaN at integer multiples of 2*pi
D(idx) = N.*cos(0.5*N*w(idx))./cos(0.5*w(idx)).*exp(-1j*0.5*w(idx)*(N-1));
end
