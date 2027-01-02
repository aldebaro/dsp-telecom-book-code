%gerar constelação PAM simples (sem codificação de Gray)
close all
clear all
M = 8; %número de símbolos
largestAmplitude = M-1; %considerando ..., -3,-1,1,3,5,7,...
alphabet=[-largestAmplitude:2:largestAmplitude]; %símbolos possíveis

% Plotar a constelação.
%scatterplot(alphabet) %,1,0,'b.'); % Pontos para os pontos.
plot(alphabet, zeros(size(alphabet)), 'xb','markersize',12);
% Inclui anotações de texto que numeram os pontos em binário.
hold on; % Garante que as anotações fiquem na mesma figura.
annot = dec2bin([0:length(alphabet)-1],log2(M));
text(real(alphabet)-0.4,imag(alphabet)+0.4,annot);
axis image
axis([-(largestAmplitude+1) (largestAmplitude+1) -1 1]);
%title('Constellation for 8-PAM');
xlabel('Symbols m')
hold off;
writeEPS('constellation8pam');
%close all

clf
%gerar constelação PAM com codificação Gray
alphabet = real(pammod(0:M-1,M,0,'gray')); % Modula.
% Plotar a constelação.
%scatterplot(alphabet) %,1,0,'b.'); % Pontos para os pontos.
plot(alphabet, zeros(size(alphabet)), 'xb','markersize',12);
% Inclui anotações de texto que numeram os pontos em binário.
hold on; % Garante que as anotações fiquem na mesma figura.
annot = dec2bin([0:length(alphabet)-1],log2(M));
text(real(alphabet)-0.4,imag(alphabet)+0.4,annot);
axis image
axis([-(largestAmplitude+1) (largestAmplitude+1) -1 1]);
%title('Constellation for Gray-Coded 8-PAM');
xlabel('Symbols m')

writeEPS('constellation8pamgray');