%% Codificação diferencial no transmissor
bits=[0 1 0 1 1 0 0] %bits a serem transmitidos
N=length(bits); %número de bits
initialValue = 1; %supor que o bit inicial é 1
differentialBits=zeros(size(bits)); %pré-aloca espaço em memória
differentialBits(1)=xor(initialValue,bits(1)); %inicializar
for i=2:N %para todos os outros bits
   differentialBits(i)=xor(differentialBits(i-1),bits(i));
end
m=2*(differentialBits-0.5); %converter {0,1} para {-1,1}
%% Decodificação diferencial no receptor
mHat=m; %supor ausência de erros: sem ruído e decodificação perfeita no receptor
differentialBitsHat=(mHat+1)/2; %converter polar {-1,1} para {0,1} 
%Usa ~initialValue para impor um erro em initialValue (primeiro bit)
decodedBits=xor(differentialBitsHat,[~initialValue ...
    differentialBitsHat(1:N-1)])
errors = bits - decodedBits %isto é tudo zeros se não ocorrerem erros