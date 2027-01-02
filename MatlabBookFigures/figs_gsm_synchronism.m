clear all
close all
global showPlots 
showPlots = 1;

%executar a análise do desafio GSMP
%É necessário fazer cd para a pasta GSMsim:
cd ../Applications/GSMsim/ak_GSMsim/config
GSMsim_config  %definir variável GSMtop

cd ../../../GSM_PHY_Analysis
gsm_setGlobalVariables

ak_step1a
ak_step1b
ak_step1c

ak_step2a

cd ../../MatlabBookFigures
writeEPS('gsm_usrp_synchronism'); %,'font12Only');