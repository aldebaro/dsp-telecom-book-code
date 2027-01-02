%Passo 2a - encontrar SCH
%Após identificar o FB, a próxima tarefa é encontrar o
%Burst SCH que segue o FCCH. Como a sobreamostragem
%o fator é OSR=4, o número de amostras a partir do início do FCCH
%para o próximo no multiquadro (início do SCH) é 156.25 x numTS x OSR
%= 5000 amostras, onde numTS=8 é o número de intervalos de tempo (time slots)
%e 156.25 é o número de períodos de símbolo em cada rajada (burst) e
%corresponde a 577 microssegundos. Temos que usar numTS acima
%porque este canal lógico é observado em um slot de tempo (TS) específico

%A estrutura assumida de 51-multiframe (há outras) que
%é observado em um intervalo de tempo (time slot) específico (digamos, TS0) de uma dada frequência é
%FSBBBBCCCCFSCCCCCCCCFSCCCCCCCCFSCCCCCCCCFSCCCCCCCCI
%Há um FB (identificado como F acima) a cada 10 bursts. Os bursts são
%separados por 5000 amostras, e 10 rajadas (bursts) = 50,000 amostras
numOfSamplesIn8TimeSlots=5000; %156.25 x numTS x OSR=5000 amostras, onde numTS=8 e OSR=4

if 0
%Vou desabilitar a primeira alternativa abaixo, que era a original
%% Primeira alternativa: tudo a partir do primeiro FB
disp('-------First alternative: all from first FB:')
increment = 10*numOfSamplesIn8TimeSlots; % número de amostras
counter = 1; %contar FCCHs começando pelo primeiro
sch_start=fcch_start+numOfSamplesIn8TimeSlots; %a partir do primeiro FCCH
for n=sch_start:increment:length(r)
    disp(['FCCH counter = ' num2str(counter) '. SCH start according to:']);
    disp(['FB alone is at sample ' num2str(n)]);
    sch_startViaSCH=find_sch(r,n);
    disp(['SCCH itself (oversample=4) is at sample '...
        num2str(sch_startViaSCH)]);
    counter = counter + 1;
end

if counter-1 ~= length(fcchStartCandidates)
    counter
    length(fcchStartCandidates)    
    warning('Strange error in logic: counter ~= length(fcchStartCandidates)');
end

end %if 0

allSCHStarts=zeros(1,length(fcchStartCandidates)); %armazena as primeiras amostras do SCH
%% Segunda alternativa: considerar todos os FBs detectados
disp('-------Second alternative: consider all detected FBs:')
for i=1:length(fcchStartCandidates)
    schStart=numOfSamplesIn8TimeSlots+oversampling*(fcchStartCandidates(i)-1)+1; %fcchStartCandidates foi obtido com sobreamostragem = 1
    disp(['FCCH counter = ' num2str(i) '. Oversampling=4. SCH start according to:']);
    disp(['FB alone is at sample ' ...
        num2str(schStart)]);    
    allSCHStarts(i)=find_sch(r,schStart); %encontrar SCH via correlação cruzada
    if allSCHStarts(i)==-1 
        if i ~= length(fcchStartCandidates)
            i
            length(fcchStartCandidates)
            error('Error in logic: i ~= length(fcchStartCandidates)')
        end
        allSCHStarts(end)=[]; %excluir este candidato
    else
        disp(['SCCH itself is at sample '...
        num2str(allSCHStarts(i))]);
    end
end

if showPlots == 1
    n=fcch_start+numOfSamplesIn8TimeSlots; %recalcular para o primeiro segmento
    [sync_burst_start,correlation,lag]=find_sch(r,n);
    a = r(n:n+610);
    clf
    subplot(3,1,1);
    L = length(a);
    ea = angle(a(1:L-1) .* conj(a(2:L)));
    fa = cumsum(ea);
    plot(fa);
    title('Received sequence');
    axis tight
    myAxis = axis;
    ylabel('Phase (rad)');
    
    subplot(3,1,2);
    L = length(syncSymbols);
    da=angle(syncSymbols(1:L-1).*conj(syncSymbols(2:L)));
    sa = cumsum(da);
    plot(sa);
    title('Pre-defined synchronism sequence');
    myAxis2 = axis;
    %fazer com que tenha a mesma abscissa do gráfico anterior
    axis([myAxis(1) myAxis(2) myAxis2(3) myAxis2(4)])
    xlabel('sample (n)')
    ylabel('Phase (rad)');
    
    subplot(3,1,3);
    plot(lag, abs(correlation));
    xlabel('lag')
    ylabel('Cross-correlation');
    axis tight
end