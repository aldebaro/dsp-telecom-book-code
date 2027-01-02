%Passo 2b - decodificar o burst SCH
%Acrônimos:
%BCC - Código de Cor da Estação Base (Base Station Color Code)
%PLM - Rede móvel terrestre pública
%FN - Número do Quadro (Frame Number). Para cada rajada (burst), o FN é incrementado
%de 1 em 1 até atingir 8 * 26 * 51 * 2048 são reinicializações
%com 1 novamente. Usar FN módulo 51 permite inferir se o
%a rajada (burst) atual está no início de um multiquadro-51.

thisBCC=NaN; %inicializar
thisPLM=NaN;
for i=1:length(allSCHStarts)
    schStart=allSCHStarts(i);
    [BCC, PLM, FN] = demod_sb(r',schStart); %decodificar burst
    thisFNmod51=mod(FN,51); %para verificar a posição relativa no multiquadro
    if i==1 %primeira iteração
        %No multiquadro de 51 quadros, após um SB há BCCH ou CCCH
        %Os "dados" abaixo são um BCCH ou CCCH
        first_data_burst_start = schStart + numOfSamplesIn8TimeSlots;
        first_data_burst_frame_number = FN + 1;
        %gravar BCC e PLM
        thisBCC=BCC;
        thisPLM=PLM;
        disp(['Base Station Color Code, BCC = ' num2str(thisBCC)])
        disp(['Public land mobile net., PLM = ' num2str(thisPLM)])
        disp('SCH frame numbers (FN), which start with FN=0 for the frequency burst:');
    else %verificar algumas coisas que estamos assumindo
        if thisBCC~=BCC
            warning(['BCC changed to = ' num2str(BCC)])
        end
        if thisPLM~=PLM
            warning(['PLM changed to = ' num2str(PLM)])
        end
        %considere a sequência 1,11,21,31,41,1,11...
        if thisFNmod51-previousFNmod51 ~= 10 && thisFNmod51-previousFNmod51 ~= -40
            thisFNmod51
            previousFNmod51
            warning('thisFNmod51-previousFNmod51 ~= 10')
        end
    end
    disp(['FN=' num2str(FN) ', mod(FN,51)=' num2str(thisFNmod51) ...
        ', mod(FN,26)=' num2str(mod(FN,26))])
    previousFNmod51=thisFNmod51; %preparar para a próxima iteração
end


% for i=(fcch_start+5000):50000:length(r)
%     [BCC, PLM, FN] = demod_sb(r',i); %decode burst
%     disp(['Base Station Color Code, BCC = ' num2str(BCC)])
%     disp(['Public land mobile net., PLM = ' num2str(PLM)])
%     disp(['Frame Number, FN = ' num2str(FN)])
%     disp(['FN modulo 51 = ' num2str(mod(FN,51)) ...
%         ' and FN modulo 26 = ' num2str(mod(FN,26))])
%     if first_data_burst_start == 0
%         first_data_burst_start = sync_burst_start + 5000;
%         first_data_burst_frame_number = FN + 1;
%     end
% end
