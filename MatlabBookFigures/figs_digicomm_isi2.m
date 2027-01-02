function figs_digicomm_isi2
clf
symbols=[3 -1 3 1]; %símbolos usados para todos os gráficos

%Primeiro pulso
N0 = 1; %amostra para começar a obter os símbolos
p=[1 1 1 1]; %pulso formatador
L=4; %fator de sobreamostragem
ak_plotNyquistPulse(p,L) %gráficos no domínio da frequência
writeEPS('pulse1_spectrum');
[isi,signalParcels] = ak_calculateISI(symbols, p, L, N0);
myplot(isi, signalParcels,symbols,L,p,N0)
writeEPS('pulse1_timedomain');

%Segundo pulso
N0 = 4; %amostra para começar a obter os símbolos
p=[0 -1 2 1 1 -2 0];
L=3; %fator de sobreamostragem
ak_plotNyquistPulse(p,L)
writeEPS('pulse2_spectrum');
[isi,signalParcels] = ak_calculateISI(symbols, p, L, N0);
myplot(isi, signalParcels,symbols,L,p,N0)
writeEPS('pulse2_timedomain');

%Terceiro pulso
L=3; %fator de sobreamostragem
r=0.5; %fator de roll-off
p=ak_rcosine(1,L,[],r,2);
N0=1+(length(p)-1)/2;%amostra para começar a obter os símbolos
ak_plotNyquistPulse(p,L) %gráficos no domínio da frequência
writeEPS('pulse3_spectrum');
[isi,signalParcels] = ak_calculateISI(symbols, p, L, N0);
myplot(isi, signalParcels,symbols,L,p,N0)
writeEPS('pulse3_timedomain');

%Compara diferentes ordens de filtro
clf
L=3; %fator de sobreamostragem
r=1; %fator de roll-off
p1=ak_rcosine(1,L,[],r,1);
p2=ak_rcosine(1,L,[],r,5);
p3=ak_rcosine(1,L,[],r,20);
[H1,w]=freqz(p1,1);
[H2,w]=freqz(p2,1);
[H3,w]=freqz(p3,1);
plot(w,20*log10(abs(H1)),w,20*log10(abs(H2)),w,20*log10(abs(H3)))
legend(['Order ' num2str(length(p1)-1)], ...
    ['Order ' num2str(length(p2)-1)], ...
    ['Order ' num2str(length(p3)-1)])
xlabel('\Omega (rad)')
ylabel('|P(e^{j \Omega})|')
grid
writeEPS('compareRaisedCosines');

end

function myplot(isi,signalParcels,symbols,oversample,p,N0)
clf
[nr, nc]=size(signalParcels); %nc é o número de amostras de cada parcela
subplot(311);
extendedPulse=zeros(1,nc);
extendedPulse(1:length(p))=p;
stem(0:length(extendedPulse)-1,extendedPulse);
title('Shaping pulse')
%axis tight
subplot(312);
hold on
myColors = get(gca,'ColorOrder');

for k=1:nr
    myColor = myColors(mod(k+1,7)+1,:);
    plot(0:nc-1,signalParcels(k,:),'Color',myColor,'Marker','x');
end
title('Shifted and scaled versions of the pulse')
grid
%axis tight
subplot(313);
stem(0:length(sum(signalParcels))-1,sum(signalParcels)); 
hold on
numSymbols = length(symbols); %número de símbolos
plot((N0:oversample:N0+numSymbols*oversample-1)-1,symbols,'xr','markersize',14);
title('Transmitted signal')
%axis tight
grid
ISIenergy = sum(isi.^2)
end