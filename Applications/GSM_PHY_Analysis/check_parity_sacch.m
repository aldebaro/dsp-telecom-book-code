function check_parity_sacch(rx_block, PARITY_CHK)
% function check_parity_sacch(rx_block, PARITY_CHK)
%AK realizar decodificação em blocos
g = [1 0 0 0 0 0 0 0 0 0 0 0 0 0 1 0 0 1 0 0 0 0 0 1 0 0 0 0 0 0 0 0 0 0 0 0 0 1 0 0 1];
d = [rx_block PARITY_CHK];
[q,re] = deconv(d,g);

L = length(re);
out = abs(re(L-39:L)); %tomar 40 valores inteiros
checkSum=sum(mod(out,2)); %verificar quantos são números ímpares
if checkSum == 40
    disp('Checksum correct!');
else
    disp(['Checksum error (not 40, but ' num2str(checkSum) ')']);
end

if 0 %este é o código antigo, meio estranho
    for n = 1:length(out),
        if ceil(out(n)/2) ~= floor(out(n)/2)
            out(n) = 1;
        else
            out(n) = 0;
        end
    end
    if sum(out) ~= checkSum %testado e são os mesmos valores
        error('sum(out) ~= checkSum');
    end
end
