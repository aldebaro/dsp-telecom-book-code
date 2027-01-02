M=16; %ordem de modulação, número de símbolos distintos
N = 400000; % número de símbolos
L=8; %fator de sobreamostragem
indices=floor(M*rand(1,N))+1; %índices aleatórios de [1, M]
alphabet=[-(M-1):2:M-1]; %símbolos ...,-3,-1,1,3,5,7,...
Ec=mean(alphabet.^2); %energia média da constelação
symbols=alphabet(indices); %obter M símbolos aleatórios
m_upsampled=zeros(1,N*L); %pré-alocar espaço com zeros
m_upsampled(1:L:end)=symbols; %inserir símbolos, com L-1 zeros entre eles
p=ones(1,L); %pulso formatador é uma forma de onda quadrada NRZ
s=conv(m_upsampled,p); %convolver símbolos com o pulso formatador
Fs = 2*pi; %frequência de amostragem normalizada
[SpamEstimated,f]=ak_psd(s,Fs); %encontrar a PSD em dBm/Hz
Tsym=L/Fs; %o intervalo de símbolo normalizado
SpamTheoretical=Ec*Tsym*sinc(f*Tsym).^2; % expressão teórica
clf; plot(f,SpamEstimated-30,f,10*log10(SpamTheoretical),'.-r');
xlabel('\Omega (rad)'); ylabel('PSD (dBW / normalized freq.)');
legend('Estimated','Theoretical'), axis([-pi pi -20 30]), grid
