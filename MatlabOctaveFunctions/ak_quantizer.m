function [x_q,x_i]=ak_quantizer(x,delta,b)
% function [x_q,x_i]=ak_quantizer(x,delta,b)
%Esta função assume que o quantizador aloca 2^(b-1) níveis para
%valores de saída negativos, um nível para o "zero" e 2^(b-1)-1 para 
%valores positivos. Consulte ak_quantizer2.m para uma alocação mais flexível.
%A saída x_i terá números negativos e positivos, o que 
%correspondem à codificação da saída do quantizador em complemento de dois.
x_i = x / delta; %níveis do quantizador
x_i = round(x_i); %inteiro mais próximo
x_i(x_i > 2^(b-1) - 1) = 2^(b-1) - 1; %impor máximo 
x_i(x_i < -2^(b-1)) = -2^(b-1); %impor mínimo
x_q = x_i * delta;  %saída quantizada e decodificada
