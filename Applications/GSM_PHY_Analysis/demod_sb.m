function [BCC, PLM, FN, rx_burst] = demod_sb(r,start)
%demodular um burst de sincronismo. Use ak_mafi_sch para 
%filtragem casada e decodificação de Viterbi
%Formato de SB:
%3 bits de cauda | 39 dados | 64 sincronismo | 39 dados | 3 cauda | 8.25 guarda
%definido em gsm_setGlobalVariables.m
%syncSymbols é a sequência de treinamento de 64 símbolos usada em SB
global syncSymbols showPlots Lh

OSR = 4; %sobreamostragem

a = conj(r(start:start+150*OSR-1)); %não incluir o período de guarda

%eyediagram(real(a(2:end)),OSR)
%plot(real(a(2:OSR:end)),imag(a(2:OSR:end)),'x')

%o burst SCH tem uma sequência de treinamento mais longa do que o
%usado em rajadas (bursts) normais:
%TRAINING = [1 0 1 1 1 0 0 1 0 1 1 0 0 0 1 0 0 0 0 0 0 1 0 0 0 0 0 0 1 1 1 1 0 0 1 0 1 1 0 1 0 1 0 0 0 1 0 1 0 1 1 1 0 1 1 0 0 0 0 1 1 0 1 1];                                
%T_SEQ = T_SEQ_gen(TRAINING);

[ SYMBOLS , PREVIOUS , NEXT , START , STOPS ] = viterbi_init(Lh);

%[Y, Rhh] = ak_mafi_sch(a,Lh,T_SEQ,OSR);
[Y, Rhh] = ak_mafi_sch(a,Lh,syncSymbols,OSR);

%showPlots=1;
if showPlots==1
    plotframe2(Y)
    disp('SB. Press <ENTER>')
    pause
end

% Ajustar a fase de acordo com os requisitos do detector
% A fase está errada porque MAFI_SCH foi criado a partir de MAFI
% e expandido para uma sequência mais longa
Y = Y*-1i;

rx_burst = viterbi_detector(SYMBOLS,NEXT,PREVIOUS,START,STOPS,Y,Rhh);

%Os dois blocos de 39 bits cada
DATABITS1 = rx_burst(4:42); %pular 3 bits de cauda na frente
DATABITS2 = rx_burst(107:145); %pular 3 de cauda + 39 de dados + 64 de sincronismo = 106

%rx_block tem 25 bits
[rx_block,FLAG_SS,PARITY_CHK] = channel_dec_sch([DATABITS1 DATABITS2]);

BSIC = rx_block(3:8); %6 bits para identificar a BTS (BSIC)
%19 bits são usados para identificar o número do quadro (FN) da seguinte forma:
%=> 11 bits identificam o superquadro dentro do hiperquadro (1 hiperquadro = 2048 superquadros)
%=> 5 bits especificam o multiquadro dentro do superquadro (1 superquadro = 26 multiquadros de controle)
%=> 3 bits identificam o bloco de controle dentro do multiquadro de controle (1 multiquadro de controle = 5 blocos de controle)
T1   = [ rx_block(24) rx_block(9:16) rx_block(1:2)] * [1 2 4 8 16 32 64 128 256 512 1024]';
T2   = rx_block(19:23) * [1 2 4 8 16]';
T3M   = [ rx_block(25) rx_block(17:18)] * [1 2 4]';

BCC = BSIC(1:3) * [1 2 4]';
PLM = BSIC(4:6) * [1 2 4]';
FN = frame_nr(T3M, T2, T1);
