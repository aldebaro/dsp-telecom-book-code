function [M, TIME,sfreq,bitres,gain,zerovalue] = ak_rddata(PATH, FILENAME, SAMPLES2READ, shouldPlot)
% AK: Use SAMPLES2READ = inf para ler todas as amostras
%
% Este programa lê dados de ECG que estão salvos no formato 212.
% (por exemplo, 100.dat de MIT-BIH-DB, cu01.dat de CU-DB,...)
% Os dados são exibidos em uma figura juntamente com as anotações.
% As anotações são salvas no vetor ANNOT, o correspondente
% tempos (em segundos) são salvos no vetor ATRTIME.
% As anotações são salvas como números, o significado dos números pode
% ser encontrado na tabela de códigos "ecgcodes.h" disponível em www.physionet.org.
%
% ANNOT contém apenas as informações mais importantes, que são exibidas
% com o programa rdann (disponível em www.physionet.org) na 3ª linha.
% As linhas da 4ª à 6ª não são salvas em ANNOT.
%
%
%      created on Feb. 27, 2003 by
%      Robert Tratnig (Vorarlberg University of Applied Sciences)
%      (email: rtratnig@gmx.at),
%
%      o algoritmo é baseado em um programa escrito por
%      Klaus Rheinberger (University of Innsbruck)
%      (email: klaus.rheinberger@uibk.ac.at)
%
% -------------------------------------------------------------------------
%clc; clear all;

%------ ESPECIFICAR DADOS -------------------------------------------------
%PATH= 'M:\Profile\Desktop2k\MIT_CD\mitdb'; % path, where data are saved
%PATH= '.';
HEADERFILE= [FILENAME '.hea'];      % arquivo de cabeçalho em formato de texto
ATRFILE= [FILENAME '.atr'];         % arquivo de atributos em formato binário
DATAFILE= [FILENAME '.dat'];         % arquivo de dados
%SAMPLES2READ=inf;         % number of samples to be read
% no caso de mais de um sinal:
% 2*SAMPLES2READ amostras são lidas

%------ CARREGAR DADOS DO CABEÇALHO ---------------------------------------
fprintf(1,'\\n$> WORKING ON %s ...\n', HEADERFILE);
signalh= fullfile(PATH, HEADERFILE);
fid1=fopen(signalh,'r');
z= fgetl(fid1);
A= sscanf(z, '%*s %d %d %d',[1,3]);
nosig= A(1);  % número de sinais
sfreq=A(2);   % taxa de amostragem dos dados
clear A;
for k=1:nosig
    z= fgetl(fid1);
    A= sscanf(z, '%*s %d %d %d %d %d',[1,5]);
    dformat(k)= A(1);           % formato; aqui apenas 212 é permitido
    gain(k)= A(2);              % número de inteiros por mV, isto é, 1/delta
    bitres(k)= A(3);            % bitresolution (número de bits por amostra)
    zerovalue(k)= A(4);         % valor inteiro do ponto zero do ECG
    firstvalue(k)= A(5);        % primeiro valor inteiro do sinal (para testar erros)
end;
fclose(fid1);
clear A;

%------ CARREGAR DADOS BINÁRIOS -------------------------------------------
if dformat~= [212,212], error('this script does not apply binary formats different to 212.'); end;
signald= fullfile(PATH, DATAFILE);            % dados no formato 212
fid2=fopen(signald,'r');
A= fread(fid2, [3, SAMPLES2READ], 'uint8')';  % matriz com 3 linhas, cada uma com 8 bits, = 2*12bit
[actualNumSamples temp]=size(A); %ak
if (actualNumSamples < SAMPLES2READ)
    SAMPLES2READ = actualNumSamples;
    disp([num2str(actualNumSamples) ' samples were read']);
end

