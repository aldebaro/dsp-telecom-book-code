function arfcn=ak_uplinkFreqMHzToArfcn(ulfreq)
% function arfcn=ak_uplinkFreqMHzToArfcn(ulfreq)
% As frequências estão em MHz
%De http://www.rfwireless-world.com/Terminology/GSM-ARFCN-to-frequency-conversion.html
%De GSM-P, 900 MHz
arfcn=(ulfreq-890)/0.2;
if arfcn-round(arfcn) > eps %verificar se arfcn é um valor inteiro
    error('Input frequency is not valid for the assumed GSM')
end
arfcn=round(arfcn);