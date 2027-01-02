x=[1 2 3 4]; h=[.9 .8]; %sinais a serem convoluídos
shouldMakeEquivalent=0 %em geral, conv. linear e circular diferem
if shouldMakeEquivalent==1
    N=length(x)+length(h)-1; %para forçar que a linear e a circular coincidam
else
    N=max(length(x),length(h)); %necessário para o preenchimento com zeros (zero-padding) da FFT
end
linearConv=conv(x,h) %convolução linear
circularConv=ifft(fft(x,N).*fft(h,N)) %convolução circular, N=4
%circularConv=cconv(x,h,N) %note that Matlab has the cconv function

