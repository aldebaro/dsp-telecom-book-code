function [SdBmHz,f]=ak_psd(x,Fs,isbilateral)
% function [SdBmHz,f]=ak_psd(x,Fs)
%Retorna a PSD SdBmHz de x em dBm/Hz na faixa de frequência
%f=[-Fs/2,Fs/2[ calculated with the pwelch routine. Usage example:
%Fs=100;x=exp(j*2*pi*7/Fs*(0:40000));[S,f]=ak_psd(x,Fs);
%plot(f,S);xlabel('f (Hz)');ylabel('PSD (dBm/Hz)'); %see peak at 7 Hz
if nargin < 3
    isbilateral = 'twosided';
end
N=length(x);
if N > 2048
    M=round(length(x)/8); %número de amostras por bloco para Welch
else %use uma única FFT caso N não seja maior que 2048
    M=length(x);
end
b=nextpow2(M); Nfft=2^b; %escolha uma potência de 2 para o comprimento da FFT
%Obs: MATLAB e Octave têm sintaxes distintas para o 3º parâmetro de pwelch
[S,f]=pwelch(x,hamming(M),[],Nfft,Fs,isbilateral); %sobreposição padrão
%S=pwelch(x,hamming(M),floor(M/2),Nfft,Fs,'twosided'); %overlap=M/2
df=Fs/Nfft; %Espaçamento em frequência da FFT
if strcmp(isbilateral,'twosided')
    %pwelch bilateral (twosided) adota uma faixa de frequência aproximadamente de 0 a Fs
    %mas queremos um intervalo de aproximadamente -Fs/2 a Fs/2, altere f:
    f=-Fs/2:df:Fs/2-df; %eixo de frequência (abscissa)
    S=fftshift(S); %mover a parte negativa para a esquerda
elseif ~strcmp(isbilateral,'onesided')
    error('Third parameter must be twosided or onesided')
end
S=S*1000; %converter de Watts para mWatts
SdBmHz = 10*log10(S); %fornecer a PSD em dBm/Hz
if nargout == 0
    plot(f,SdBmHz) %plotar
end