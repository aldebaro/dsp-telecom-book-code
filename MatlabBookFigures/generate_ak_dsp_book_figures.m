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
setenv('AK_BOOK_FIGURES_FOLDER', 'ak_dspbook/Figures/');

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

%sinais
figs_signals_conversion
figs_signals_correlation
figs_signals_correlationcoeff
figs_signals_impulsetrain
figs_signals_quantizer
figs_signals_periodic
figs_signals_evenodd
figs_signals_randomprocesses
figs_signals_taxonomy
%figs_signals_exercises %AK, saiu?

%transformadas
figs_transforms_pcacomparison
figs_transforms_dctbasis
figs_transforms_dcthaar_example
figs_transforms_dctimagecoding
figs_transforms_dft
figs_transforms_fourierseries
figs_transforms_dtfs_pulse
figs_transforms_haarbasis
figs_transforms_vectors
figs_transforms_fskconstellation
figs_transforms_qamconstellation
figs_transforms_zvulcanos
figs_transforms_svulcanos
figs_transforms_laplacebasis
figs_transforms_projection

%sistemas
figs_systems_filters
figs_systems_linearsystems
figs_systems_lti
figs_systems_filters_masks
figs_systems_loopback_measurements
figs_systems_qfactor
figs_systems_bilinear
figs_channel_bilinear_mapping
figs_systems_elliptic
figs_systems_fir
figs_systems_minphase
figs_systems_linearphase
figs_systems_filtering
figs_systems_fixed_point
figs_systems_roundoffErrors;
figs_systems_system_identification
figs_systems_dac_reconstruction
figs_systems_second_order
figs_systems_multirate

%frequência - análise espectral
figs_spectral_whitenoise
figs_spectral_xcorr_psd
figs_spectral_windows
figs_spectral_periodogram
figs_spectral_spectrograms
figs_spectral_dtmf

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
run('../Applications/ECGTransformCoding/figs_ecgapplication');
close all
disp('Finished generating all figures!')
