function snip_frequency_testHannDTFT
N=9; %número de amostras da janela
[dtftHann,w]=freqz(hann(N)); %obter valores da DTFT como referência
dtftHann2=0.5*rectWinDTFT(w,N)- 0.25*rectWinDTFT(w+(2*pi/(N-1)),N)...
    -0.25*rectWinDTFT(w-(2*pi/(N-1)),N); %DTFT usando expressão
plot(w,real(dtftHann-dtftHann2),w,imag(dtftHann-dtftHann2)) %erro
end
function D=rectWinDTFT(w,N) %obter a DTFT da janela retangular
s = sin(0.5*w);
D = sin(0.5*N*w)./s.*exp(-1j*0.5*w*(N-1));
idx = abs(s) < 1e-12; %evitar 0/0 = NaN em múltiplos inteiros de 2*pi
D(idx) = N.*cos(0.5*N*w(idx))./cos(0.5*w(idx)).*exp(-1j*0.5*w(idx)*(N-1));
end
