%% Figura do livro [fir_first_band_important]: Resposta em frequência de filtros obtidos com firls. Em
%  (a), a primeira banda passante tinha um peso maior que a segunda, enquanto em (b) era o oposto.
clf
f=[0 0.25 0.3 0.55 0.6 0.85 0.9 1]; %frequências
A=[1 1 0 0 1 1 0 0]; %amplitudes
M=20; %ordem do filtro

weights=[1000 1 1 1];
B=firls(M,f,A,weights);
freqz(B)
hold on
subplot(211)
s3 = ak_plotStyle(3);
plot([f(1),f(2)],[0,0],'--','Color',s3.color,'LineWidth',2.4,'Tag','AK_STYLED')
plot([f(5),f(6)],[0,0],'--','Color',s3.color,'LineWidth',2.4,'Tag','AK_STYLED')
axis([0 1 -30 10])
writeEPS('fir_first_band_important')

%% Figura do livro [fir_second_band_important]: Resposta em frequência de filtros obtidos com firls. Em
%  (a), a primeira banda passante tinha um peso maior que a segunda, enquanto em (b) era o oposto.
clf
weights=[1 1 1000 1];
B=firls(M,f,A,weights);
freqz(B)
hold on
subplot(211)
s3 = ak_plotStyle(3);
plot([f(1),f(2)],[0,0],'--','Color',s3.color,'LineWidth',2.4,'Tag','AK_STYLED')
plot([f(5),f(6)],[0,0],'--','Color',s3.color,'LineWidth',2.4,'Tag','AK_STYLED')
axis([0 1 -30 10])
writeEPS('fir_second_band_important')

%Mostra simetrias distintas
%% Figura do livro [fir_symmetries]: Respostas ao impulso e em frequência para os quatro tipos de FIR simétricos
%  filtros exemplificados na Listagem snip_systems_FIR_types.
close all
snip_systems_FIR_types
subplot(421);
stem(0:length(hI)-1,hI);
ylabel('Type I')
title('h[n]')
subplot(422);
[H,w]=freqz(hI);
w=w/pi;
[h,hl1,hl2]=plotyy(w,20*log10(abs(H)),w,unwrap(angle(H))); ak_styleCurves([hl1 hl2],'Markers','off');
ylabel(h(1),'mag (dB)'), ylabel(h(2),'phase (rad)');
title('H(e^{j \Omega})')
subplot(423);
stem(0:length(hII)-1,hII);
ylabel('Type II')
subplot(424);
H=freqz(hII);
[~,hl1,hl2]=plotyy(w,20*log10(abs(H)),w,unwrap(angle(H))); ak_styleCurves([hl1 hl2],'Markers','off');
subplot(425);
stem(0:length(hIII)-1,hIII);
ylabel('Type III')
subplot(426);
H=freqz(hIII);
[~,hl1,hl2]=plotyy(w,20*log10(abs(H)),w,unwrap(angle(H))); ak_styleCurves([hl1 hl2],'Markers','off');
subplot(427);
stem(0:length(hIV)-1,hIV);
ylabel('Type IV')
xlabel('n')
subplot(428);
H=freqz(hIV);
[~,hl1,hl2]=plotyy(w,20*log10(abs(H)),w,unwrap(angle(H))); ak_styleCurves([hl1 hl2],'Markers','off');
xlabel('normalized \Omega / \pi')
writeEPS('fir_symmetries')
%writeEPS('fir_symmetries','font12Only')