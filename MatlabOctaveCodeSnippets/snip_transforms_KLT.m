N=100; %número de vetores
K=4;   %dimensão do vetor
line=1:N*K; %linha reta
noisePower=2; %potência do ruído em Watts
temp=transpose(reshape(line,K,N)); %sinal do bloco
x=temp + sqrt(noisePower) * randn(size(temp)); %adicionar ruído (AWGN)
z=transpose(x); plot(z(:)) %preparar para plotar

