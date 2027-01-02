function [Hz,X,Y]=ak_bilinearPlotZPlane(Hs_num,Hs_den,...
    Fs,zlim,numGridPoints)
% function [Hz,X,Y]=ak_bilinearPlotZPlane(Hs_num, Hs_den,
%   Fs, zlim)
%Converte a entrada H(s)=Hs_num/Hs_den em H(z) usando a
%transformada bilinear. Fs é a frequência de amostragem em Hz
%e zlim define a grade no plano z para avaliar
%H(s): [-zlim zlim -zlim zlim].
if nargin < 5 
    numGridPoints=100;
end
[X,Y]=meshgrid(linspace(-zlim,zlim,numGridPoints)); %grade
z=X+1j*Y; %matriz com todos os pontos de interesse no plano z
if 1 %1º método: converter H(s) para H(z) usando bilinear
    [Hz_num, Hz_den]=bilinear(Hs_num, Hs_den, Fs);
    Hz=polyval(Hz_num,z)./polyval(Hz_den,z);
else %2º mét.: para cada z encontrar o s correspondente, depois H(s)
    s=(2*Fs*(z-1))./(z+1); %use transformação bilinear
    %Usa H(z)=H(s)|s=2Fs(z-1)/(z+1)
    Hz=polyval(Hs_num,s)./polyval(Hs_den,s); %H(z)
end
if nargout == 0
    meshc(X,Y,20*log10(abs(Hz))); %plotar em dB
    xlabel('Re\{z\}'); ylabel('Im\{z\}'); 
    zlabel('20 log_{10} |H(z)|');
end