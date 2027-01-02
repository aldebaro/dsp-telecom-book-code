function [newb,f,newt]=ak_specgram(x,samplingFrequency,...
    suggestedFilterBWInHz,...
    windowShiftInms,thresholdIndB,...
    preemphasisCoefficient, verbosity)
%function [newb,f,newt]=ak_specgram(x,samplingFrequency, ...
%    suggestedFilterBWInHz, windowShiftInms,thresholdIndB,...
%    preemphasisCoefficient, verbosity)
%
% thresholdIndB - threshold é um valor de piso mínimo com respeito
%                 ao valor máximo do espectrograma.
%
% Se x tiver valores complexos, a faixa de frequência é de -Fs/2 a Fs/2-df.
% Para x real, esse intervalo é de 0 a Fs-df, como faz o Matlab.
%Exemplo:
%x=randn(1,1000); %white noise
%ou
% x=exp(-1j*pi/4*(0:999)); %complex tone at -2000 Hz
% [b,f,t]=ak_specgram(x,16000,80,1,120);
% imagesc(t,f,b);axis xy; colormap(jet)
% xlabel('seconds'); ylabel('Hz');
%
%Aldebaro Klautau - Feb. 2026

if nargin < 3
    disp('Assuming default values.');
    if nargin == 1
        samplingFrequency=2;
    end
    suggestedWindowSize=min(512,length(x));
    thresholdIndB=120;
    suggestedFilterBWInHz=2*samplingFrequency / suggestedWindowSize;
    windowShiftInms=0.5*1e3*suggestedWindowSize/samplingFrequency;
end
if nargin < 6
    preemphasisCoefficient = 0.9; %padrão, bom para sinais de voz
end
if nargin < 7
    verbosity=1; %ser detalhado por padrão e imprimir informações
end

%use preemphasisCoefficient=0 caso não queira esse reforço em
%frequências mais altas
y=filter([1 -preemphasisCoefficient],1,x);

%BW = 2*fs / HanningWindowLength
HanningWindowLength=round(2*samplingFrequency/suggestedFilterBWInHz);
nfft = 2^nextpow2(HanningWindowLength); %use potência de 2 para maior velocidade

%noverlap é o número de amostras em que as seções se sobrepõem.
%noverlap = round(2/3*HanningWindowLength);
windowShift = round(windowShiftInms*1e-3*samplingFrequency);
noverlap = HanningWindowLength - windowShift;
if (noverlap >= HanningWindowLength)
    noverlap = HanningWindowLength - 1;
else
    if (noverlap < 0)
        noverlap = 0;
    end
end

if verbosity > 0
    disp(['samplingFrequency=' num2str(samplingFrequency)]);
    disp(['thresholdIndB=' num2str(thresholdIndB)]);
    disp(['filterBWInHz=' num2str(suggestedFilterBWInHz)]);
    disp(['windowShiftInms=' num2str(windowShiftInms)]);
    disp(['preemphasisCoefficient=' num2str(preemphasisCoefficient)]);
    disp(['fft size=' num2str(nfft)]);
    disp(['Frequency resolution (Hz)=' num2str(samplingFrequency/...
        nfft)]);
    disp(['FFT frequency resolution (Hz)=' num2str(samplingFrequency/...
        nfft)]);
    disp(['HanningWindowLength=' num2str(HanningWindowLength)]);
    disp(['1/(window duration) (Hz), related to freq. resolution=' ...
        num2str(samplingFrequency/HanningWindowLength)]);
    disp(['Window length in ms=' ...
        num2str(1e3*HanningWindowLength/samplingFrequency)]);
    disp(['num. samples that overlap=' num2str(noverlap)]);
    estimatedNumFrames=floor((length(y)-HanningWindowLength) / ...
    windowShift)+1;
    estimatedRAMMemoryInMBytes=estimatedNumFrames*nfft*8/(1024)^2;
    disp(['Estimating, this spectrogram is a ' num2str(nfft) ' x ' ...
        num2str(estimatedNumFrames) ' matrix']);    
    disp(['and consumes ' num2str(estimatedRAMMemoryInMBytes) ' MBytes']);
end

if estimatedRAMMemoryInMBytes >  60
    error(['estimatedRAMMemoryInMBytes = ' ... 
        num2str(estimatedRAMMemoryInMBytes) ...
        ' while maximum is 60 MB. Change parameters!'])
end

[b,f,t]=specgram(y,nfft,samplingFrequency,HanningWindowLength,noverlap);
if ~isreal(x) %é complexo, use frequência de -Fs/2 a Fs/2-df
    df=samplingFrequency/nfft; %ou df=f(2)-f(1)
    f=-samplingFrequency/2:df:samplingFrequency/2-df;
    b=fftshift(b);
end

if verbosity > 0
    disp(['Total number of windows=' num2str(length(t))]);
    disp(['This spectrogram is a ' num2str(nfft) ' x ' ...
        num2str(length(t)) ' matrix']);
end

b=20*log10(abs(b));
maximum = max(b(:));
minimum = maximum - thresholdIndB;
%O MATLAB também trata -Inf
b(b<minimum)=minimum;
%imagesc(b');

%encontrar um eixo de tempo ligeiramente diferente. o novo eixo adiciona a quantidade
%(HanningWindowLength/2)/samplingFrequency
%ao vetor t encontrado por specgram. Isto é apenas para melhor
%posicionamento.
nshift = HanningWindowLength - noverlap;
t0 = HanningWindowLength / 2;
t1 = t0 + (length(t) - 1) * nshift;
newt = linspace(t0/samplingFrequency,t1/samplingFrequency,length(t));
%torná-lo um vetor coluna para ter a mesma dimensão de t:
newt = transpose(newt);

if (nargout == 0)
    imagesc(newt,f,b);axis xy;
    if strcmp(getenv('AK_BW_FIGURES'), '1')
        colormap(flipud(gray(256)))
    else
        colormap(jet)
    end
    xlabel('Time (seconds)'); ylabel('Frequency (Hz)');
else
    %se nargout for 0, evite que newb seja impresso porque ele é
    %indefinido, mas neste caso newb precisa ser passado ao chamador
    newb = b;
end
