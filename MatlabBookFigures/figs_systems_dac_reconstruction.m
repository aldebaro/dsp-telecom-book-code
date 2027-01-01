%Show the effect of increasing the oversampling factor, and how it
%is difficult to feed a DAC with a critically-sampled signal
%% Book figure [dacFilter25khz]: Reconstruction of a digital signal with $\BW=25$ kHz and $\fs=200$
%  kHz using an analog filter with cutoff frequency $f_c = 25$ kHz.
close all
figs_systems_showDACFilterEffect(25e3)
writeEPS('dacFilter25khz','font12Only')
%% Book figure [dacFilter80khz]: Same as Fig. dacFilter25khz, but for a signal with $\BW=f_c=80$
%  kHz. In this case, the reconstruction generates significant out-of-band power due to the spectrum
%  replicas.
figs_systems_showDACFilterEffect(80e3)
writeEPS('dacFilter80khz','font12Only')