function x = read_complex_binary(fileName, maxNumOfSamples)
%Lê sinal complexo gravado como arquivo binário.
%O arquivo contém valores float little-endian, real e imaginário
%intercalados: xreal[0],ximag[0],xreal[1],ximag[1],xreal[2],ximag[2]..
%Retorna como vetor coluna.
%maxNumOfSamples é o número máximo de amostras complexas.
%Se maxNumOfSamples não for especificado, todas as amostras são lidas.
if (nargin < 2)
    maxNumOfSamples = Inf;
end
fp = fopen (fileName, 'rb');
if (fp < 0)
    error(['Could not open ' fileName]);
else
    t = fread (fp, [2, maxNumOfSamples], 'float');    
    x = t(1,:) + t(2,:)*1i;
    x=x(:); %torná-lo um vetor coluna
end
fclose (fp);