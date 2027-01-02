function write_complex_binary(file_name, complex_signal)
% uso: write_complex_binary(file_name, complex_signal)
%
%   Salvar em um arquivo o vetor de amostras complexas dado como 'complex_signal'
%   chamado 'file_name', usa o formato específico utilizado pelo gnuradio.
% Written by Joary, LaPS, UFPA, 2014.

% Criar vetor a ser gravado
vec_length = 2*length(complex_signal);
write_vec = zeros(1, vec_length);

% Organizar dados a serem transmitidos
write_vec(1:2:vec_length) = real(complex_signal);
write_vec(2:2:vec_length) = imag(complex_signal);

% Grava os dados no arquivo
f = fopen(file_name, 'wb');
fwrite(f, write_vec, 'float32');
fclose(f);

