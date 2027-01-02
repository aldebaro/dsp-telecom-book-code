function ak_plot_undersampling(fc,fs,bw,Nimp)
% function ak_plot_undersampling(fc,fs,bw,Nimp)
%Plota várias réplicas do sinal com largura de banda BW e centrado
%na frequência fc, quando amostrado a fs.
%fc - frequência central (ou da portadora)
%fs - frequência de amostragem
%bw - largura de banda do sinal em banda base, assumindo o dobro em fc (DSB
%sinal)
%Nimp - número de impulsos em cada lado da frequência DC (2*Nimp+1 impulsos
%será assumido ao plotar)

if nargin < 4
    Nimp = 3; %número de impulsos de cada lado da frequência DC
end

%Número de impulsos no trem que representa a operação de amostragem
m=round(fc/fs); %aproximadamente o fator pelo qual multiplicar fs para obter fc

%convolução da réplica do sinal na frequência positiva fc com impulsos
temp = fs * (-m+(-Nimp:Nimp)); %trem de impulsos em múltiplos de fs
positive_freqs = temp + fc;

%convolução da réplica do sinal na frequência negativa -fc com impulsos
temp = fs * (m+(-Nimp:Nimp)); %trem de impulsos em múltiplos de fs
negative_freqs = temp - fc;

lowest_freq = min(negative_freqs);
highes_freq = max(positive_freqs);

f=linspace(lowest_freq,highes_freq,1000);
y=zeros(size(f));

%% Plotar réplicas
clf
plot(f,y)
hold on
baseBandSignalSketch=[0.1 1 2 3 3 3 0.1]; %isto é arbitrário, apenas para visualização
maxSketchValue=4; %apenas para visualização
%assumimos que o sinal ocupa [-bw, bw] (o dobro de) bw quando centrado em fc
signal_freqs = linspace(-bw,bw,length(baseBandSignalSketch));
for i=1:length(temp)
    plot(signal_freqs+positive_freqs(i), baseBandSignalSketch, 'b*-', ...
        signal_freqs+negative_freqs(i), fliplr(baseBandSignalSketch), 'k-o')
end
xlabel('frequency (Hz)')
title(['Fs = ' num2str(fs) ' Hz. Replicas from positive and negative bands are in blue and black. Note if phase inversion occurred.'])
tt=axis;
tt(4) = maxSketchValue; 
axis(tt);
grid
hold off

%% Fazer algum pós-processamento para fornecer informações
positivesLower = -bw + positive_freqs;
positivesUpper = bw + positive_freqs;

negativesLower = -bw/2 + negative_freqs;
negativesUpper = bw/2 + negative_freqs;

%primeira banda positiva
indicesPositives = positivesLower > 0;
templ = positivesLower(indicesPositives);
tempu = positivesUpper(indicesPositives);
firstPositiveBand = [templ(1) tempu(1)]

indicesPositives = negativesLower > 0;
templ = negativesLower(indicesPositives);
tempu = negativesUpper(indicesPositives);
if numel(tempu) == 0 | numel(templ) == 0
    warning(['Value of fs = ' num2str(fs) ' does not allow overlap of spectra. Increase the number of impulses.'])
    return
end
firstNegativeBand = [templ(1) tempu(1)]

disp('Aliases of positive band');
disp(num2str([positivesLower; positivesUpper]))

disp('Aliases of negative band')
disp(num2str([negativesLower;negativesUpper]))

disp(['Value of fs = ' num2str(fs)])
end