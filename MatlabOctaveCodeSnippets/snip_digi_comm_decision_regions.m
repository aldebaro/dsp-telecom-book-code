N=1000; thresholds = linspace(-2,2,N); Pe = zeros(1,N);
for i=1:N %laço sobre a grade definida de limiares
    Pe1=0.2*(-thresholds(i)); Pe2=1/3*(thresholds(i)+1);
    if Pe1<0 Pe1=0; end %uma probabilidade não pode ser negativa
    if Pe2<0 Pe2=0; end %uma probabilidade não pode ser negativa
    Pe(i) = 0.9*Pe1+0.1*Pe2;%prob. de erro para thresholds(i)
end
plot(thresholds, Pe); %visualizar prob. para cada limiar

