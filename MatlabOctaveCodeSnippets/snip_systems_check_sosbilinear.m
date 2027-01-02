wn=2; %frequência natural em rad/s
zeta=0.5; %fator de amortecimento
Fs=10*wn/(2*pi); %Fs escolhido como 10 vezes a freq. natural em Hz
Wn=wn*(1/Fs); %converter a freq. angular de tempo contínuo para tempo discreto
if 1 %Hs=wn^2/(s^2+2*zeta*wn*s+wn^2)
    [Bz,Az]=bilinear(wn^2,[1 2*zeta*wn +wn^2],Fs) %para comparar abaixo
    Bz2=Wn^2*[1 2 1]; %expressão deste livro-texto
    Az2=[4+4*zeta*Wn+Wn^2 2*Wn^2-8 4-4*zeta*Wn+Wn^2]; %do livro-texto
else %Hs=(2*zeta*wn*s+wn^2)/(s^2+2*zeta*wn*s+wn^2) %Another H(s)
    [Bz,Az]=bilinear([2*zeta*wn wn^2],[1 2*zeta*wn +wn^2],Fs)%comparar
    Bz2=[4*zeta*Wn+Wn^2 2*Wn^2 Wn*(Wn-4*zeta)]; %do livro-texto 
    Az2=[4+4*zeta*Wn+Wn^2 2*Wn^2-8 4-4*zeta*Wn+Wn^2]; %do livro-texto
end
Bz2=Bz2/Az2(1), Az2=Az2/Az2(1) %normalizar conforme feito por bilinear.m