function qamConst=ak_qamSquareConstellation(M)
% function qamConst=ak_qamSquareConstellation(M)
%Gera uma constelação QAM quadrada com M símbolos.
if M<4
    error('Number M of symbols must be >= 4');
end
b=log2(M);
b_i = ceil(b/2); %número de bits para a componente em fase
b_q = b-b_i; %os bits restantes são para a componente em quadratura
M_i = 2^b_i;
M_q = 2^b_q;
pamConst_i = -(M_i-1):2:M_i-1; %use constelação PAM
pamConst_q = -(M_q-1):2:M_q-1; %use constelação PAM
qamConst = zeros(M_q, M_i); %pré-aloca espaço em memória
for i=1:M_q
    for k=1:M_i
        qamConst(i,k)=pamConst_i(k)+j*pamConst_q(i);
    end
end
qamConst=transpose(qamConst(:)); %torná-lo um vetor linha