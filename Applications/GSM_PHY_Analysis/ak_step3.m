%ak_step3_v2 - Decodificação de canal para rajadas (bursts) normais (BCCH e CCCH)
%No multiquadro de 51 quadros, após um SB há BCCH ou CCCH
%Os "dados" abaixo são um BCCH ou CCCH.
global debugWithArtificialFile

verbosity = 0;
L = length(r); %número total de amostras
%AK: não usando abaixo, mas não sei o que subtrair 10 amostras!
%offset = first_data_burst_start - 10;

N=floor(L/numOfSamplesIn8TimeSlots);
disp(['There are ' num2str(N) ' frames in this signal'])

rx_data_matrix1=zeros(4,114); %espaço para dados (114 bits) de 4 bursts
for i=1:length(allSCHStarts)
    schStart=allSCHStarts(i);
    [BCC, PLM, FN, rx_burst] = demod_sb(r',schStart); %decodificar burst
    if debugWithArtificialFile==1
        if ~isequal(rx_burst, sb_tx_burst) %assumindo SB dado e fixo
            error('~isequal(rx_burst, sb_tx_burst)')
        end
    end
    thisSCHFNmod51=mod(FN,51); %para verificar a posição relativa no multiquadro
    %cada SB é seguido por BBBBCCCC (primeiro SB no multiquadro) ou CCCCCCCC
    for blockNumber=1:2
        blockStart=schStart+numOfSamplesIn8TimeSlots+...
            (blockNumber-1)*4*numOfSamplesIn8TimeSlots;
        for n=1:4 %um bloco (BCCH ou CCCH) possui 4 rajadas (bursts)
            % Calcular o início e o fim do próximo burst
            burst_start = blockStart + (n-1) * numOfSamplesIn8TimeSlots;
            burst_end   = burst_start + 599;
            % Sai se não estiver no arquivo
            if burst_end > L
                break
            end
            if verbosity > 1
                % Plotar a rajada (burst)
                plotframe2((r(burst_start:burst_end)))
            end
            %Demodular
            frame_number = FN+4*(blockNumber-1)+n;
            %frame_number = (first_data_burst_frame_number + (n-1) + 4 * (m-1) + 10 * (k-1));
            rx_burst = demod_nb(r',burst_start); %demodular um burst normal
            if debugWithArtificialFile==1
                if ~isequal(rx_burst, nb_tx_burst) %assumindo SB dado e fixo
                    error('~isequal(rx_burst, nb_tx_burst)')
                end
            end
            
            %Deve armazenar dados de 4 rajadas (bursts) antes de termos uma mensagem completa
            %rx_burst tem 148 bits e DeMUX retorna 114 bits de dados
            %(incluindo os bits de roubo (stealing bits))
            rx_data_matrix1(n,:)=DeMUX(rx_burst);
            %pause
        end
        
        % Evitar mensagens de erro se sairmos do laço for
        if burst_end < L
            rx_enc=deinterleave( [ rx_data_matrix1 ; rx_data_matrix1 ] );
            [rx_block1,FLAG_SS,PARITY_CHK]=channel_dec_sacch(rx_enc);
            check_parity_sacch(rx_block1, PARITY_CHK);
            frame_number_mod_51 = mod(frame_number, 51);
            %o número do quadro (FN) começa em 0, que é o FB, então SB é
            %1 e o fim do BCCH se FN=5
            if frame_number_mod_51 == 5
                if thisSCHFNmod51 ~= 1
                    error('Error in logic: thisSCHFNmod51 ~= 1')
                end
                disp(['FN=' num2str(frame_number) ' is BCCH'])
            else
                disp(['FN=' num2str(frame_number) ' is CCCH'])
            end
            if verbosity > 1
                message=view_oct(rx_block1) %exibir bits decodificados
            end
            %pause
        end
    end
end
