M=4 %ordem de modulação
canonicalPAMSymbols = -(M-1):2:M-1 %original, Delta = 2
cx = canonicalPAMSymbols/2; %resultado intermediário, Delta=1
cx = 8 * cx %converter para o Delta=8 especificado
originalEnergy = mean(abs(canonicalPAMSymbols).^2);
cy = canonicalPAMSymbols / sqrt(originalEnergy); %Ec = 1
cy = sqrt(20) * cy %converter para o Ec=20 J especificado

