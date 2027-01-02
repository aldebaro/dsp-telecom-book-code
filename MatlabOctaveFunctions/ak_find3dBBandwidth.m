function bw_indices=ak_find3dBBandwidth(psddB, tolerance)
% function bw_indices=ak_find3dBBandwidth(psddB,tolerance)

if nargin == 1
    tolerance = eps
end
reference = max(psddB) - 3.0103;
%gostaríamos de usar 
%bw_indices = find(psddB == reference);
%mas o valor exato pode não fazer parte de psd_dB, então
bw_indices = find( abs(psddB-reference) <= tolerance);

%não funciona bem para sinais estocásticos porque a PSD
%varia quando estimado com pwelch

%deveria implementar uma busca binária e evitar ter que
%especifica a tolerância

function 