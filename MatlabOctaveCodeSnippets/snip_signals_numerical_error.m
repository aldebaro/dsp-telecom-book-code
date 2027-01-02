a = 0.0; %a usa precisão dupla
for i = 1:20
  a = a + 0.1; %20 vezes 0.1 deve ser igual a 2
end
a == 2 %verificar se a é 2 retorna false devido a erros numéricos

