function encoded = ak_encodeSB(data)
%AK: A FAZER, LER pág. 23 da Referência GSM: TS/SMG-020503QR1
%ICS: 33.060.50 sobre o código de bloco

% CODIFICAÇÃO DE PARIDADE. TRÊS BITS DE VERIFICAÇÃO SÃO ADICIONADOS
% O GSM usa um código de bloco cíclico
if 0
    g = [1 0 1 1]; %polinômio gerador (AK: é o mesmo??)
    d = [sb_data zeros(1,10)]; %adicionar bits extras ???
    [q,r] = deconv(d,g); %fazer a divisão polinomial
    blockCodedData=mod(r,2);
else
    %sem fazer codificação, apenas adicionando zeros como bits de paridade
    blockCodedData=[data zeros(1,10)];
end

%De:
%http://www.rfwireless-world.com/Articles/gsm-control-channel-processing-through-physical-layer.html
%Codificador convolucional para fornecer 78 bits, igual ao processado para TCH/FS.
% CODIFICAÇÃO CONVOLUCIONAL DOS BITS DE DADOS ALEATÓRIOS. A CODIFICAÇÃO É
% DE ACORDO COM GSM 05.05
if 0 %usando funções da Mathworks
    %10011 - octal: 23
    %11011 - octal: 33
    trellis = poly2trellis(5,[23 33]);
    blockCodedData=blockCodedData(:); %torná-lo um vetor coluna
    % Criar um objeto System ConvolutionalEncoder
    hConvEnc = comm.ConvolutionalEncoder(trellis);
    encoded = step(hConvEnc,blockCodedData); % Codificar os dados.
    encoded = transpose(encoded);
else
    
    %Usará o mesmo que o GSMsim:
    register = zeros(1,4);
    data_seq = [register blockCodedData zeros(1,4)];
    enc_a = zeros(1,35);
    enc_b = zeros(1,35);
    encoded = zeros(1,78);
    
    for n=1:35,
        enc_a(n) = xor( xor( data_seq(n+4),data_seq(n+1) ), data_seq(n) );
        enc_temp = xor( data_seq(n+4),data_seq(n+3) );
        enc_b(n) = xor ( xor( enc_temp, data_seq(n+1) ), data_seq(n));
        encoded(2*n-1) = enc_a(n);
        encoded(2*n) = enc_b(n);
        clear enc_temp
    end
end