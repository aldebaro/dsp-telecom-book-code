syms s %define s como uma variável simbólica
a=1; b=-2; c=-1+j*2; %escolha polos e zeros
X=(s-a)/((s-b)*(s-c)*(s-conj(c))); %definir X(s)
ilaplace(X) %Transformada inversa unilateral de Laplace do MATLAB

