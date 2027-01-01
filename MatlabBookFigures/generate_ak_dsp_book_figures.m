%generate all figures
%convention:
%figs_CHAPTER_figureName.m
%Check the directory. Files below are ordered by name.

%Choose fonts. From:
%http://www.math.ufl.edu/help/matlab/tec2.6.html
%disabled because does not work for the text in axis labels
%set(0, 'DefaultTextFontName', 'Courier')
clear all
close all
more off %in case it is on
setenv('AK_BOOK_FIGURES_FOLDER', 'ak_dspbook/Figures/');

%add entries to PATH if necessary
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

%signals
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

%transforms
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

%systems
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

%frequency - spectral analysis
figs_spectral_whitenoise
figs_spectral_xcorr_psd
figs_spectral_windows
figs_spectral_periodogram
figs_spectral_spectrograms
figs_spectral_dtmf

%appendices
figs_app_impulse
figs_app_plot_qvalues
figs_app_probability
figs_app_probability_modulated_noise
% figs_app_random_processes_taxonomy % replaced by manual FiguresNonScript/randomProcessesTaxonomy

%applications
%If scriptname contains the full pathname to the script file, then
%run changes the current directory to be the one in which the script
%file resides, executes the script, and sets the current directory back
%to what it was.
run('../Applications/ECGTransformCoding/figs_ecgapplication');
close all
disp('Finished generating all figures!')
