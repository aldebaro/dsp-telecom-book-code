function [X, f]=ak_spectrum(x,Fs,min_mag_threshold_dB)
% function ak_plotBilateralFFTMagnitude(x,Fs,min_mag_threshold_dB)
%Plotar a magnitude da FFT do vetor x usando um espectro bilateral.
%Normalizar a FFT pelo comprimento da FFT, de modo que a saída corresponda a
%a DTFS. Fs é a frequência de amostragem, usada para plotar a abscissa.
%O valor padrão para Fs é 1 Hz. Ele retorna o valor da FFT
%correspondente à maior magnitude e sua frequência em Hz.
if ~isvector(x) || isempty(x)
    error('First argument must be a non-empty vector, not matrix!');
end
if nargin < 3
    min_mag_threshold_dB=50; %valor padrão
end
if nargin < 2
    Fs=2; %valor padrão
end
X=fft(x); %calcular a FFT
Nfft = length(X); %obter o comprimento da FFT
X=X/Nfft; %normalizar (estritamente, o resultado é a DTFS)
deltaF = Fs/Nfft;  %resolução em frequência em Hz
mag = abs(X);
phase = angle(X);
phase = unwrap(phase);

%assumir fase 0 quando a magnitude for muito pequena
db_mag = 20*log10(mag);
min_mag_dB = max(db_mag) - min_mag_threshold_dB;
phase(db_mag < min_mag_dB)=0;
X = mag .* exp(1j*phase); %recriar uma nova versão de X

if isreal(x)
    % devido à simetria hermitiana do espectro, descartar
    % as frequências "negativas"
    if rem(Nfft,2)==0
        %Nfft é par e as frequências negativas começam em -Fs/2
        f = (0:Nfft/2)*deltaF;
        X = X(1:Nfft/2+1); % apenas frequências positivas
        X(2:end-1)=2*X(2:end-1); %duplicar mag, exceto em DC e Nyquist
    else
        %Nfft é ímpar: as frequências negativas começam em -Fs/2+(deltaF/2)
        f = -Fs/2+(deltaF/2):deltaF:Fs/2-(deltaF/2);
    end    
else
    % representar frequências positivas e negativas
    if rem(Nfft,2)==0
        %Nfft é par e as frequências negativas começam em -Fs/2
        f = -Fs/2:deltaF:Fs/2-deltaF;
    else
        %Nfft é ímpar: as frequências negativas começam em -Fs/2+(deltaF/2)
        f = -Fs/2+(deltaF/2):deltaF:Fs/2-(deltaF/2);
    end    
end

if nargout == 0
    mag = abs(X);
    phase = angle(X);
    subplot(211)
    stem(f,mag); %plotar gráfico
    ylabel('Magnitude (V)');
    subplot(212)
    stem(f,phase); %plotar gráfico
    ylabel('Phase (rad)');
    %myaxis=axis; axis([f(1),f(end),myaxis(3), myaxis(4)])
    xlabel('frequency (Hz)');
end