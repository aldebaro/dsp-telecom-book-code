function [A, Ainverse] = ak_fftmtx(N, option)
%function [A, Ainverse] = ak_fftmtx(N, option)
% Matrizes direta A e inversa Ainverse da FFT com 3
% opções para os fatores de normalização:
% 1 (padrão) -> matrizes ortonormais
% 2->série de Fourier de tempo discreto (DT) convencional
% 3->usado na fft do Matlab/Octave: fornece amostras da DTFT
% Exemplo que fornece o mesmo resultado que o Matlab/Octave:
%  [A, Ainv]=ak_fftmtx(4,3); x=[1:4]'+1j; A*x, fft(x)
% e inverte para o vetor original: Ainv*A*x
if nargin < 2
    option = 1; %o padrão é option=1
end
W = exp(-1i*2*pi/N); %fator de rotação (twiddle factor) W_N
A=zeros(N,N); %pré-aloca espaço em memória
for n=0:N-1 %criar a matriz com os fatores de giro (twiddle factors)
    for k=0:N-1
        A(k+1,n+1) = W^(n*k);
    end
end
switch option %escolha entre três normalizações diferentes
    %A é simétrica. A matriz hermitiana A' pode ser obtida com conj(A)
    case 1 %ortonormal (também chamada de unitária)
        A = A/sqrt(N);
        Ainverse = conj(A); % Hermitiano
    case 2 %ler X(k) em Volts caso x(n) esteja em Volts
        Ainverse = conj(A); % Hermitiano
        A = A/N;
    case 3 %como no Matlab/Octave: A = A;
        Ainverse = conj(A)/N; % Hermitiano / N
    otherwise
        error(['Invalid option value: ' num2str(option)]);
end