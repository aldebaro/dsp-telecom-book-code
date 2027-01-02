h=transpose([-4+1j -3 -2-1j]) %canal, vetor-coluna
Nh=length(h); %comprimento da resposta ao impulso do canal
Nx=15; %número de amostras da sequência de treinamento
x=mseq(2,log2(Nx+1)); %sequência de treinamento (uma sequência de comprimento máximo)
alpha=1/sum(x.^2); %1/alpha é o valor da autocorrelação R(0)
y=conv(h,x); %o sinal de entrada passa pelo canal
%% Estimação de canal e sincronização
z=conv(y,flipud(x)); %use convolução para imitar correlação, ou
%alternativamente, pode-se usar z=xcorr(y,conj(x)); e para tornar exatamente
%equivalente a extrair parte do resultado de conv: z=z(end-2*Nx-Nh+3:end);
[maxOutput, maxIndex] = max(abs(z)); %encontrar o pico da saída (R)
h_est=alpha*z(maxIndex:maxIndex+Nh-1) %canal estimado (pós-cursor)
MSE=mean(abs(h-h_est).^2) %erro de estimação
NMSE=10*log10(MSE/mean(abs(h).^2)) %MSE normalizado em dB
%% Compara com os valores teóricos
[R,lag]=xcorr(x); %autocorrelação. Obs: use stem(lag,R) para plotá-la
z2=conv(R,h); %conceitualmente, é isto que estamos fazendo para obter z
z_error=max(abs(z-z2)) %note que z é igual a z2