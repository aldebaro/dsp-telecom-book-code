function Xsplit=ak_fftForRealSignals(x)
% function Xsplit=ak_fftForRealSignals(x)
%Calcula a DFT de um sinal real x com N amostras
%usando uma DFT de N/2 pontos. O resultado é equivalente a
%Xsplit=fft(x), but obtained with less computation.
N=length(x); %Tamanho da DFT
temp=nextpow2(N);%verificar se é potência de 2
if N ~= 2^temp
    error('Number of input elements must be a power of 2')
end
N2 = N/2; %calcular o espectro usando FFT de N/2 pontos
%pré-computar os fatores constantes
deltaW = 2*pi/N; %espaçamento angular entre pontos
angles = deltaW*(0:N2-1); %ângulos em rad
Ai = -cos(angles);
Ar = 1-sin(angles);
Bi = cos(angles);
Br = 1+sin(angles);
x1 = x(1:2:end); %organizar o vetor real de N amostras ...
x2 = x(2:2:end); %em um vetor complexo de N/2 amostras
x = x1 + 1j*x2;
X = fft(x,N2); %calcular uma FFT de N/2 pontos
Xr = real(X);
Xi = imag(X);
Gr = zeros(N2,1); Gi = zeros(N2,1); %alocar espaço
%1) recuperar tom DC:
Gr(1) = (Xr(1)*Ar(1) - Xi(1)*Ai(1) + ...
    Xr(1)*Br(1) + Xi(1)*Bi(1))/2;
Gi(1) = (Xi(1)*Ar(1) + Xr(1)*Ai(1) + ...
    Xr(1)*Bi(1) - Xi(1)*Br(1))/2;
for k = 1:N2-1 %2) calcular para outros pontos
    ki = k+1;
    Gr(ki) = (Xr(ki)*Ar(ki) - Xi(ki)*Ai(ki) + ...
        Xr(N2-k+1)*Br(ki) + Xi(N2-k+1)*Bi(ki))/2;
    Gi(ki) = (Xi(ki)*Ar(ki) + Xr(ki)*Ai(ki) + ...
        Xr(N2-k+1)*Bi(ki) - Xi(N2-k+1)*Br(ki))/2;
    Gr(2*N2-k+1) = Gr(ki);
    Gi(2*N2-k+1) = -Gi(ki);
end
%3) recuperar o tom de Nyquist: (o documento da Texas Instruments tem um erro de digitação aqui)
Gr(N2+1) = Xr(1) - Xi(1);
Gi(N2+1) = 0;
Xsplit = Gr + 1j*Gi; %obter o resultado final da FFT
