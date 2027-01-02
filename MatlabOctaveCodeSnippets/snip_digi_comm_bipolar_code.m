bits=[0 1 0 1 1 0 0]; %bits a serem transmitidos
N=length(bits); %número de bits
m=zeros(1,N); %pré-alocar espaço para os símbolos
currentPolarity = 1;%suposição: polaridade positiva primeiro
for i=1:N %laço sobre os bits
    if bits(i)==1
        m(i)=currentPolarity;
        currentPolarity = -currentPolarity; %inverter 
    end %não há necessidade de "else": m(i) é inicializado como zero
end

