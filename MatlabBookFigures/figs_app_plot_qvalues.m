function figs_app_plot_qvalues
% mostrar valores de Q
%% Figura do livro [qfunc_verylowsnr]: Função Q para três faixas diferentes de SNR.
clf
onePlot(-10, 0, 1, 0);
title('Very low SNR Q-function values');
writeEPS('qfunc_verylowsnr');

%% Figura do livro [qfunc_lowsnr]: Função Q para três faixas diferentes de SNR.
onePlot(0, 10, 1, 1);
title('Low SNR Q-function values');
writeEPS('qfunc_lowsnr');

%% Figura do livro [qfunc_highsnr]: Função Q para três faixas diferentes de SNR.
onePlot(10, 20, 1, 1);
title('High SNR Q-function values');
writeEPS('qfunc_highsnr');
end %fim da função principal

%função auxiliar
function onePlot(db_min, db_max, fig_number, uselog)
N=100;
xdb = linspace(db_min, db_max, N); %em dB
x=10.^(xdb/20); %converter para escala linear
y = 0.5*erfc(x/sqrt(2)); %calcular Q usando erfc
figure(fig_number)
if uselog==1
    semilogy(xdb,y);
else
    plot(xdb,y);
end
xlabel('x in dB, that is, 20 log10(x)'); ylabel('Q(x)');
grid
end