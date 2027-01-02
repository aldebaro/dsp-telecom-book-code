clear all
close all
S=200; %precisa de um fator de sobreamostragem grande para boas figuras
N=7;
Fs=50; Ts=1/Fs;
Tsym=S*Ts %mostrar Tsym
n=0:N*S-1;
t=n*Ts; %tempo total (para fins de plotagem)
tp=-Tsym:Ts:2*Tsym-Ts; %Tempo de 3 símbolos (para fins de plotagem)
bits=[0 1 0 1 1 0 0];

%NRZ polar
m=[-1 1 -1 1 1 -1 -1];
p=ones(1,S); %Pulso NRZ
m_upsampled=zeros(1,N*S); %alocar espaço e preencher com zeros
m_upsampled(1:S:end)=m;
s=filter(p,1,m_upsampled); %convolver com p e descartar as últimas amostras
subplot(431); ak_sampledsignalsplot(m,[],Tsym); xlabel(''); title('m_s(t)'); axis([0 (N)*Tsym -1.5 1.5])
ylabel('polar NRZ')
subplot(432); plot(tp,[zeros(1,S) p zeros(1,S)]); axis([-Tsym 2*Tsym -1.5 1.5]); title('p(t)')
hold on, plot(0:Ts:Tsym-Ts,p,'r.')
subplot(433); plot(t,s); title('s(t)'); axis([0 (N)*Tsym -1.5 1.5])

%NRZ unipolar
m=[0 1 0 1 1 0 0];
p=ones(1,S); %Pulso NRZ
m_upsampled=zeros(1,N*S); %alocar espaço e preencher com zeros
m_upsampled(1:S:end)=m;
s=filter(p,1,m_upsampled); %convolver com p e descartar as últimas amostras
subplot(434); ak_sampledsignalsplot(m,[],Tsym); xlabel(''); axis([0 (N)*Tsym -1.5 1.5])
ylabel('unipolar NRZ')
subplot(435); plot(tp,[zeros(1,S) p zeros(1,S)]); axis([-Tsym 2*Tsym -1.5 1.5]);
hold on, plot(0:Ts:Tsym-Ts,p,'r.')
subplot(436); plot(t,s); axis([0 (N)*Tsym -1.5 1.5])

%RZ polar
m=[-1 1 -1 1 1 -1 -1];
p=[ones(1,S/2) zeros(1,S/2)]; %Pulso RZ
m_upsampled=zeros(1,N*S); %alocar espaço e preencher com zeros
m_upsampled(1:S:end)=m;
s=filter(p,1,m_upsampled); %convolver com p e descartar as últimas amostras
subplot(437); ak_sampledsignalsplot(m,[],Tsym); xlabel(''); axis([0 (N)*Tsym -1.5 1.5])
ylabel('polar RZ')
subplot(438); plot(tp,[zeros(1,S) p zeros(1,S)]); axis([-Tsym 2*Tsym -1.5 1.5]);
hold on, plot(0:Ts:Tsym-Ts,p,'r.')
subplot(439); plot(t,s); axis([0 (N)*Tsym -1.5 1.5])

%Manchester
m=[-1 1 -1 1 1 -1 -1];
p=[ones(1,S/2) -ones(1,S/2)]; %Pulso Manchester
m_upsampled=zeros(1,N*S); %alocar espaço e preencher com zeros
m_upsampled(1:S:end)=m;
s=filter(p,1,m_upsampled); %convolver com p e descartar as últimas amostras
subplot(4,3,10); ak_sampledsignalsplot(m,[],Tsym); xlabel(''); axis([0 (N)*Tsym -1.5 1.5])
xlabel('t (s)'); ylabel('Manchester')
subplot(4,3,11); plot(tp,[zeros(1,S) p zeros(1,S)]); axis([-Tsym 2*Tsym -1.5 1.5]);
hold on, plot(0:Ts:Tsym-Ts,p,'r.')
xlabel('t (s)')
subplot(4,3,12); plot(t,s); axis([0 (N)*Tsym -1.5 1.5])
xlabel('t (s)')

x=get(gcf, 'Position'); %obter a posição da figura na tela
x(4)=floor(x(4)*1.4); %ajustar o tamanho tornando-o mais "alto"
set(gcf, 'Position',x);

writeEPS('linecodes');

clf

%NRZ polar
m=[-1 1 -1 1 1 -1 -1];
p=ones(1,S); %Pulso NRZ
m_upsampled=zeros(1,N*S); %alocar espaço e preencher com zeros
m_upsampled(1:S:end)=m;
s=filter(p,1,m_upsampled); %convolver com p e descartar as últimas amostras
subplot(331); ak_sampledsignalsplot(m,[],Tsym); xlabel(''); title('m_s(t)'); axis([0 (N)*Tsym -1.5 1.5])
ylabel('polar NRZ')
subplot(332); plot(tp,[zeros(1,S) p zeros(1,S)]); axis([-Tsym 2*Tsym -1.5 1.5]); title('p(t)')
hold on, plot(0:Ts:Tsym-Ts,p,'r.')
subplot(333); plot(t,s); title('s(t)'); axis([0 (N)*Tsym -1.5 1.5])

