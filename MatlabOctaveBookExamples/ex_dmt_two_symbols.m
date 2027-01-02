%transmitir dois símbolos DMT (o primeiro com o canal relaxado)
N=4 %número de pontos da FFT
h=[0.2 0.3 0.9] %resposta ao impulso do canal
D=length(h)-1; %dispersão do canal
L=D; %comprimento do prefixo cíclico (valor mínimo recomendado)
Hk = fft(h,N) %resposta em freq. do canal
Gk = 1 ./ Hk %equalizador em frequência (FEQ): estimativa perfeita
ch_memory = zeros(1,D);  %memória inicial do canal zerada
%Transmite o 1º símbolo DMT
Xk=[-1 -1-j 3 -1+j] %Símbolo DMT, informação transmitida
xn=ifft(Xk)*sqrt(N)  %adotar FFT ortonormal
xp=[xn(N-L+1:end) xn]  %adicionar prefixo cíclico com L amostras
[r,ch_memory]=filter(h,1,xp,ch_memory)%atualizar mem. do canal
yn=r(L+1:end)    %remover o CP
Yk=fft(yn)/sqrt(N)  %uma FFT ortonormal foi adotada
Zk = Yk .* Gk  %símbolos estimados, após FEQ
ErrorInSymbols1 = Xk-Zk %verificar se os símbolos foram recuperados
%Transmite o 2º símbolo DMT
Xk=[3 2-j 7 2+j] %informação a ser transmitida no 2º símbolo
xn=ifft(Xk)*sqrt(N)  %adotar FFT ortonormal
xp=[xn(N-L+1:end) xn]  %adicionar prefixo cíclico com L amostras
[r,ch_memory]=filter(h,1,xp,ch_memory)%atualizar mem. do canal
yn=r(L+1:end)    %remover o CP
Yk=fft(yn)/sqrt(N)  %uma FFT ortonormal foi adotada
Zk = Yk .* Gk  %símbolos estimados, após FEQ
ErrorInSymbols2 = Xk-Zk %verificar se os símbolos foram recuperados