close all
use_bilinear=0;
if use_bilinear==1
    zTosMapping='s=(2*Fs*(z-1))./(z+1)'; %transformação bilinear
else
    zTosMapping='s=z*Fs'; %alguma transformação "maluca"    
    Fs=(20*wfilter)/(2*pi); %escolha a frequência de amostragem (Hz)
end
chebyshevFilterType=1; %1 tem ondulação (ripple) na banda passante, 2 na banda de rejeição
filterOrder=4; %Ordem do filtro H(s)
if chebyshevFilterType==1
    wfilter=8; %frequência da banda passante (rad/s);
    passbandRipple=1; %ondulação (ripple) máxima na banda passante (dB)
    [Bs,As]=cheby1(filterOrder,passbandRipple,wfilter,'s'); %H(s)
elseif chebyshevFilterType==2
    wfilter=15; %frequência da banda de rejeição (rad/s);
    stopbandRipple=40; %ondulação abaixo do valor de pico na banda passante (dB)
    [Bs,As]=cheby2(filterOrder,stopbandRipple,wfilter,'s'); % H(s)
end
%% Plotar H(s) e a correspondente H(z)
slim=20;
[Xs,Ys]=meshgrid(linspace(-slim,slim,100)); %grade 100x100 no plano S
s=Xs+1j*Ys; %matriz com todos os pontos de interesse no plano s
Hs=polyval(Bs,s)./polyval(As,s); %H(s)
zlim=10;
[Xz,Yz]=meshgrid(linspace(-zlim,zlim,100)/Fs); %grade 100x100 no plano Z
z=Xz+1j*Yz; %matriz com todos os pontos de interesse no plano z
%para cada ponto z no plano Z, encontra s e o valor correspondente H(s)
%s=(2*Fs*(z-1))./(z+1); %use bilinear transformation
eval(zTosMapping); %para cada z, encontra o s correspondente
%Usa H(z)=H(s)|s=f(z), onde f(z) poderia ser, por exemplo, f(z)=2Fs(z-1)/(z+1)
Hz=polyval(Bs,s)./polyval(As,s); %H(z)
figure(1)
meshc(Xs,Ys,20*log10(abs(Hs))); %plotar em dB
xlabel('Re\{s\} (\sigma)'); ylabel('Im\{s\} (j\omega)');
zlabel('20 log_{10} |H(s)|');
figure(2)
meshc(Xz,Yz,20*log10(abs(Hz))); %plotar em dB
xlabel('Re\{z\}'); ylabel('Im\{z\}');
zlabel('20 log_{10} |H(z)|');

%% As respostas em frequência
figure(3)
s=1j*linspace(-slim,slim,100); %w varia de -slim,slim
Hs_w=polyval(Bs,s)./polyval(As,s); %H(s) é na verdade H(jw) aqui
subplot(311)
plot(imag(s),20*log10(abs(Hs_w)))
xlabel('\omega (rad/s)'), ylabel('20 log_{10} |H(j\omega)|');
axis tight
%encontrar o mapeamento de s para Z sobre o eixo imaginário de Z
z=1j*linspace(-pi,pi,100); %w varia de -slim,slim
eval(zTosMapping); %para cada z, encontra o s correspondente
Hz_new_w=polyval(Bs,s)./polyval(As,s); %H(z) sobre Imaginário{Z}
subplot(312)
plot(imag(z),20*log10(abs(Hz_new_w)))
xlabel('Im\{z\}'), ylabel('20 log_{10} |H(Im\{z\})|');
axis tight
%encontrar o mapeamento de s para Z sobre o círculo unitário
z=exp(1j*linspace(-pi,pi,100)); %w varia de -pi,pi
%s=(2*Fs*(z-1))./(z+1); %use bilinear transformation
eval(zTosMapping);
Hz_W=polyval(Bs,s)./polyval(As,s); %H(z) sobre o círculo unitário
subplot(313)
plot(angle(z),20*log10(abs(Hz_W)))
xlabel('\Omega (rad)'), ylabel('20 log_{10} |H(e^{j\Omega})|');
axis tight