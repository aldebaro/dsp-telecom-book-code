function [dlfreq,ulfreq]=ak_arfcnToFreqMHz(arfcn)
% function [dlfreq,ulfreq]=arfcnToFreqMHz(arfcn)
% As frequências estão em MHz
%De http://www.rfwireless-world.com/Terminology/GSM-ARFCN-to-frequency-conversion.html
%De GSP-P, 900 MHz
ulfreq=890+0.2*arfcn;
dlfreq=ulfreq+45;
