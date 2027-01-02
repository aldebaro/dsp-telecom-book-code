%Mostrar o efeito do aumento do fator de sobreamostragem e como ele
%é difícil alimentar um DAC com um sinal criticamente amostrado
%% Figura do livro [dacFilter25khz]: Reconstrução de um sinal digital com $\BW=25$ kHz e $\fs=200$
%  kHz usando um filtro analógico com frequência de corte $f_c = 25$ kHz.
close all
figs_systems_showDACFilterEffect(25e3)
writeEPS('dacFilter25khz','font12Only')
%% Figura do livro [dacFilter80khz]: O mesmo que a Fig. dacFilter25khz, mas para um sinal com $\BW=f_c=80$
%  kHz. Nesse caso, a reconstrução gera potência fora da banda significativa devido ao espectro
%  réplicas.
figs_systems_showDACFilterEffect(80e3)
writeEPS('dacFilter80khz','font12Only')