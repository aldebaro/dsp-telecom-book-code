function [Y, Rhh] = ak_mafi_sch(r,L,T_SEQ,OSR)
%
% AK_MAFI_SCH: Estima o impulso do canal, executa bit
% sincronização, filtragem casada e conversão descendente (downconversion)
% à taxa de baud. Assume que o burst é uma sincronização
% burst (não é um burst normal).
%
% SINTAXE:   [y, Rhh] = ak_mafi_sch(r,Lh,T_SEQ,OSR)
%
% ENTRADAS:r Representação complexa em banda base do recebido
%          Sinal modulado em GMSK
% 	    Lh O comprimento estimado do filtro casado
%          resposta ao impulso medida em durações de símbolos.
%          Não pode ser maior que 4 por causa do
%          propriedades da autocorrelação do GSM
%          sequência de treinamento.
% 	    T_SEQ Uma representação modulada em MSK dos 26
%          bits de comprimento da sequência de treinamento usada no
%          rajada normal, isto é, a sequência de treinamento usada
%          na geração de r
%       OSR Razão de sobreamostragem, definida como F_s/Rsym.
%
% SAÍDAS:
%       Y  Representação em banda base complexa do
%          sinal recebido após filtro casado e conversão descendente (down-conversion)
%          sinal
%
%       Rhh  Autocorrelação do canal estimado
%            resposta ao impulso. O formato é uma unidade Lh+1
%            vetor coluna longo começando com Rhh[0],
%            e terminando com Rhh[Lh]. Com valores complexos.
%
% AVISOS: A estimação de canal é baseada nos 16 mais
%           apenas os bits centrais da sequência de treinamento
%
% AUTOR:    Jan H. Mikkelsen / Arne Norre Ekstrøm
% EMAIL:    hmi@kom.auc.dk / aneks@kom.auc.dk
% Modificado por Aldebaro, nov. 2010.

DEBUG=0;

% ESCOLHER OS 16 BITS CENTRAIS [ B | C | A ] COMO COMPROMISSO
% E REALIZAR CONJUGAÇÃO COMPLEXA
%
%T16 = conj(T_SEQ(6:59)); %from 21 to 59

% EXTRAIR A PARTE RELEVANTE DO SINAL RECEBIDO. USANDO
% TEMPOS DE GUARDA COMO DIRETRIZES IMPLICAM EXTRAIR A PARTE
% INICIANDO APROXIMADAMENTE EM 10 Tb's ANTES DOS 16 MAIS
% BITS DA SEQUÊNCIA DE TREINAMENTO CENTRAL E TERMINANDO APROXIMADAMENTE
% 10 Tb DEPOIS. ASSUME-SE QUE OS BURSTS TENDEM A ESTAR CENTRALIZADOS EM
% UM FLUXO DE AMOSTRAS.
% Existem outras sequências de treinamento, mas este código
% assume a de 26 bits. Valores maiores de GUARD
% pode ser usado para sequências de treinamento mais longas do SCH.
GUARD = 10;
if 1
    %não usar toda a rajada (burst):
    center_r=round(length(r)/2);
    start_sub=center_r-(GUARD+27)*OSR; %8 a 27
    end_sub=center_r+(GUARD+27)*OSR; %8 a 27
else
    % VOCÊ PODE QUERER HABILITAR ISSO PARA DEPURAÇÃO ESPECIAL
    %Usa todo o burst e sobrescreve os valores anteriores
    %isto pode causar acesso fora dos limites do array em (fim de arquivo):
    %Y(n) = r_extended(aa:bb)*h_est'; %matched filtering
    start_sub=1;
    end_sub=length(r);
end
r_sub = r(start_sub:end_sub); 

if DEBUG,
    % DEPURAÇÃO, VERIFICA SE EXTRAÍMOS A PARTE CORRETA
    count=1:length(r);
    plot(count,real(r));
    plug=start_sub:end_sub;
    hold on;
    plot(plug,real(r_sub),'r')
    hold off;
    title('Real part of r and r_sub (red)');
    pause;
end

%supor a sequência de treinamento para rajadas SCH:
SYNCBITS = [1, 0, 1, 1, 1, 0, 0, 1, 0, 1, 1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 0, 0, 1, 0, 1, 1, 0, 1, 0, 1, 0, 0, 0, 1, 0, 1, 0, 1, 1, 1, 0, 1, 1, 0, 0, 0, 0, 1, 1, 0, 1, 1];
syncseq = T_SEQ_gen(SYNCBITS);
T16 = conj(syncseq(6:59)); %chamado T16, mas agora mais longo

%Estimar a correlação cruzada entre r_sub e T16.
%Note que r_sub está sobreamostrado por OSR enquanto T16 é
%na taxa de símbolo. Portanto, use apenas cada OSR-ésima amostra de
%o burst recebido
%Pré-alocar espaço:
crossCorrelation = zeros(1,length(r_sub)-OSR*length(T16));
for n = 1:length(crossCorrelation),
    %crossCorrelation(n)=r_sub(n:OSR:n+15*OSR)*T16.';
    %chan_est(n)=T16 * conj(r_sub(n:OSR:n+(length(T16)-1)*OSR));
    crossCorrelation(n)=r_sub(n:OSR:n+(length(T16)-1)*OSR)*T16.';    
