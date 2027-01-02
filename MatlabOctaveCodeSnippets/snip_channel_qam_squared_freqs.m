fc=1e9; %frequência nominal da portadora (do transmissor) em Hz (1 GHz)
freqOffset=-500/1e6*fc; %desvio de frequência (-500 ppm)
fIF = 130e6; %frequência intermediária escolhida em Hz
fdelta = fIF+freqOffset; %desvio de frequência em MHz
%frequência central positiva (freqs. negativas não mostradas) de cada termo:
f_DC=0 %f0 no livro-texto: largura de banda do termo de frequência DC 
fqam(1) = 2*fdelta %a fase é 2 phi, onde phi é o deslocamento de fase
fqam(2) = 4*fdelta %termo de interesse: a fase é 4 phi
fqam(3)=2*fc-2*fdelta %a fase é -2 phi
fqam(4)= 2*fc %a fase é zero
fqam(5)=2*fc+2*fdelta %a fase é 2 phi
fqam(6)=2*fc+4*fdelta %a fase é 4 phi
fqam(7)= 4*fc %a fase é zero
fqam(8)= 4*fc+2*fdelta %a fase é 2 phi
fqam(9)= 4*fc+4*fdelta %a fase é 4 phi
fqam(10)= 6*fc+2*fdelta %a fase é 2 phi
fqam(11)= 6*fc+4*fdelta %a fase é 4 phi
fqam(12)= 8*fc+4*fdelta %a fase é 4 phi