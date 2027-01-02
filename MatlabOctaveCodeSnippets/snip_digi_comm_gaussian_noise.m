sigma2=0.5; %potência por componente (real e imaginária): 0.5 Watt
N=10000; %número de amostras
noise=sqrt(sigma2)*randn(1,N)+1j*sqrt(sigma2)*randn(1,N); %complexo
mean(abs(noise).^2) %estimar a potência do ruído (aproximadamente 1 Watt)

