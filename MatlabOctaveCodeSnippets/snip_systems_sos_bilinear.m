%definir s, z, frequência natural, razão de amortecimento e intervalo de amostragem
syms s z wn zeta Ts %todos como variáveis simbólicas
Hs=wn^2/(s^2+2*zeta*wn*s+wn^2) %H(s). Use pretty(Hs) para vê-lo
%Hs=(2*zeta*wn*s+wn^2)/(s^2+2*zeta*wn*s+wn^2) %Another H(s)
Hz=subs(Hs,s,(2/Ts)*((z-1)/(z+1))) %bilinear: s <- 2/Ts*(z-1)/(z+1)
Hz=simplify(Hz) %simplificar a expressão 
pretty(Hz) %mostrar usando uma visualização alternativa
