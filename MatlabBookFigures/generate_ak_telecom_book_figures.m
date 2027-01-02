%gerar todas as figuras
%convenção:
%figs_CHAPTER_figureName.m
%Verifica o diretório. Os arquivos abaixo estão ordenados por nome.

%Escolhe as fontes. De:
%http://www.math.ufl.edu/help/matlab/tec2.6.html
%desabilitado porque não funciona para o texto nos rótulos dos eixos
%set(0, 'DefaultTextFontName', 'Courier')
clear all
close all
more off %caso esteja ligado
setenv('AK_BOOK_FIGURES_FOLDER', 'ak_telecombook/Figures/');

%adicionar entradas ao PATH, se necessário
if 0
    addpath 'C:\svns\laps\latex\dslbook\Applications\GSM_PHY_Analysis' -END
    %thisPath = mfilename('fullpath'); %(AK: I do not think it is working...)
    thisPath = path;
    [pathStr, name, ext] = fileparts(thisPath);
    temp=strrep(pathStr, 'MatlabBookFigures', 'MatlabOctaveFunctions');
    path(temp,path);
    temp=strrep(pathStr, 'MatlabBookFigures', 'MatlabThirdPartyFunctions');
    path(temp,path);
    savepath
end

%comunicações digitais
figs_digi_comm_awgn_decomposition
figs_digi_comm_correlative_decoding
figs_digicomm_regeneration
figs_digicomm_pamask
%figs_digicomm_pam_psds %AK: saiu?
figs_digicomm_binarymodulations
figs_digicomm_fdm_passband_signals
figs_digicomm_qam
figs_digicomm_matchedfilter_spectra
figs_digicomm_nyquist_criterion
figs_digicomm_line_codes
figs_digicomm_psd_nr_unipolar
figs_digicomm_cyclostationarity
figs_digicomm_constellations
figs_digicomm_more_constellations
figs_digicomm_binaryPAM_ber
figs_digicomm_modulation_comparison
figs_digicomm_awgnReceiver
figs_digicomm_error_probability
figs_digicomm_isi
figs_digicomm_isi2
figs_digicomm_gap
figs_digicomm_eyediagram
figs_digicomm_enbw

figs_channel_convexity
figs_channel_waterfill
figs_channel_isi %veja também figs_digicomm_isi e figs_digicomm_isi2

%Sincronismo
figs_synchronism_carrier_recovery %para QAM, curva única
figs_channel_pam_offsets %para PAM
figs_channel_qam_offsets %para QAM

%GSM
figs_gsm_freq_correction
figs_gsm_synchronism

%multiportadora e DSL

%figs_multicarrier_oneuser %AK, saiu?

%apêndices
figs_app_impulse
figs_app_plot_qvalues
figs_app_probability
figs_app_probability_modulated_noise
% figs_app_random_processes_taxonomy % substituído por FiguresNonScript/randomProcessesTaxonomy manual

%aplicações
%Se scriptname contiver o caminho completo para o arquivo de script, então
%run altera o diretório atual para aquele no qual o script
%o arquivo reside, executa o script e retorna o diretório atual
%para o que era.
run('../Applications/FSKSynchronous/figs_fskapplication');
run('../Applications/QAMSynchronous/figs_qamapplication');
run('../Applications/AMDemodulation/figs_amDemodulationApplication');
run('../Applications/AMonUSRP/figs_AMonUSRPApplication');
close all
disp('Finished generating all figures!')