fclose(fid2);
M2H= bitshift(A(:,2), -4);
M1H= bitand(A(:,2), 15);
PRL=bitshift(bitand(A(:,2),8),9);     % bit de sinal
PRR=bitshift(bitand(A(:,2),128),5);   % bit de sinal
M( : , 1)= bitshift(M1H,8)+ A(:,1)-PRL;
M( : , 2)= bitshift(M2H,8)+ A(:,3)-PRR;
if M(1,:) ~= firstvalue, error('inconsistency in the first bit values'); end;
switch nosig
    case 2
        M( : , 1)= (M( : , 1)- zerovalue(1))/gain(1);
        M( : , 2)= (M( : , 2)- zerovalue(2))/gain(2);
        TIME=(0:(SAMPLES2READ-1))/sfreq;
    case 1
        M( : , 1)= (M( : , 1)- zerovalue(1));
        M( : , 2)= (M( : , 2)- zerovalue(1));
        M=M';
        M(1)=[];
        sM=size(M);
        sM=sM(2)+1;
        M(sM)=0;
        M=M';
        M=M/gain(1);
        TIME=(0:2*(SAMPLES2READ)-1)/sfreq;
    otherwise  % este caso não apareceu até agora!
        % aqui M tem que estar ordenado!!!
        disp('Sorting algorithm for more than 2 signals not programmed yet!');
end;
clear A M1H M2H PRR PRL;
fprintf(1,'\\n$> LOADING DATA FINISHED \n');

%------ CARREGAR DADOS DE ATRIBUTOS ---------------------------------------
atrd= fullfile(PATH, ATRFILE);      % arquivo de atributos com dados de anotação
fid3=fopen(atrd,'r');
useAnnotation = 0;
if (fid3 ~= -1)
    useAnnotation = 1;
    A= fread(fid3, [2, inf], 'uint8')';
    fclose(fid3);
    ATRTIME=[];
    ANNOT=[];
    sa=size(A);
    saa=sa(1);
    i=1;
    while i<=saa
        annoth=bitshift(A(i,2),-2);
        if annoth==59
            ANNOT=[ANNOT;bitshift(A(i+3,2),-2)];
            ATRTIME=[ATRTIME;A(i+2,1)+bitshift(A(i+2,2),8)+...
                bitshift(A(i+1,1),16)+bitshift(A(i+1,2),24)];
            i=i+3;
        elseif annoth==60
            % nada a fazer!
        elseif annoth==61
            % nada a fazer!
        elseif annoth==62
            % nada a fazer!
        elseif annoth==63
            hilfe=bitshift(bitand(A(i,2),3),8)+A(i,1);
            hilfe=hilfe+mod(hilfe,2);
            i=i+hilfe/2;
        else
            ATRTIME=[ATRTIME;bitshift(bitand(A(i,2),3),8)+A(i,1)];
            ANNOT=[ANNOT;bitshift(A(i,2),-2)];
        end;
        i=i+1;
    end;
    ANNOT(length(ANNOT))=[];       % última linha = EOF (=0)
    ATRTIME(length(ATRTIME))=[];   % última linha = EOF
    clear A;
    ATRTIME= (cumsum(ATRTIME))/sfreq;
    ind= find(ATRTIME <= TIME(end));
    ATRTIMED= ATRTIME(ind);
    ANNOT=round(ANNOT);
    ANNOTD= ANNOT(ind);
end

if shouldPlot == 1
    %------ EXIBIR DADOS ------------------------------------------------------
    figure(1); clf, box on, hold on
    plot(TIME, M(:,1),'r');
    if nosig==2
        plot(TIME, M(:,2),'b');
    end;
    if useAnnotation == 1
        for k=1:length(ATRTIMED)
            text(ATRTIMED(k),0,num2str(ANNOTD(k)));
        end;
    end
    xlim([TIME(1), TIME(end)]);
    xlabel('Time (s)'); ylabel('Voltage (mV)');
    string=['ECG signal ',DATAFILE];
    title(string);
    fprintf(1,'\\n$> DISPLAYING DATA FINISHED \n');
end
% -------------------------------------------------------------------------
fprintf(1,'\\n$> ALL FINISHED \n');