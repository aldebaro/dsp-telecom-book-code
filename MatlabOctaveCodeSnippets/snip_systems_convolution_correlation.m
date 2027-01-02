x=(1:4)+j*(4:-1:1); %definir alguns sinais complexos como vetores linha, tais
y=rand(1,15)+j*rand(1,15); %que fliplr inverte a ordenação
%% Correlação via convolução
Rref=xcorr(x,y); %referência de uma correlação cruzada
xcorrViaConv=conv(x,conj(fliplr(y))); %use o segundo argumento
%% Convolução via correlação
Cref=conv(x,y); %referência de uma convolução
convViaXcorr=xcorr(x,conj(fliplr(y))); %usando o segundo argumento
%convViaXcorr=conj(fliplr(xcorr(conj(fliplr(x)),y))); %alternative
%% Garante que tenham o mesmo comprimento e compara os resultados
if length(x) ~= length(y) %este caso requer pós-processamento porque
    %xcorr assume que as sequências têm o mesmo comprimento e usa
    %preenchimento com zeros (zero-padding) caso contrário. Tratamos o efeito desses zeros:
    convolutionLength=length(x)+length(y)-1;
    correlationLength=2*max(length(x),length(y))-1;
    if length(x) < length(y) %zeros no final
        convViaXcorr = convViaXcorr(1:convolutionLength);
        xcorrViaConv = [xcorrViaConv zeros(1,correlationLength- ...
            length(xcorrViaConv))];
    elseif length(x) > length(y) %zeros no início
        convViaXcorr = convViaXcorr(end-convolutionLength+1:end);
        xcorrViaConv = [zeros(1,correlationLength- ...
            length(xcorrViaConv)) xcorrViaConv];
    end
end
ErroXcorr= max(abs(Rref - xcorrViaConv)) %calcular os erros máximos
ErroConv = max(abs(Cref - convViaXcorr)) %devem ser números pequenos