end

if DEBUG,
    plot(abs(crossCorrelation));
    title('The absolute value of the correlation');
    pause;
end

%Normalizar por 16, que é o pico da autocorrelação
%função para T16. O array chan_est contém o 
%canal estimado, mas é necessário encontrar seu início
%e fim
chan_est = crossCorrelation./54; %16 a 54

%Usa uma janela deslizante para calcular a potência e localizar
%a função de transferência do canal. Buscar pela energia máxima.
WL = OSR*(L+1); % janela de comprimento OSR*(L+1)
instantaneousPower = abs(chan_est).^2;
windowEnergy = zeros(1,length(instantaneousPower)-(WL-1));
for n = 1:(length(instantaneousPower)-(WL-1)),
    windowEnergy(n) = sum(instantaneousPower(n:n+WL-1));
end

if DEBUG,    
    plot(windowEnergy); %MOSTRA A ESTIMATIVA de energia
    title('The energy per window');
    pause;
end

%Assume-se que a janela com energia máxima tenha o
%pico da função de autocorrelação. Além disso, o procedimento
%permite realizar a sincronização por meio do pico de h_est
[peak, sync_w] = max(windowEnergy);
h_est = chan_est(sync_w:sync_w+WL-1);
[peak, sync_h] = max(abs(h_est));
sync_T16 = sync_w + sync_h - 1;

if DEBUG,
    plot(abs(h_est));
    title('Absolute value of extracted impulse response');
    pause;
end

%Para um burst normal (veja ak_mafi.m), teríamos 
% uma SEQUÊNCIA DE TREINAMENTO, QUE TEM 3+57+1+6=67 BITS NO
% BURST. ISTO É, TERÍAMOS QUE sync_T16 É IGUAL AO PRIMEIRO 
% AMOSTRA NO BIT NÚMERO 67. Agora, para o burst de sincronismo:
% QUEREMOS USAR A PRIMEIRA AMOSTRA DA RESPOSTA AO IMPULSO,
% E AS AMOSTRAS CORRESPONDENTES DO SINAL RECEBIDO.
% A VARIÁVEL sync_w DEVE CONTER O INÍCIO DO
% PARTE USADA DA SEQUÊNCIA DE TREINAMENTO, QUE É 3+39+6=48
% BITS NO BURST. ISTO É, TEMOS QUE sync_T16
% É IGUAL À PRIMEIRA AMOSTRA NO BIT NÚMERO 47.
% Note que é 48, enquanto ak_mafi usou 66 (67-1)
burst_start = (start_sub + sync_T16-1)-(OSR * 48 + 1) + 1;

% COMPENSANDO O ATRASO DE 2 Tb INTRODUZIDO NO GMSK
% MODULADOR. CADA BIT É ESTENDIDO POR UM PERÍODO DE 3 Tb
% COM SEU VALOR MÁXIMO NO ÚLTIMO PERÍODO DE BIT. PORTANTO, 
% burst_start ESTÁ DESLOCADO POR 2 * OSR.
burst_start = burst_start - 2*OSR + 1;

% CALCULAR AUTOCORRELAÇÃO DO IMPULSO DO CANAL
% RESPOSTA. A CONVERSÃO DESCENDENTE (DOWN-CONVERSION) É REALIZADA depois
R_temp = xcorr(h_est);
pos = (length(R_temp)+1)/2;
Rhh=R_temp(pos:OSR:pos+L*OSR);

% EXECUTAR A FILTRAGEM CASADA PROPRIAMENTE DITA:

% UM ÚNICO ZERO É INSERIDO À FRENTE DE r, POIS HÁ
% UM NÚMERO IGUAL DE AMOSTRAS EM r_sub, NÃO PODEMOS TER TOTAL 
% CERTO QUAL LADO DO MEIO É ESCOLHIDO, ASSIM UM
% UMA AMOSTRA EXTRA É NECESSÁRIA PARA EVITAR ULTRAPASSAR OS LIMITES DO array.
m = length(h_est)-1; %número de amostras zero extras
GUARDmf = (GUARD+1)*OSR;
r_extended=[zeros(1,GUARDmf) r zeros(1,m) ...
    zeros(1,GUARDmf)];

% LEMBRE-SE DE QUE O OPERADOR ' NO MATLAB FAZ CONJUGAÇÃO
Y = zeros(1,148); %pré-aloca espaço em memória
for n=1:148
    aa=GUARDmf+burst_start+(n-1)*OSR; %amostra inicial
    bb=GUARDmf+burst_start+(n-1)*OSR+m; %amostra final
    if bb > length(r_extended) || aa > length(r_extended) || ...
            aa < 1 || bb < 1
        aa
        bb
        figure
        plot(abs(crossCorrelation));
        title('The absolute value of the correlation');
        error('Could not find SCH burst start!')
    end
    Y(n) = r_extended(aa:bb)*h_est'; %filtragem casada
end
