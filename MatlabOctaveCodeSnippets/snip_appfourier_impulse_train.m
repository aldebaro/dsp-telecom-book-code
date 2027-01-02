%% Tempo discreto 
%Ver, por exemplo, https://dsp.stackexchange.com/questions/35571/equation-for-impulse-train-as-sum-of-complex-exponentials
N=8; %período
M=50; %amostras
x=zeros(1,M); %pré-aloca espaço em memória
n=0:M-1;
for k=0:N-1 %somar todas as exponenciais complexas
    x = x + exp(1j*2*pi*k*n/N); %adicionar nova exponencial complexa
end
subplot(211), stem(n,real(x))
title('Real part of impulse train');
subplot(212), plot(n,imag(x)) %plotar
xlabel('discrete-time n')
title(['Imaginary part: only numerical errors']);

%% Tempo contínuo
N=10000; %2*N-1 é o número de pontos na grade de frequência (abscissa)
M=5000; %número de exponenciais complexas
T0=0.2; %intervalo de símbolo em segundos
f=linspace(0,15,N); f=[-fliplr(f(2:end)) f]; %criar eixo de frequências
x=zeros(1,2*N-1); %pré-aloca espaço em memória
for l=-M:M %somar todas as exponenciais complexas
    x = x + exp(-1j*2*pi*l*T0*f); %adicionar nova exponencial complexa
end
x=x/T0
subplot(211), plot(f,real(x))
title('Real part: spacing is 1/T0=5 Hz');
subplot(212), plot(f,imag(x)) %plotar
xlabel('f (Hz)')
title(['Imaginary part: only numerical errors']);