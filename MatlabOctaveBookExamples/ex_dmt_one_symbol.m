%Transmite um único símbolo DMT com o canal relaxado
N=4 %número de pontos da FFT
h=[0.6 1.2 0.3] %resposta ao impulso do canal
Hk = fft(h,N) %encontrar a resposta em freq. do canal nas frequências dos tons
Gk = 1 ./ Hk %equalizador em frequência (FEQ): assume uma estimativa perfeita
Xk=[-1 -1-1j 3 -1+1j] %Símbolo DMT, informação transmitida
xn=ifft(Xk)*sqrt(N)  %adotar FFT ortonormal (aplica-se Parseval)
xp=[xn(N-1) xn(N) xn]  %adicionar prefixo cíclico com Lcp=2 amostras
r=conv(xp,h) %transmitir pelo canal via convolução linear
yn=r(3:6)    %remover o prefixo cíclico
Yk=fft(yn)/sqrt(N)  %uma FFT ortonormal foi adotada
Zk = Yk .* Gk  %símbolos estimados, após FEQ, comparar com Xk
