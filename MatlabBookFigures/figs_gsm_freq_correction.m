%AK Vou dar cd e voltar continuamente porque estou com preguiça de verificar
%quando os scripts precisarem dos arquivos dentro das etapas.
%execute-o a partir de Code\MatlabBookFigures
clear all
close all
clf
%adicionar caminho para os scripts GSM
P=path;
path(P,'../Applications/GSM_PHY_Analysis');

ex_gsm_freq_correction

subplot(131)
plot(n,real(x)) %plotar para notar que FB é uma senoide pura
axis tight, title('a)')
subplot(132)
plot(real(sq),imag(sq),'x') %constelação recebida
axis equal, title('b)')
subplot(133)
plot(real(sq_corrected),imag(sq_corrected ),'x')%corrigido
axis equal, title('c)')

writeEPS('gsm_freq_correction')

%É necessário fazer cd para a pasta GSMsim:
cd ../Applications/GSMsim/ak_GSMsim/config
GSMsim_config  %definir variável GSMtop

cd ../../../GSM_PHY_Analysis
%executar a análise do desafio GSMP
gsm_setGlobalVariables
global showPlots 
showPlots = 1;
ak_step1a
cd ../../MatlabBookFigures
writeEPS('gsm_usrp_psds');

cd ../Applications/GSM_PHY_Analysis
ak_step1b
cd ../../MatlabBookFigures
writeEPS('gsm_usrp_bcch_location','font12Only');

cd ../Applications/GSM_PHY_Analysis
ak_step1c
cd ../../MatlabBookFigures
writeEPS('gsm_usrp_freq_offset'); %,'font12Only');

