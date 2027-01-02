Xmin=-1; Xmax=3; %valores mínimo e máximo adotados
b=2; %número de bits do quantizador
M=2^b; %número de níveis de quantização
delta=abs((Xmax-Xmin)/(M-1)); %passo de quantização
QuantizerLevels=Xmin + (0:M-1)*delta %valores de saída
isZeroRepresented = find(QuantizerLevels==0); %é 0 ali?
if isempty(isZeroRepresented) %zero ainda não está representado
    Mneg=sum(QuantizerLevels<0); %número de negativos
    Xmin = -Mneg*delta; %atualizar o valor mínimo
    NewQuantizerLevels = Xmin + (0:M-1)*delta %novos valores
end

