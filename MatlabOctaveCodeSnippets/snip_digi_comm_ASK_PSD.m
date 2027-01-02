N=100000; %número de bits
bits=floor(2*rand(1,N)); %gerar N bits aleatórios
%parâmetros de pwelch (o 3º tem sintaxe diferente no MATLAB e no Octave)
window=8192;fftsize=window;fs=16000; 
s=ak_simpleBinaryModulation('ASK', bits); %obter a forma de onda
pwelch(s,window,[],fftsize,fs); %estimar PSD

