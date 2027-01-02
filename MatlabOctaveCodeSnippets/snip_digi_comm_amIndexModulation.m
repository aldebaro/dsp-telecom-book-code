% O objetivo aqui é mostrar que o índice de modulação h não pode ser
% facilmente definido como h=max(m(t))/A se m(t) não for "simétrico". Portanto,
% são usados dois exemplos de sinais modulantes AM m(t): a) o
% tradicional m(t) como um único cosseno e b) o "não simétrico"
% forma de onda. Escolha entre os dois exemplos usando:
example = 2; %1 corresponde a a) indicado acima, e b) caso contrário
%% 1- Gerar sinal modulante m(t)
if example == 1 %m(t) como senoide única
    Nm=40;
    m=4*cos(2*pi/300*(0:20*Nm-1));
else %m(t) com três amplitudes e média não nula    
    N=80; %número de amostras com o mesmo valor de amplitude
    Vamp1=10; Vamp2=-2; Vamp3=-Vamp2; %três valores de amplitude
    x=[Vamp1*ones(1,N) Vamp2*ones(1,N) Vamp3*ones(1,N)]; %período único
    m=[x x]; %m=[x x x x]; %repeat the signal for visualization purpose
end
%% 2- Gerar portadora
carrier = Acarrier*cos(2*pi/Ncarrier*(0:length(m)-1));
M=length(m); Ncarrier=20; Acarrier=1;
%% 3- Gerar sinal AM
A = -min(m); %levaria a h=100% se h=max(m)/A fosse válido
amtx = (m+A).*carrier; %Sinal AM transmitido
%% 4- Implementar parte da demodulação AM, mas sem filtragem
amrx = abs(amtx) - A;
%% 5- Gerar gráficos
subplot(211); plot(amrx); hold on, plot(m,'r')
legend('|AM signal|-A','m(t)'); axis tight
subplot(212); plot(amtx,'-x'); hold on; plot(A*carrier,'r')
legend('AM signal','A*cos'), axis tight
%% 6- Definições de h encontradas na literatura
h1=max(m)/A; %definição simples do índice de modulação h
h2=(max(m+A)-min(m+A))/(max(m+A)+min(m+A)); %outra definição de h
disp(['Modulation index according to definitions: ' ...
    num2str(h1) ' and ' num2str(h2)])