%Bipolar (também chamado de pseudoternário e inversão de marca alternada (AMI)
%tem memória, portanto é necessário gerar m adequadamente
m=zeros(1,N);
currentPolarity = 1; %inicializar com polaridade positiva
for i=1:N
    if bits(i)==1
        m(i)=currentPolarity;
        currentPolarity = -currentPolarity; %inverter para o próximo bit 1
        %o "else" não é necessário porque m(i) é inicializado como zero
    end
end
p=ones(1,S); %Pulso NRZ
m_upsampled=zeros(1,N*S); %alocar espaço e preencher com zeros
m_upsampled(1:S:end)=m;
s=filter(p,1,m_upsampled); %convolver com p e descartar as últimas amostras
subplot(334); ak_sampledsignalsplot(m,[],Tsym); xlabel(''); title('m_s(t)'); axis([0 (N)*Tsym -1.5 1.5])
ylabel('Bipolar')
subplot(335); plot(tp,[zeros(1,S) p zeros(1,S)]); axis([-Tsym 2*Tsym -1.5 1.5]); title('p(t)')
hold on, plot(0:Ts:Tsym-Ts,p,'r.')
subplot(336); plot(t,s); title('s(t)'); axis([0 (N)*Tsym -1.5 1.5])

%código de linha diferencial
initialValue = 1;
differentialBits = zeros(size(bits));
differentialBits(1) = xor(initialValue,bits(1));
N=length(bits);
for i=2:N
    differentialBits(i) = xor(differentialBits(i-1),bits(i));
end
%decodificar apenas por diversão
decodedBits=xor(differentialBits,[initialValue differentialBits(1:N-1)]);
errors = bits - decodedBits %devem ser todos zeros, indicando ausência de erros
m=2*(differentialBits-0.5); %transformar {0,1} para polar {-1,1}
p=ones(1,S); %Pulso NRZ
m_upsampled=zeros(1,N*S); %alocar espaço e preencher com zeros
m_upsampled(1:S:end)=m;
s=filter(p,1,m_upsampled); %convolver com p e descartar as últimas amostras
subplot(337); ak_sampledsignalsplot(m,[],Tsym); xlabel(''); title('m_s(t)'); axis([0 (N)*Tsym -1.5 1.5])
ylabel('Differential')
subplot(338); plot(tp,[zeros(1,S) p zeros(1,S)]); axis([-Tsym 2*Tsym -1.5 1.5]); title('p(t)')
hold on, plot(0:Ts:Tsym-Ts,p,'r.')
subplot(339); plot(t,s); title('s(t)'); axis([0 (N)*Tsym -1.5 1.5])

writeEPS('linecodesmemory');


%plotar PSDs
clear all
close all

Rb=6; %símbolos (bits neste caso) por segundo
Tsym=1/Rb; %período de símbolo
N=100;f=linspace(0,2*Rb,N);

thisSinc2 = sinc(f*Tsym).^2; %pré-calcular para eficiência
A=1; %amplitude do pulso para sinal de 1 Watt
polar=A^2*Tsym*thisSinc2;
A=sqrt(2); %amplitude do pulso para sinal de 1 Watt
unipolar=(1/4)*A^2*Tsym*thisSinc2;
clf
hold on
plot(f,polar,'b-x')
plot(f,unipolar,'r','linewidth',2)
T=0.5; ak_impulseplot(0.25,[],T,'color','r')
grid on
box on
xlabel('frequency (Hz)')
ylabel('Power Spectral Density (W/Hz)')
legend('Polar','Unipolar');
axis([-0.05 12 0 0.3])
writeEPS('psdlinecodes');

%Simulação de Monte Carlo para comparar com a expressão teórica
%gerar sinal NRZ polar
N=10000;
x=rand(1,N)>0.5;
x=2*(x-0.5);
oversampling=8;
p=ones(oversampling,1);
s=zeros(N*oversampling,1);
s(1:oversampling:end)=x;
s=filter(p,1,s);

%PSDs
clf
%Simulação de Monte Carlo para comparar com o teórico
%expressão para sinal NRZ polar binário
Rb=6; %símbolos (bits neste caso) por segundo
Tsym=1/Rb; %período de símbolo
N=100000; %número de símbolos
x=rand(1,N)>=0.5; %converter para amplitudes 0 ou 1
x=2*(x-0.5); %converter para amplitudes -1 ou 1
oversampling=8;
p=ones(oversampling,1);
s=zeros(N*oversampling,1);
s(1:oversampling:end)=x;
s=filter(p,1,s);
window=512; %comprimento da janela
noverlap=window/2; %número de amostras sobrepostas
fftsize=window; fs=oversampling*Rb;
%se você usar abaixo, o resultado fica deslocado em 3 dB:
%[P,f]=pwelch(s,window,noverlap,fftsize,fs,'onesided');
[P,f]=pwelch(s,window,noverlap,fftsize,fs,'twosided');
f=f(1:window/2); %f vai de 0 a fs...
P=P(1:window/2); %manter apenas de 0 a fs/2
plot(f,10*log10(P),'r');
polar=1^2*Tsym*sinc(f*Tsym).^2; %expressão teórica
polardB = 10*log10(polar);
hold on, plot(f,polardB,'b-x')
xlabel('frequency (Hz)')
ylabel('PSD (dBW / Hz)')
axis([0 20 -50 0])
grid
legend('Simulated','Theoretical');
writeEPS('psdspolar');

%cicloestacionário
snip_psd_cyclostationary %executar o código para definir os sinais
clf
%mesh(alphao,fo,Sx);
mesh (alphao,fo, Sx, 'EdgeColor', 'interp');
%surfl(alphao,fo,Sx);
%view(-37.5,60);
view([-65.5 56]);
%title('SCD estimate');
xlabel('\alpha (Hz)');
ylabel('spectral freq. f (Hz)');
zlabel('SCD Sx');
writeEPS('cyclostationary_scd','font12Only');

clf
plot(alphao,cyclicProfile);
xlabel('cycle frequency \alpha (Hz)');
ylabel('Cyclic profile');
writeEPS('cyclostationary_cyclic_prefix','font12Only');