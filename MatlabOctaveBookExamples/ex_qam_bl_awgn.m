%Gerar um QAM e recuperar suas duas componentes
clear all, close all
awgn = 0; %adicionar ruído AWGN se 1
useSqrtRaisedCosine = 0; %use um rcosine normal ou raiz quadrada (sqrt)
rand('twister',0); %permitir reproduzir resultados
M=16; %número de símbolos
c=ak_qamSquareConstellation(M); %Const. QAM
S=1000; %número de símbolos
ind=floor(4*rand(1,S))+1; %número de índices
sym=c(ind); %sequência de símbolos aleatórios
L=8; %fator de sobreamostragem
x=zeros(1,S*L); %pré-aloca espaço em memória
x(1:L:end)=sym; %completar a operação de upsampling
if useSqrtRaisedCosine==1
    p=ak_rcosine(1,L,'fir/sqrt',0.5,10); %raiz quadrada de rcosine
else
    p=ak_rcosine(1,L,'fir/normal',0.5,10); %cosseno elevado
end
y=conv(p,x); %convolução pelo pulso formatador
%verificar se há ISI zero neste ponto
 zz=y(1:L:end);
 plot(real(zz),imag(zz),'x','markersize',20); pause
%modular por portadora em pi/2 rad que corresponde a Fs/4
n=0:length(y)-1;
z=real(y .* exp(j*pi/2*n)); %sinal transmitido
if awgn == 1 %impor AWGN
    SNRdB = 10; %relação sinal-ruído desejada em dB
    SNR=10^(0.1*SNRdB); %SNR em escala linear
    noisePower = mean(abs(z).^2)/SNR; %potência do ruído
    %gerar ruído complexo, observe que é noisePower/2
    complexNoise = sqrt(noisePower/2)*(randn(size(z))+...
        j*randn(size(z)));
    r = z + complexNoise; %adicionar ruído
    %estimar SNR
    SNRactual=10*log10(mean(abs(z).^2)/mean(abs(complexNoise).^2))
else
    r = z;  %sem ruído
end
%agora executar a demodulação:
ri = r .* (2*cos(pi/2*n)); %componente em fase
rq = -r .* (2*sin(pi/2*n)); %componente em quadratura
if useSqrtRaisedCosine==1
    %usando o filtro formatador como filtro receptor
    %neste caso, p deve ser um cosseno levantado raiz quadrada
    b=conj(fliplr(p));
else
    %fazer um FIR com a mesma ordem do filtro formatador
    %e usar uma frequência de corte de pi/2 rad
    b=fir1(length(p)-1,0.5);
    %b=conj(fliplr(p)); %should not be used here
end
ri = conv(b,ri); %filtrar as duas componentes para eliminar
rq = conv(b,rq); %os termos no dobro da frequência da portadora
ybb=ri + j * rq; %recompor a envoltória complexa em banda base
%remover o transitório devido aos filtros:
ybb(1:floor(length(p)/2)+floor(length(b)/2))=[];
firstSample = 1; %primeira amostra para começar a obter os símbolos
%ys=ybb(firstSample:L:end); %sample at the symbol rate
ys=ybb(firstSample:L:L*S); %amostrar S símbolos, taxa de bauds

subplot(211)
plot(real(ys),imag(ys),'x'); %constelação transmitida
hold on
plot(real(sym),imag(sym),'or'); %constelação recebida
%se houver um símbolo em (0,0), isso se deve aos transitórios do filtro
axis equal %fazer a constelação em um quadrado
title('Constellations');
subplot(212)
ys=ys(1:length(sym)); %fazer ys ter o mesmo tamanho de sym
plot(abs(sym(5:end)-ys(5:end)).^2) %comparar os sinais
title('Power of the error signal due to filtering')