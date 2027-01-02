%Calcula a autocorrelação não escalonada R(lag) de x
x=[1+1j 2 3 4]; %definir algum vetor x para testar o código
N=length(x); %número de valores não nulos do sinal
%% Opção 1) x(n+lag)*conj(x(n))
R=zeros(1,N); %espaço para defasagem (lag=0,1,...N-1)
R(1)=sum(abs(x).^2); %R(0) é a energia
for lag=1:N-1 %para cada defasagem (lag) positiva
    temp = 0; %valor parcial de R
    for n=1:N-lag %varie n sobre os produtos válidos
        temp = temp + x(n+lag)*conj(x(n));
    end
    R(lag+1)=temp; %armazena o valor final de R
end
R = [conj(fliplr(R(2:end))) R] %aplicar simetria Hermitiana
%% Opção 2) conj(x(n-lag))*x(n)
R_alternative=zeros(1,N); %espaço para defasagem (lag=0,1,...N-1)
R_alternative(1)=sum(abs(x).^2); %R(0) é a energia
for lag=1:N-1 %para cada defasagem (lag) positiva
    temp = 0; %valor parcial de R
    for n=lag+1:N %varie n sobre os produtos válidos
        temp = temp + conj(x(n-lag))*x(n);
    end
    R_alternative(lag+1)=temp; %armazena o valor final de R
end
%aplicar simetria Hermitiana:
R_alternative = [conj(fliplr(R_alternative(2:end))) R_alternative] 
error1 = R - xcorr(x) %comparar com xcorr
error2 = R - R_alternative %comparar as 2 alternativas